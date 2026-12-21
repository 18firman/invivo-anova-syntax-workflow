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
