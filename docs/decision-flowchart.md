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
