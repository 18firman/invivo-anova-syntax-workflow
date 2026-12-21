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
