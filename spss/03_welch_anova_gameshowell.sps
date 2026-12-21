* Encoding: UTF-8.
* ==========================================================================.
* Script: 03_welch_anova_gameshowell.sps
* Purpose: Welch's ANOVA (with Brown-Forsythe alternative) and Games-Howell
*          post-hoc test for heterogeneous variances.
* Use when:
*   - ALL groups are normally distributed (Shapiro-Wilk p > 0.05).
*   - Variances are NOT homogeneous (Levene's test p <= 0.05).
*
* Instructions:
*   1. Replace outcome_var with your continuous numeric dependent variable.
*   2. Replace group_var with your categorical grouping variable (1 to 6).
* ==========================================================================.

ONEWAY outcome_var BY group_var
  /STATISTICS=DESCRIPTIVES HOMOGENEITY WELCH BROWNFORSYTHE
  /PLOT MEANS
  /MISSING ANALYSIS
  /POSTHOC=GH ALPHA(0.05).
