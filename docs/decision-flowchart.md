---

### 2. `docs/decision-flowchart.md`

```markdown
# Technical Reference: Statistical Decision Points

This document provides the statistical rationale behind each branch in the `invivo-anova-syntax-workflow` decision tree for multi-group preclinical animal experiments.

## 1. Data Preparation and Coding

Most automated syntax commands in SPSS (`NPAR TESTS`), R (`factor`), and Stata (`by`/`ranksum`) require an explicit numeric grouping variable with sequential integers (`1` through `6` for a 1 Control + 5 Treatment design). String labels such as `"Control"` or `"Dose_10mg"` should be stored as value labels rather than raw string values to prevent silent parsing errors in legacy SPSS `NPAR TESTS` syntax.

## 2. Step 1: Normality Testing per Group

Normality must be evaluated within each experimental group separately (or on the model residuals), not on the pooled outcome column across all groups. Pooling 6 treatment groups with different means creates an artificial multimodal distribution that can falsely reject normality even when each group is Gaussian.

- **Shapiro-Wilk test (n < 50 per group):** Typical preclinical in vivo studies have small sample sizes (n = 5 to n = 8 animals per group, matching 3Rs reduction principles). The Shapiro-Wilk test has substantially higher statistical power than the Kolmogorov-Smirnov test at small sample sizes and is the standard recommendation for animal research.
- **Kolmogorov-Smirnov test (n >= 50 per group):** Provided as the fallback when a study involves large cohorts (for example, pooled behavioral assays or high-throughput screening).
- **Decision rule:** If every group yields `p > 0.05`, proceed to Branch A (Parametric). If at least one group yields `p <= 0.05`, proceed to Branch B (Non-Parametric).

Note on visual inspection: Because hypothesis tests for normality have low power at n = 5 to n = 6, always inspect the generated normal Q-Q plots alongside the Shapiro-Wilk p-values to detect severe skewness or extreme biological outliers.

## 3. Step 2: Homogeneity of Variance (Levene's Test)

Classical One-Way ANOVA assumes that all 6 groups share a common population variance (homoscedasticity). Levene's test evaluates the null hypothesis that group variances are equal.

- **Homogeneous variances (p > 0.05):** Run the standard One-Way ANOVA (`F`-test).
  - **Tukey HSD:** Controls the family-wise error rate (FWER) at 0.05 across all 15 pairwise comparisons. Recommended as the default post-hoc test when comparing 4 or more groups.
  - **Fisher's LSD:** Does not apply a multiplicity correction beyond the omnibus ANOVA gatekeeper. While acceptable in 3-group designs (where the closed-testing principle controls FWER), using LSD in a 6-group design inflates the probability of a Type I error (false positive) well above 0.05. It is included in the SPSS script for reference only.
- **Heterogeneous variances (p <= 0.05):** Do not drop outliers, force unnecessary log transformations solely to salvage an F-test, or ignore the variance violation. Instead, use **Welch's ANOVA** (with Brown-Forsythe as a secondary check) paired with the **Games-Howell** post-hoc test. Welch's ANOVA adjusts the degrees of freedom using Satterthwaite's approximation, and Games-Howell does not assume equal variances or equal sample sizes across groups.

## 4. Branch B: Non-Parametric Workflow (Kruskal-Wallis and Pairwise Comparisons)

When normality is violated in one or more groups, rank-based methods avoid distributional assumptions about the underlying biological variable.

1. **Omnibus test:** The Kruskal-Wallis H test checks whether at least one group's rank distribution differs from the others.
2. **Pairwise follow-up (15 comparisons):** For `k = 6` groups, the total number of unique pairwise comparisons is:

```text
C(6, 2) = 6 * (6 - 1) / 2 = 15 pairs
