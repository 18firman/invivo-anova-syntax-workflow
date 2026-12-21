# invivo-anova-syntax-workflow

Reproducible, syntax-based statistical workflows in SPSS, R, and Stata for comparing multiple independent experimental groups in preclinical in vivo animal studies (such as 1 Control group + 5 Treatment groups, total 6 groups, with continuous numeric outcome variables).

## Problem Statement

Preclinical researchers working in SPSS frequently encounter repetitive manual GUI clicking when analyzing multi-group animal experiments. When normality assumptions fail and a Kruskal-Wallis H test returns a significant omnibus result, running pairwise Mann-Whitney U post-hoc tests across 6 groups requires 15 separate menu cycles (C(6,2) = 15). This manual process is slow, prone to clerical errors, and hard to reproduce during peer review or audit. This repository replaces GUI clicking with version-controlled, copy-paste syntax scripts that cover assumption testing, parametric tests, Welch adjustments, and non-parametric pairwise testing.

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
```

## Decision Flowchart (Peta Konsep)

### Mermaid Diagram

```mermaid
flowchart TD
    A["Data Preparation: outcome_var = continuous numeric, group_var = integer codes 1 to 6"] --> B["Step 1: Normality Test per Group"]
    B --> C{"Sample Size per Group"}
    C -->|"n < 50"| D["Shapiro-Wilk Test"]
    C -->|"n >= 50"| E["Kolmogorov-Smirnov Test"]
    D --> F{"ALL groups normal? p > 0.05"}
    E --> F
    F -->|"Yes: Branch A"| G["Step 2: Levene's Homogeneity Test"]
    G -->|"p > 0.05"| H["Classic One-Way ANOVA"]
    H -->|"p < 0.05"| I["Tukey HSD (LSD only for 3 groups/exploratory)"]
    G -->|"p <= 0.05"| J["Welch's ANOVA / Brown-Forsythe"]
    J -->|"p < 0.05"| K["Games-Howell Post-Hoc"]
    F -->|"No: Branch B"| L["Kruskal-Wallis H Test"]
    L -->|"p < 0.05"| M["Pairwise Mann-Whitney U (15 pairs)"]
    M --> N["Bonferroni: alpha = 0.05 / 15 = 0.0033 or Dunn-Bonferroni"]
```

### ASCII Fallback

```text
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
```

## Step-by-Step Usage

### SPSS

1. Open your dataset in SPSS Data Editor. Ensure your outcome variable is Scale (numeric) and your grouping variable is coded as integers 1 through 6.
2. Go to File > Open > Syntax... and open `spss/01_normality_and_homogeneity.sps`.
3. Use Ctrl+H (Find and Replace) to replace `outcome_var` with your actual outcome column name and `group_var` with your grouping column name.
4. Select all text (Ctrl+A) and click the Run Selection button (Ctrl+R).
5. Review the normality and Levene's test tables in the Output Viewer, then open and run the matching follow-up script:
   - `spss/02_parametric_anova_posthoc.sps` (Normal + Homogeneous)
   - `spss/03_welch_anova_gameshowell.sps` (Normal + Heterogeneous)
   - `spss/04_nonparametric_kruskal_mannwhitney.sps` (Non-normal)

### R

1. Open `r/invivo_full_pipeline.R` in RStudio or your preferred R IDE.
2. Install required packages if missing (`car`, `FSA`, `rstatix`).
3. Run the script on the simulated 6-group dataset (n = 6 per group), then replace the simulation block with your `read.csv()` import.

### Stata

1. Open `stata/invivo_full_pipeline.do` in the Stata Do-file Editor.
2. Run the file as-is for the simulated 6-group demonstration, or replace the simulation block with `import delimited` or `use`.
3. Inspect the Results window for `swilk`, `robvar`, `oneway`, `kwallis`, and all 15 pairwise `ranksum` outputs.

## Interpreting p-Values and Reporting Format

For biomedical journals (such as ARRIVE 2.0 compliant manuscripts):

- Parametric data (Normal distribution, homogeneous or heterogeneous variances): report descriptive statistics as mean +/- SD. Report F(df1, df2) = X.XX, p = X.XXX, followed by exact adjusted p-values from Tukey HSD or Games-Howell.
- Non-parametric data (Non-normal distribution): report descriptive statistics as median (interquartile range, IQR). Report H = X.XX, df = 5, p = X.XXX. For pairwise Mann-Whitney U tests, state whether you compare against the Bonferroni-adjusted threshold (alpha = 0.0033) or report Bonferroni-adjusted p-values against alpha = 0.05.
- Exact p-values: report to three decimal places (e.g., p = 0.024) and use p < 0.001 rather than p = 0.000.

## Contributing

Open an issue to discuss bugs, edge cases, or additional software implementations before submitting a pull request. Avoid hardcoded local file paths and keep variable placeholder comments clear.

## License

MIT License.
