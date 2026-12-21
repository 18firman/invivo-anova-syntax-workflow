---

### 3. `spss/01_normality_and_homogeneity.sps`

```spss
* Encoding: UTF-8.
* ==========================================================================.
* Script: 01_normality_and_homogeneity.sps
* Purpose: Step 1 & Step 2 assumption testing for multi-group in vivo data.
*          Outputs descriptives, Shapiro-Wilk (n < 50), Kolmogorov-Smirnov
*          (n >= 50), Normal Q-Q plots, and Levene's homogeneity test.
*
* Instructions:
*   1. Use Find & Replace (Ctrl+H) to replace:
*      - outcome_var : your continuous numeric dependent variable
*      - group_var   : your categorical grouping variable (coded 1 to 6)
*   2. Select all (Ctrl+A) and Run (Ctrl+R).
* ==========================================================================.

* Descriptive statistics, normality tests, Q-Q plots, and Levene's test.
EXAMINE VARIABLES=outcome_var BY group_var
  /PLOT BOXPLOT STEMLEAF NPPLOT SPREADLEVEL
  /COMPARE GROUPS
  /STATISTICS DESCRIPTIVES
  /CINTERVAL 95
  /MISSING LISTWISE
  /NOTOTAL.

* Decision Guide:
* 1. Check "Tests of Normality" table:
*    - Use Shapiro-Wilk if group n < 50.
*    - Use Kolmogorov-Smirnov if group n >= 50.
*    - If ALL groups have Sig. (p) > 0.05 -> Data are normal (Branch A).
*    - If ANY group has Sig. (p) <= 0.05 -> Data are non-normal (Branch B).
*      Proceed to 04_nonparametric_kruskal_mannwhitney.sps.
*
* 2. If Branch A (Normal), check "Test of Homogeneity of Variance" table
*    (Levene Statistic, "Based on Mean" row):
*    - If Sig. (p) > 0.05 -> Homogeneous variances.
*      Proceed to 02_parametric_anova_posthoc.sps.
*    - If Sig. (p) <= 0.05 -> Heterogeneous variances.
*      Proceed to 03_welch_anova_gameshowell.sps.
