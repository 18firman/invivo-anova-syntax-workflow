* ==============================================================================
* File: invivo_full_pipeline.do
* Purpose: Reproducible 6-group in vivo statistical pipeline in Stata.
*          Mirrors the decision flowchart: Shapiro-Wilk (swilk), Levene's test
*          (robvar), One-Way ANOVA with post-hoc (oneway), Kruskal-Wallis
*          (kwallis), and all 15 pairwise Mann-Whitney U tests (ranksum).
* ==============================================================================

clear all
set more off
set seed 2026

* ------------------------------------------------------------------------------
* 1. Simulate a realistic 6-group in vivo dataset (n = 6 per group, total N = 36)
*    Replace this block with: import delimited "your_data.csv", clear
* ------------------------------------------------------------------------------
set obs 36
gen group_var = ceil(_n / 6)

label define grp_lbl 1 "Control" 2 "Treatment_1" 3 "Treatment_2" ///
                     4 "Treatment_3" 5 "Treatment_4" 6 "Treatment_5"
label values group_var grp_lbl

gen outcome_var = .
replace outcome_var = rnormal(100.0, 8.0) if group_var == 1
replace outcome_var = rnormal(95.0,  7.5) if group_var == 2
replace outcome_var = rnormal(82.0,  9.0) if group_var == 3
replace outcome_var = rnormal(70.0,  8.5) if group_var == 4
replace outcome_var = rnormal(60.0,  7.0) if group_var == 5
replace outcome_var = rnormal(52.0,  6.5) if group_var == 6

* ------------------------------------------------------------------------------
* 2. Descriptive statistics per group (Mean, SD, Median, IQR)
* ------------------------------------------------------------------------------
tabstat outcome_var, by(group_var) statistics(n mean sd median iqr) format(%9.2f)

* ------------------------------------------------------------------------------
* 3. Step 1: Normality test per group (Shapiro-Wilk for n < 50)
* ------------------------------------------------------------------------------
bysort group_var: swilk outcome_var

* ------------------------------------------------------------------------------
* 4. Step 2: Homogeneity of variance (Levene's and Brown-Forsythe tests)
*    W0 = Levene centered at mean; W50 = Brown-Forsythe centered at median
* ------------------------------------------------------------------------------
robvar outcome_var, by(group_var)

* ------------------------------------------------------------------------------
* 5. Branch A: Parametric One-Way ANOVA with multiplicity-adjusted post-hoc
*    (Tukey equivalent in built-in oneway: bonferroni, sidak, scheffe)
* ------------------------------------------------------------------------------
oneway outcome_var group_var, bonferroni scheffe sidak tabulate

* ------------------------------------------------------------------------------
* 6. Branch B: Non-parametric Kruskal-Wallis H Test
* ------------------------------------------------------------------------------
kwallis outcome_var, by(group_var)

* ------------------------------------------------------------------------------
* 7. Automated Pairwise Mann-Whitney U Tests (All 15 combinations)
*    Bonferroni-adjusted alpha threshold = 0.05 / 15 = 0.0033.
*    A pairwise comparison is significant only if Prob > |z| <= 0.0033.
* ------------------------------------------------------------------------------
forvalues i = 1/5 {
    local start = `i' + 1
    forvalues j = `start'/6 {
        display as text "----------------------------------------------------"
        display as text "Mann-Whitney U: Group `i' vs Group `j' (alpha = 0.0033)"
        display as text "----------------------------------------------------"
        ranksum outcome_var if inlist(group_var, `i', `j'), by(group_var)
    }
}
