# Module 38 - Inferential statistics: from sample to population

**Estimated time:** 6 hours  
**Prerequisites:** Module 19 - Descriptive statistics and distributions; Module 20 - Correlation analysis  
**Track:** Required  
**Stage:** 4 (Probability and statistical foundations)

## Learning Objectives

By the end of this module you will be able to:

1. Explain, by simulation, what a sampling distribution is and why the Central Limit Theorem makes means behave predictably. [Understand]
2. Distinguish a population parameter from a sample estimate, and compute a standard error. [Understand]
3. Run one-sample and two-sample t-tests, proportion tests, and chi-square tests, stating the assumptions each requires. [Apply]
4. Interpret a p-value correctly - and name the three things it does not mean. [Evaluate]
5. Compute and interpret a confidence interval as a plausible range for a parameter. [Evaluate]
6. Report effect sizes (Cohen's d, risk difference, Cramer's V) alongside p-values. [Apply]
7. Bootstrap a statistic when parametric assumptions are doubtful. [Apply]

Module 19 described data you can see. This module introduces the logic of using a **sample** to quantify uncertainty about a **population**. The Binti Rising household survey in this repository is **synthetic teaching data**: its rows are simulated, not a random sample of Kenya's households, and its results must never be presented as evidence about real people, counties, or programme impact. We use it to demonstrate statistical procedures and reproduce every calculation. The companion script is `38_inference.R`.

## 1. The sampling distribution: the idea behind all of inference

Suppose we repeatedly draw 30 records **with replacement** from the course's synthetic Binti Rising dataset. Each draw gives a slightly different mean age. The **sampling distribution** of the mean is the distribution of that statistic across repeated samples under the resampling model. This exercise illustrates sampling variability; it does not turn synthetic records into a representative sample of Kenya. We cannot draw infinitely many samples - but we can simulate the process:

```r
# Respondent ages in the observed sample (20-57 per the data dictionary)
binti <- read.csv(file.path("data", "binti-rising",
                            "kobo-household-survey_synthetic_2026.csv"),
                  stringsAsFactors = FALSE)
ages <- binti$respondent_age[!is.na(binti$respondent_age)]
length(ages)               # the number of recorded ages

set.seed(2026)
sample_means <- replicate(5000, mean(sample(ages, size = 30, replace = TRUE)))
hist(sample_means, breaks = 30, col = "grey85",
     main = "Sampling distribution of the mean (n = 30)",
     xlab = "Mean respondent age")
```

Each of the 5000 means comes from a different resample. The histogram shows what randomness does to a statistic.

## 2. The Central Limit Theorem (CLT)

The CLT says: for a sufficiently large sample, the sampling distribution of the mean is approximately **normal**, centred on the true mean, with standard deviation

**standard error = s / sqrt(n)**

where `s` is the sample standard deviation. Watch the bell emerge as the sample size grows:

```r
set.seed(2026)
par(mfrow = c(1, 3))
for (n in c(5, 30, 100)) {
  m <- replicate(5000, mean(sample(ages, size = n, replace = TRUE)))
  hist(m, breaks = 30, col = "grey85", main = paste("n =", n),
       xlab = "mean age", xlim = c(28, 48))
}
par(mfrow = c(1, 1))

sd(ages) / sqrt(30)        # the standard error for n = 30
```

Three consequences drive the rest of the module:

1. The mean of many samples estimates the population mean well.
2. The spread of that estimate is quantified by the standard error - small samples wobble.
3. Because the sampling distribution is normal, we can attach honest uncertainty to any estimate.

**Notice what CLT does not say:** it says nothing about the *raw data* being normal. Ages, incomes, and asset losses are usually skewed; the *means* are what become normal.

## 3. Confidence intervals: a plausible range

A 95% confidence interval is built as **estimate plus/minus 1.96 x standard error** (for large n). R computes it directly:

```r
mean_age <- mean(ages)
se_age <- sd(ages) / sqrt(length(ages))
t_critical <- qt(0.975, df = length(ages) - 1)
mean_age + c(-1, 1) * t_critical * se_age
#> lower and upper endpoints of the 95% t-based interval
```

This formula teaches how a t-based interval is constructed; because the records are synthetic, the interval is only a demonstration under an assumed sampling model and is not an estimate for Kenya's population.

Interpretation, done carefully: if we repeated the survey many times and built an interval each time, about 95% of those intervals would contain the true population mean. The probability statement is about the *procedure*, not about this one interval. A single realized interval either contains the truth or does not - we just do not know which.

## 4. Hypothesis testing: the courtroom logic

A hypothesis test asks: if the **null hypothesis** (usually "no effect, no difference") were true, how surprising is what we observed?

- **Null (H0):** the mean displacement time is the same for households that did and did not receive an early warning.
- **Test statistic:** how far our two sample means are apart, in standard-error units.
- **p-value:** the probability of seeing a gap *this large or larger* if H0 were true.

Three things a p-value does **not** mean:

1. It is not the probability that H0 is true.
2. It is not the probability the result occurred by chance (it already assumes chance under H0).
3. It is not a measure of effect size: a trivially small difference can be highly significant with a huge sample.

## 5. Comparing two groups: the t-test

Does receiving a flood early-warning message change how long households stay displaced?

```r
binti$warning_f <- factor(binti$early_warning_received)   # "no", "yes"
t.test(displacement_days ~ warning_f, data = binti)
#> Welch Two Sample t-test: means, the t statistic, the p-value,
#> and the 95% CI for the difference in means
```

Assumptions to state: independent observations (different households - satisfied); the two groups' dispersions are not wildly different (Welch's version tolerates unequal variances, and is the default). Report the **difference in means and its CI** as the headline, the p-value as the supporting actor.

Effect size - Cohen's d, computed by hand so you see the plumbing:

```r
mean_y <- mean(binti$displacement_days[binti$warning_f == "yes"], na.rm = TRUE)
mean_n <- mean(binti$displacement_days[binti$warning_f == "no"],  na.rm = TRUE)
sd_y <- sd(binti$displacement_days[binti$warning_f == "yes"], na.rm = TRUE)
sd_n <- sd(binti$displacement_days[binti$warning_f == "no"],  na.rm = TRUE)
n_y <- sum(binti$warning_f == "yes" & !is.na(binti$displacement_days))
n_n <- sum(binti$warning_f == "no"  & !is.na(binti$displacement_days))
pooled_sd <- sqrt(((n_y - 1) * sd_y^2 + (n_n - 1) * sd_n^2) /
                  (n_y + n_n - 2))
cohens_d <- (mean_y - mean_n) / pooled_sd
cohens_d
#> ~0.2 small, ~0.5 medium, ~0.8 large (conventional benchmarks)
```

## 6. Comparing proportions: did disruption differ?

The outcome `school_disrupted` is yes/no. Compare the disrupted proportion between warning groups with `prop.test`. One subtlety: when handed a table, `prop.test` treats the **first column as successes**, and alphabetical factor order puts `"no"` first - so we reorder deliberately:

```r
tab <- table(binti$warning_f, binti$school_disrupted)
tab <- tab[, c("yes", "no")]      # first column = disrupted (the "success" count)
tab
prop.test(tab)
#> 2-sample test for equality of proportions:
#> the disrupted share in each group, the difference, and its CI
```

The risk difference and its confidence interval are the interpretable quantity for decision-makers; the p-value only says whether the difference is distinguishable from zero.

## 7. Two categorical variables: chi-square

Is losing school materials related to the county?

```r
mat_tab <- table(binti$county, binti$school_materials_lost)
chisq.test(mat_tab)
#> Pearson's Chi-squared test: X-squared, df, p-value
```

Assumptions: expected cell counts should be at least ~5 (check with `chisq.test(mat_tab)$expected`); observations independent. Effect size, Cramer's V from the chi-square statistic:

```r
chi <- chisq.test(mat_tab)$statistic
n <- sum(mat_tab)
min_dim <- min(dim(mat_tab)) - 1
cramers_v <- sqrt(chi / (n * min_dim))
cramers_v
#> ~0.1 weak, ~0.3 moderate, ~0.5 strong (conventional benchmarks)
```

## 8. Bootstrap: inference without formulas

When a statistic is awkward (a heavily skewed variable like asset loss, a median, a ratio) or assumptions are doubtful, resample **with replacement** thousands of times and look at the spread of the statistic:

```r
losses <- binti$asset_loss_kes[!is.na(binti$asset_loss_kes)]
set.seed(2026)
boot_means <- replicate(2000, mean(sample(losses, replace = TRUE)))
quantile(boot_means, c(0.025, 0.975))   # 95% bootstrap CI for the mean loss
```

The bootstrap replaces theory with computation. It inherits the sample's skew rather than imposing a bell curve, and it works for statistics with no handy formula at all.

## 9. Reporting checklist for any test

- [ ] The question and the null hypothesis, in words.
- [ ] The test chosen and **why** (data type, assumptions).
- [ ] The estimate with its confidence interval (the headline).
- [ ] The test statistic and p-value (the evidence).
- [ ] An effect size in units a reader cares about (KES, days, percentage points).
- [ ] Limitations: sampling design, missing data, what inference does and does not claim.

## Check yourself (knowledge check)

1. What is a sampling distribution, and what does the CLT claim about it for means?
2. `as.numeric("3,5")` was Module 02; here: what does a p-value of 0.03 mean, and what are two things it does NOT mean?
3. Why does `prop.test(table(...))` need its columns reordered before use in this course's data?
4. Your two-group t-test gives p = 0.21 and Cohen's d = 0.9. What story do the two numbers tell together?
5. When would you bootstrap instead of using a t-based confidence interval?
6. True or false, and why: "The 95% CI [2.1, 4.8] means there is a 95% probability the true mean lies in [2.1, 4.8]."
7. Which assumptions of the chi-square test would you check, and how?
8. A colleague reports "the difference was significant (p < 0.05)" with n = 200,000. What is the missing half of the report?

*(Answers are in `solutions/README.md` - attempt first.)*

## Further reading

- OpenIntro Statistics, ch. 4-6 (free): https://www.openintro.org/book/os/ - the cleanest free treatment of sampling, CLT, and testing.
- StatQuest videos: "Hypothesis Testing" and "Confidence Intervals" (https://www.youtube.com/@statquest) - visual intuition.
- R for Data Science (2e), ch. 11 - EDA context for when formal tests are needed: https://r4ds.hadley.nz/

**Next:** Module 21 - Linear regression, where the two-group comparison generalizes to continuous predictors and multiple covariates.

## Free YouTube video and hands-on practice

Open the [free Module 38 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-38-inferential-statistics). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
