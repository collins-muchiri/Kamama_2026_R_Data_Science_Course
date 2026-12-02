# ============================================================
# Module 38 - Inferential statistics: from sample to population
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom. Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# Base R only - no packages required.
# ============================================================

# ---- 1. Load the Binti Rising survey ------------------------

binti <- read.csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  stringsAsFactors = FALSE
)
nrow(binti)                          # rows: households in the synthetic survey
names(binti)                         # column dictionary: data/binti-rising/README.md

# IMPORTANT: this is synthetic teaching data, not a representative sample
# of Kenyan households; do not use its results as real-world evidence.
ages <- binti$respondent_age[!is.na(binti$respondent_age)]
length(ages)                         # recorded synthetic respondent ages (20-57)

# ---- 2. Sampling distribution by simulation -----------------

set.seed(2026)
sample_means <- replicate(5000, mean(sample(ages, size = 30, replace = TRUE)))

hist(sample_means, breaks = 30, col = "grey85", border = "white",
     main = "Sampling distribution of the mean (n = 30)",
     xlab = "Mean respondent age")

mean(sample_means)                   # centre: near the sample mean...
mean(ages)                           # ...because resampling estimates the same target
sd(sample_means)                     # the observed standard error
sd(ages) / sqrt(30)                  # the CLT formula predicts it

# ---- 3. CLT: watch the bell emerge --------------------------

set.seed(2026)
par(mfrow = c(1, 3))
for (n in c(5, 30, 100)) {
  m <- replicate(5000, mean(sample(ages, size = n, replace = TRUE)))
  hist(m, breaks = 30, col = "grey85", border = "white",
       main = paste("n =", n), xlab = "mean age", xlim = c(28, 48))
}
par(mfrow = c(1, 1))

# ---- 4. One-sample confidence interval ----------------------

mean_age <- mean(ages)
se_age <- sd(ages) / sqrt(length(ages))
t_critical <- qt(0.975, df = length(ages) - 1)
mean_age + c(-1, 1) * t_critical * se_age
#> lower and upper endpoints of the 95% t-based interval
# This is a teaching calculation only; the synthetic data do not
# support population claims about Kenya.

# ---- 5. Two-sample t-test: displacement by early warning ----

binti$warning_f <- factor(binti$early_warning_received)   # levels: "no", "yes"

tapply(binti$displacement_days, binti$warning_f, mean, na.rm = TRUE)
#> group means for no / yes

t.test(displacement_days ~ warning_f, data = binti)
#> Welch Two Sample t-test: difference in means, 95% CI, t, p

# Effect size: Cohen's d, computed by hand
mean_y <- mean(binti$displacement_days[binti$warning_f == "yes"], na.rm = TRUE)
mean_n <- mean(binti$displacement_days[binti$warning_f == "no"],  na.rm = TRUE)
sd_y  <- sd(binti$displacement_days[binti$warning_f == "yes"], na.rm = TRUE)
sd_n  <- sd(binti$displacement_days[binti$warning_f == "no"],  na.rm = TRUE)
n_y  <- sum(binti$warning_f == "yes" & !is.na(binti$displacement_days))
n_n  <- sum(binti$warning_f == "no"  & !is.na(binti$displacement_days))
pooled_sd <- sqrt(((n_y - 1) * sd_y^2 + (n_n - 1) * sd_n^2) / (n_y + n_n - 2))
cohens_d <- (mean_y - mean_n) / pooled_sd
cohens_d
#> interpret against 0.2 small / 0.5 medium / 0.8 large

# ---- 6. Proportion test: school disruption by warning -------

tab <- table(binti$warning_f, binti$school_disrupted)
tab                                  # alphabetical: columns "no", "yes"
tab2 <- tab[, c("yes", "no")]        # reorder: first column = disrupted
tab2
prop.test(tab2)
#> 2-sample test for equality of proportions
prop.test(tab2)$estimate             # the two disrupted shares

# Risk difference and its CI, the decision-maker's number
pt <- prop.test(tab2)
as.numeric(diff(pt$estimate))        # point estimate of the difference
pt$conf.int                          # CI for the difference

# ---- 7. Chi-square: county x school materials lost ----------

mat_tab <- table(binti$county, binti$school_materials_lost)
mat_tab
chisq.test(mat_tab)
chisq.test(mat_tab)$expected         # check expected counts (>= ~5)

chi <- chisq.test(mat_tab)$statistic
n_tot <- sum(mat_tab)
cramers_v <- sqrt(unname(chi) / (n_tot * (min(dim(mat_tab)) - 1)))
cramers_v
#> ~0.1 weak / ~0.3 moderate / ~0.5 strong

# ---- 8. Bootstrap CI for mean asset loss --------------------

losses <- binti$asset_loss_kes[!is.na(binti$asset_loss_kes)]
mean(losses)                         # the point estimate
set.seed(2026)
boot_means <- replicate(2000, mean(sample(losses, replace = TRUE)))
quantile(boot_means, c(0.025, 0.975))
#> 95% bootstrap CI - inherits the skew of the loss distribution

hist(boot_means, breaks = 40, col = "grey85", border = "white",
     main = "Bootstrap distribution of mean asset loss",
     xlab = "Mean loss (KES)")

# ---- 9. When CLT is not enough: the median ------------------

boot_medians <- replicate(2000, median(sample(losses, replace = TRUE)))
quantile(boot_medians, c(0.025, 0.975))
#> no closed-form SE for a skewed median; the bootstrap just works

# Done. Tick Module 38 in PROGRESS.md and take the knowledge check
# in the lesson README before moving to Module 21.
