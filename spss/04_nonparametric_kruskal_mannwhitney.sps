* Encoding: UTF-8.
* ==========================================================================.
* Script: 04_nonparametric_kruskal_mannwhitney.sps
* Purpose: Non-parametric Kruskal-Wallis H test followed by all 15 automated
*          pairwise Mann-Whitney U tests (eliminating repetitive GUI clicks)
*          plus modern NPTESTS Dunn-Bonferroni syntax.
* Use when:
*   - ANY group violates normality (Shapiro-Wilk p <= 0.05).
*
* Instructions:
*   1. Replace outcome_var with your continuous numeric dependent variable.
*   2. Replace group_var with your categorical grouping variable coded 1 to 6:
*      1=Control, 2=Treatment_1, 3=Treatment_2,
*      4=Treatment_3, 5=Treatment_4, 6=Treatment_5.
*
* Bonferroni Adjustment for 6 Groups (C(6,2) = 15 pairs):
*   - Family-wise alpha = 0.05
*   - Bonferroni-adjusted alpha threshold = 0.05 / 15 = 0.0033
*   - For the 15 separate Mann-Whitney U tables below, a pairwise difference
*     is statistically significant ONLY if its p-value <= 0.0033.
*   - For exact p-values in small samples (e.g., n=6 per group), inspect the
*     "Exact Sig. [2*(1-tailed Sig.)]" row in each Mann-Whitney output table.
* ==========================================================================.

* --------------------------------------------------------------------------.
* PART A: Omnibus Kruskal-Wallis H Test (All 6 Groups)
* --------------------------------------------------------------------------.
NPAR TESTS
  /K-W=outcome_var BY group_var(1 6)
  /STATISTICS DESCRIPTIVES QUARTILES
  /MISSING ANALYSIS.

* --------------------------------------------------------------------------.
* PART B: Automated Pairwise Mann-Whitney U Tests (All 15 Pairs)
* Interpret each comparison against Bonferroni-adjusted alpha = 0.0033.
* --------------------------------------------------------------------------.

* Pair 1: Group 1 vs Group 2.
NPAR TESTS
  /M-W=outcome_var BY group_var(1 2)
  /MISSING ANALYSIS.

* Pair 2: Group 1 vs Group 3.
NPAR TESTS
  /M-W=outcome_var BY group_var(1 3)
  /MISSING ANALYSIS.

* Pair 3: Group 1 vs Group 4.
NPAR TESTS
  /M-W=outcome_var BY group_var(1 4)
  /MISSING ANALYSIS.

* Pair 4: Group 1 vs Group 5.
NPAR TESTS
  /M-W=outcome_var BY group_var(1 5)
  /MISSING ANALYSIS.

* Pair 5: Group 1 vs Group 6.
NPAR TESTS
  /M-W=outcome_var BY group_var(1 6)
  /MISSING ANALYSIS.

* Pair 6: Group 2 vs Group 3.
NPAR TESTS
  /M-W=outcome_var BY group_var(2 3)
  /MISSING ANALYSIS.

* Pair 7: Group 2 vs Group 4.
NPAR TESTS
  /M-W=outcome_var BY group_var(2 4)
  /MISSING ANALYSIS.

* Pair 8: Group 2 vs Group 5.
NPAR TESTS
  /M-W=outcome_var BY group_var(2 5)
  /MISSING ANALYSIS.

* Pair 9: Group 2 vs Group 6.
NPAR TESTS
  /M-W=outcome_var BY group_var(2 6)
  /MISSING ANALYSIS.

* Pair 10: Group 3 vs Group 4.
NPAR TESTS
  /M-W=outcome_var BY group_var(3 4)
  /MISSING ANALYSIS.

* Pair 11: Group 3 vs Group 5.
NPAR TESTS
  /M-W=outcome_var BY group_var(3 5)
  /MISSING ANALYSIS.

* Pair 12: Group 3 vs Group 6.
NPAR TESTS
  /M-W=outcome_var BY group_var(3 6)
  /MISSING ANALYSIS.

* Pair 13: Group 4 vs Group 5.
NPAR TESTS
  /M-W=outcome_var BY group_var(4 5)
  /MISSING ANALYSIS.

* Pair 14: Group 4 vs Group 6.
NPAR TESTS
  /M-W=outcome_var BY group_var(4 6)
  /MISSING ANALYSIS.

* Pair 15: Group 5 vs Group 6.
NPAR TESTS
  /M-W=outcome_var BY group_var(5 6)
  /MISSING ANALYSIS.

* --------------------------------------------------------------------------.
* PART C: Bonus Dunn-Bonferroni Pairwise Test (SPSS v25 to v29+)
* Computes omnibus Kruskal-Wallis with integrated Dunn-Bonferroni adjusted
* p-values directly comparable against alpha = 0.05.
* --------------------------------------------------------------------------.
NPTESTS
  /INDEPENDENT TEST (outcome_var) GROUP (group_var)
  KRUSKAL_WALLIS(COMPARE=PAIRWISE)
  /MISSING SCOPE=ANALYSIS USERMISSING=EXCLUDE
  /CRITERIA ALPHA=0.05 CILEVEL=95.
