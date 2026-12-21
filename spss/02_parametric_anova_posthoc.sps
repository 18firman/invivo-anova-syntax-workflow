* Encoding: UTF-8.
* ==========================================================================.
* Script: 02_parametric_anova_posthoc.sps
* Purpose: Classic One-Way ANOVA with Tukey HSD and LSD post-hoc tests.
* Use when:
*   - ALL groups are normally distributed (Shapiro-Wilk p > 0.05).
*   - Variances are homogeneous across groups (Levene's test p > 0.05).
*
* Instructions:
*   1. Replace outcome_var with your continuous numeric dependent variable.
*   2. Replace group_var with your categorical grouping variable (1 to 6).
*
* Note on Tukey HSD vs. LSD:
*   - Use TUKEY (Tukey HSD) for 6 groups. It controls the family-wise
*     Type I error rate at alpha = 0.05 across all 15 pairwise comparisons.
*   - LSD (Fisher's Least Significant Difference) does NOT correct for
*     multiple comparisons. Only use LSD for exploratory screening or when
*     comparing exactly 3 groups. Do NOT report LSD as primary confirmatory
*     evidence in a 6-group in vivo study.
* ==========================================================================.

ONEWAY outcome_var BY group_var
  /STATISTICS DESCRIPTIVES HOMOGENEITY
  /PLOT MEANS
  /MISSING ANALYSIS
  /POSTHOC=TUKEY LSD ALPHA(0.05).
