# invivo-anova-syntax-workflow

Reproducible, syntax-based statistical workflows in SPSS, R, and Stata for comparing multiple independent experimental groups in preclinical in vivo animal studies (such as 1 Control group + 5 Treatment groups, total 6 groups, with continuous numeric outcome variables).

## Problem Statement

Preclinical researchers working in SPSS frequently encounter repetitive manual GUI clicking when analyzing multi-group animal experiments. When normality assumptions fail and a Kruskal-Wallis H test returns a significant omnibus result, running pairwise Mann-Whitney U post-hoc tests across 6 groups requires 15 separate menu cycles (`C(6,2) = 15`). This manual process is slow, prone to clerical errors, and hard to reproduce during peer review or audit. This repository replaces GUI clicking with version-controlled, copy-paste syntax scripts that cover assumption testing, parametric tests, Welch adjustments, and non-parametric pairwise testing.

## Repository Structure

```text
invivo-anova-syntax-workflow/
├── README.md
├── docs/
│   └── decision-flowchart.md
├── spss/
│   ├── 01_normality_and_homogeneity.sps
│   ├── 02_parametric_anova_posthoc.sps
│   ├── 03_welch_anova_gameshowell.sps
│   └── 04_nonparametric_kruskal_mannwhitney.sps
├── r/
│   └── invivo_full_pipeline.R
└── stata/
    └── invivo_full_pipeline.do

    flowchart TD
    A[Data Preparation: outcome_var = continuous numeric, group_var = integer codes 1 to 6] --> B[Step 1: Normality Test per Group]
    B --> C{Sample Size per Group}
    C -->|n < 50| D[Shapiro-Wilk Test]
    C -->|n >= 50| E[Kolmogorov-Smirnov Test]
    D --> F{Are ALL groups normally distributed? p > 0.05}
    E --> F
    F -->|Yes: Branch A Parametric| G[Step 2: Levene's Homogeneity of Variance Test]
    G -->|Homogeneous: p > 0.05| H[Classic One-Way ANOVA]
    H -->|Omnibus p < 0.05| I[Post-Hoc: Tukey HSD recommended; LSD only for 3 groups/exploratory]
    G -->|Not Homogeneous: p <= 0.05| J[Welch's ANOVA / Brown-Forsythe alternative]
    J -->|Omnibus p < 0.05| K[Post-Hoc: Games-Howell]
    F -->|No: Branch B Non-Parametric| L[Kruskal-Wallis H Test]
    L -->|Omnibus p < 0.05| M[Pairwise Mann-Whitney U Tests: 15 pairs for 6 groups]
    M --> N[Bonferroni Correction: alpha = 0.05 / 15 = 0.0033 or Dunn-Bonferroni]


[Data Preparation]
  outcome_var = continuous numeric
  group_var   = categorical integer codes 1 to 6
                (1=Control, 2=Treatment_1, 3=Treatment_2,
                 4=Treatment_3, 5=Treatment_4, 6=Treatment_5)
          |
          v
[Step 1: Normality Test per Group]
  n < 50 per group  --> Shapiro-Wilk test
  n >= 50 per group --> Kolmogorov-Smirnov test
          |
          +-----------------------------------------------+
          |                                               |
          v                                               v
[Branch A: ALL groups p > 0.05]                 [Branch B: ANY group p <= 0.05]
  (Normally Distributed)                          (Not Normally Distributed)
          |                                               |
          v                                               v
[Step 2: Levene's Test for Variance]            [Kruskal-Wallis H Test]
          |                                               |
    +-----+-----+                                         | Omnibus p < 0.05
    |           |                                         v
    v           v                               [Pairwise Mann-Whitney U]
[p > 0.05]   [p <= 0.05]                          15 pairs for 6 groups: C(6,2) = 15
Homogeneous  Heterogeneous                        Apply Bonferroni: alpha = 0.05/15 = 0.0033
    |           |                                 (Alternative: Dunn-Bonferroni via NPTESTS)
    v           v
[One-Way]    [Welch's ANOVA]
[ANOVA]      (Brown-Forsythe alt.)
    |           |
 p < 0.05    p < 0.05
    v           v
[Tukey HSD]  [Games-Howell]
(Avoid LSD for 6 groups)

Step-by-Step Usage
SPSS
Open your dataset in SPSS Data Editor. Ensure your outcome variable is Scale (numeric) and your grouping variable is coded as integers 1 through 6.

Go to File > Open > Syntax... and open spss/01_normality_and_homogeneity.sps.

Use Ctrl+H (Find and Replace) to replace outcome_var with your actual outcome column name and group_var with your grouping column name.

Select all text (Ctrl+A) and click the Run Selection button (Ctrl+R).

Review the normality and Levene's test tables in the Output Viewer, then open and run exactly the corresponding follow-up script:

spss/02_parametric_anova_posthoc.sps (Normal + Homogeneous)

spss/03_welch_anova_gameshowell.sps (Normal + Heterogeneous)

spss/04_nonparametric_kruskal_mannwhitney.sps (Non-normal)

R
Open r/invivo_full_pipeline.R in RStudio or your preferred R IDE.

Ensure the required packages are installed (car, FSA, rstatix). Installation commands are commented at the top of the script.

Run the script directly to test the pipeline on the simulated 6-group dataset (n = 6 per group), then replace the simulated data frame with your read.csv() import.

Stata
Open stata/invivo_full_pipeline.do in the Stata Do-file Editor.

Run the file as-is to execute the simulated 6-group demonstration, or replace the simulation block with import delimited or use for your dataset.

Inspect the Results window for Shapiro-Wilk (swilk), Levene/Brown-Forsythe (robvar), ANOVA (oneway), Kruskal-Wallis (kwallis), and all 15 pairwise Wilcoxon-Mann-Whitney (ranksum) outputs.

Interpreting p-Values and Reporting Format
For submission to biomedical journals (such as ARRIVE 2.0 compliant manuscripts):

Parametric data (Normal distribution, homogeneous or heterogeneous variances): Report descriptive statistics as mean +/- SD (avoid mean +/- SEM when summarizing biological variability). Report the omnibus test statistic (F(df1, df2) = X.XX, p = X.XXX), followed by the exact adjusted p-values from Tukey HSD or Games-Howell.

Non-parametric data (Non-normal distribution): Report descriptive statistics as median (interquartile range, IQR) or median (Q1 to Q3). Report the Kruskal-Wallis statistic (H = X.XX, df = 5, p = X.XXX). For pairwise Mann-Whitney U tests, clearly state whether you are comparing unadjusted exact/asymptotic p-values against the Bonferroni-adjusted threshold (alpha = 0.0033) or reporting Bonferroni-adjusted p-values against alpha = 0.05.

Exact p-values: Report exact values to three decimal places (e.g., p = 0.024) and use p < 0.001 for very small values rather than p = 0.000.

Contributing
Contributions are welcome. Please open an issue to discuss bugs, statistical edge cases, or additional software implementations (such as Python/SciPy or GraphPad Prism export templates) before submitting a pull request. Ensure all submitted scripts avoid hardcoded local file paths and include clear variable placeholder comments.

License
This project is licensed under the MIT License. You are free to use, modify, and distribute these scripts with attribution.
