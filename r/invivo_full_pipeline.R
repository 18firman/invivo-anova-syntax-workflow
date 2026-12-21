# ==============================================================================
# Script: invivo_full_pipeline.R
# Purpose: Reproducible 6-group in vivo statistical pipeline in R.
#          Covers Shapiro-Wilk per group, Levene's test, Classic One-Way ANOVA
#          + Tukey HSD, Welch's ANOVA + Games-Howell, Kruskal-Wallis +
#          Dunn-Bonferroni, and 15 pairwise Mann-Whitney U tests (Bonferroni).
# ==============================================================================

# Install required packages once if not already installed:
# install.packages(c("car", "FSA", "rstatix"))

library(car)      # Levene's test
library(FSA)      # Dunn's test with Bonferroni adjustment
library(rstatix)  # Games-Howell test

# ------------------------------------------------------------------------------
# 1. Simulate a realistic 6-group in vivo dataset (n = 6 per group, total N = 36)
#    Replace this block with: df <- read.csv("your_data.csv")
# ------------------------------------------------------------------------------
set.seed(2026)

group_labels <- c("Control", "Treatment_1", "Treatment_2",
                  "Treatment_3", "Treatment_4", "Treatment_5")

df <- data.frame(
  group_var = factor(
    rep(1:6, each = 6),
    levels = 1:6,
    labels = group_labels
  ),
  outcome_var = c(
    rnorm(6, mean = 100.0, sd = 8.0),   # 1: Control
    rnorm(6, mean = 95.0,  sd = 7.5),   # 2: Treatment_1
    rnorm(6, mean = 82.0,  sd = 9.0),   # 3: Treatment_2
    rnorm(6, mean = 70.0,  sd = 8.5),   # 4: Treatment_3
    rnorm(6, mean = 60.0,  sd = 7.0),   # 5: Treatment_4
    rnorm(6, mean = 52.0,  sd = 6.5)    # 6: Treatment_5
  )
)

# ------------------------------------------------------------------------------
# 2. Descriptive statistics (Mean, SD, Median, IQR)
# ------------------------------------------------------------------------------
cat("\n=== DESCRIPTIVE STATISTICS ===\n")
desc <- aggregate(outcome_var ~ group_var, data = df, FUN = function(x) {
  c(n = length(x), mean = mean(x), sd = sd(x),
    median = median(x), iqr = IQR(x))
})
print(do.call(data.frame, desc))

# ------------------------------------------------------------------------------
# 3. Step 1: Normality test per group (Shapiro-Wilk for n < 50)
# ------------------------------------------------------------------------------
cat("\n=== STEP 1: SHAPIRO-WILK NORMALITY TEST PER GROUP ===\n")
sw_results <- by(df$outcome_var, df$group_var, shapiro.test)
sw_pvals <- sapply(sw_results, function(res) res$p.value)
print(data.frame(group = names(sw_pvals), p_value = round(sw_pvals, 4),
                 normal = sw_pvals > 0.05))

all_normal <- all(sw_pvals > 0.05)

# ------------------------------------------------------------------------------
# 4. Step 2: Homogeneity of variance (Levene's test)
# ------------------------------------------------------------------------------
cat("\n=== STEP 2: LEVENE'S TEST FOR HOMOGENEITY OF VARIANCE ===\n")
lev_res <- leveneTest(outcome_var ~ group_var, data = df, center = mean)
print(lev_res)
lev_pval <- lev_res$`Pr(>F)`[1]
homogeneous <- lev_pval > 0.05

# ------------------------------------------------------------------------------
# 5. Automated Decision Routing
# ------------------------------------------------------------------------------
if (all_normal && homogeneous) {
  cat("\n=== BRANCH A1: NORMAL & HOMOGENEOUS -> ONE-WAY ANOVA + TUKEY HSD ===\n")
  aov_model <- aov(outcome_var ~ group_var, data = df)
  print(summary(aov_model))
  cat("\nTukey HSD Post-Hoc Test:\n")
  print(TukeyHSD(aov_model))

} else if (all_normal && !homogeneous) {
  cat("\n=== BRANCH A2: NORMAL & HETEROGENEOUS -> WELCH'S ANOVA + GAMES-HOWELL ===\n")
  welch_res <- oneway.test(outcome_var ~ group_var, data = df, var.equal = FALSE)
  print(welch_res)
  cat("\nGames-Howell Post-Hoc Test:\n")
  print(games_howell_test(df, outcome_var ~ group_var))

} else {
  cat("\n=== BRANCH B: NON-NORMAL -> KRUSKAL-WALLIS + POST-HOC ===\n")
  kw_res <- kruskal.test(outcome_var ~ group_var, data = df)
  print(kw_res)

  cat("\nDunn's Test with Bonferroni Adjustment:\n")
  print(dunnTest(outcome_var ~ group_var, data = df, method = "bonferroni"))

  cat("\nPairwise Mann-Whitney U (Wilcoxon Rank-Sum) with Bonferroni Adjustment:\n")
  cat("Note: Adjusted alpha for unadjusted p-values is 0.05 / 15 = 0.0033.\n")
  print(pairwise.wilcox.test(df$outcome_var, df$group_var,
                             p.adjust.method = "bonferroni", exact = FALSE))
}
