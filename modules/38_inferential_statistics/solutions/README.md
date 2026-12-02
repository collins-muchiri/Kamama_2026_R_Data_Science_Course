# Module 38 - Solutions

**You should have attempted every task before opening this file.** These solutions use the Binti Rising survey exactly as loaded in `38_inference.R`. Where output depends on randomness, the code fixes it with `set.seed(2026)`; the numbers below describe the *shape* of what you should see, and your job is to reproduce them in your session.

## Guided

### G1. Standard error by hand

```r
ages <- binti$respondent_age[!is.na(binti$respondent_age)]
mean(ages)
sd(ages)
sd(ages) / sqrt(length(ages))          # the standard error

set.seed(2026)
se_sim <- sd(replicate(2000, mean(sample(ages, 30))))
se_sim
```

The simulated SE (spread of resample means) should sit within a few percent of the formula value - that agreement *is* the CLT made visible. The two numbers differ only because the formula uses s from one sample and the simulation draws 2000 of them.

### G2. CI of the mean vs CLT shortcut

```r
t.test(ages)$conf.int
se <- sd(ages) / sqrt(length(ages))
c(mean(ages) - 1.96 * se, mean(ages) + 1.96 * se)
```

The endpoints land close but not identical: the t-based interval uses the t distribution (slightly wider tails, honest for smaller n), while 1.96 is the large-sample normal shortcut. With a few hundred observations the gap is negligible - but the t interval is never worse, so the habit is to use `t.test()`.

### G3. Warning and displacement

```r
t.test(displacement_days ~ warning_f, data = binti)
# ... plus the Cohen's d block from the lesson
```

Your report sentence should follow this pattern (fill in your session's numbers):

> Households that received an early warning were displaced an estimated [difference] days [less/more] (95% CI [lo, hi]; Welch t = [t], p = [p]; Cohen's d = [d]). The effect size is [small/moderate], so even where the difference is statistically distinguishable, the operational takeaway is [state it cautiously - e.g., warning timing may matter, but this synthetic survey alone cannot establish impact].

If your d lands near 0.2-0.4, say "small"; resist upgrading language beyond what d supports.

### G4. Proportions, deliberately reordered

```r
tab <- table(binti$warning_f, binti$school_disrupted)
tab2 <- tab[, c("yes", "no")]
prop.test(tab2)
```

Column order matters because `prop.test()` reads the **first column as the success count** for each row. Alphabetical factor order puts `"no"` first, which would silently measure the *non*-disrupted share. Explicit reordering (`tab[, c("yes", "no")]`) makes the intention visible and the result correct - the same discipline as naming arguments instead of relying on position.

The risk difference and its CI come from `diff(prop.test(tab2)$estimate)` and `prop.test(tab2)$conf.int` - report them in percentage points.

### G5. Bootstrap the mean asset loss

```r
losses <- binti$asset_loss_kes[!is.na(binti$asset_loss_kes)]
set.seed(2026)
boot_means <- replicate(2000, mean(sample(losses, replace = TRUE)))
quantile(boot_means, c(0.025, 0.975))

se <- sd(losses) / sqrt(length(losses))
c(mean(losses) - 1.96 * se, mean(losses) + 1.96 * se)
```

The bootstrap interval is typically a little wider and slightly asymmetric: losses are right-skewed, and the bootstrap inherits that skew while the CLT shortcut forces a symmetric bell. Neither is "wrong"; the bootstrap is the more honest picture for a skewed variable.

## Independent

### I1. Chi-square and Cramer's V

```r
mat_tab <- table(binti$county, binti$school_materials_lost)
chisq.test(mat_tab)$expected          # all expected counts >= ~5?
chi <- chisq.test(mat_tab)$statistic
v <- sqrt(unname(chi) / (sum(mat_tab) * (min(dim(mat_tab)) - 1)))
v
```

Sentence pattern: "Materials loss [is / is not] clearly associated with county (chi-square p = [p], Cramer's V = [v], a [weak/moderate] association)." If any expected count is below ~5, note the limitation and mention the bootstrap/permutation alternative.

### I2. Median bootstrap

```r
set.seed(2026)
boot_med <- replicate(2000, median(sample(losses, replace = TRUE)))
quantile(boot_med, c(0.025, 0.975))
```

Prefer the median when the distribution is skewed and the stakeholder question is about the "typical" household: the mean chases the long right tail (a few very large losses), the median does not. With the bootstrap, the median now has an honest interval too.

### I3. Sensitivity of the CLT

```r
ratio <- binti$asset_loss_kes / binti$household_size
ratio <- ratio[is.finite(ratio) & ratio > 0]
set.seed(2026)
m100 <- replicate(5000, mean(sample(ratio, 100, replace = TRUE)))
hist(m100, breaks = 40)
```

At n = 100 the mean's sampling distribution is close to normal even though the raw ratios are strongly skewed - CLT is doing heavy lifting. At n = 10 you will usually still see visible right-skew: "sufficiently large" depends on how heavy the tail is. Practical rule: the heavier the tail, the more you lean on the bootstrap.

### I4. The missing half of the report

```r
tana <- binti$county == "Tana River"
other <- !tana & !is.na(binti$asset_loss_kes)
losses_t <- binti$asset_loss_kes[tana & !is.na(binti$asset_loss_kes)]
losses_o <- binti$asset_loss_kes[other]
t.test(losses_t, losses_o)$estimate          # difference in means
t.test(losses_t, losses_o)$conf.int          # its 95% CI
# Cohen's d with the same pooled-SD pattern as G3
```

Rewritten sentence pattern:

> Mean asset losses among surveyed Tana River households were [difference] KES higher (95% CI [lo, hi] KES) than in the other surveyed counties; the standardized difference (Cohen's d = [d]) is [small/moderate/large]. Significance alone (p < 0.001) says only that the difference is hard to explain by sampling noise - not how big it is, nor that county membership caused the losses.

The teaching point: a p-value is never a complete report. Estimate, interval, effect size, and limitation - or it did not happen.

## Knowledge-check answer key

1. **Sampling distribution:** the distribution a statistic (e.g., the mean) would take across all possible samples of the same size. The **CLT** states that for sufficiently large n this distribution is approximately normal, centred on the true mean, with standard error s/sqrt(n) - regardless of the raw data's shape.
2. p = 0.03 means: *if the null were true*, data at least this extreme would appear about 3% of the time. It does NOT mean (a) the null has a 3% chance of being true, nor (b) the result had a 3% chance of being "random luck".
3. `prop.test()` treats the first column as successes; alphabetical order puts `"no"` first, which would measure the non-disrupted share. Reordering to `[, c("yes", "no")]` makes the measured quantity explicit.
4. p = 0.21 says the observed gap is compatible with sampling noise; d = 0.9 says the gap in this sample is large in standard units. Together: either the study is underpowered to detect a real large effect, or the observed large d is a small-sample fluke - report the CI for d, not just the p-value.
5. When the statistic's sampling distribution has no tidy formula or assumptions are doubtful: skewed data, medians, ratios, small samples, complex statistics. The bootstrap estimates the sampling distribution by resampling.
6. **False.** The 95% describes the procedure: of all intervals built this way, about 95% capture the true mean. The one you computed either does or does not - the probability statement is about the method, not the realized interval.
7. Expected cell counts (check `chisq.test(tab)$expected`, roughly >= 5 per cell) and independence of observations. If expected counts are small: collapse sparse categories, collect more data, or use a permutation test.
8. The estimate with its confidence interval and an effect size. With n = 200,000, near-zero effects become "significant"; without the magnitude, the sentence is uninterpretable.
