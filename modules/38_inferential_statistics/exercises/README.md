# Module 38 - Exercises

**Try the guided tasks first with the hints. Do the independent tasks without hints before opening `../solutions/README.md`.**

## Part 1 - Guided

### G1. Standard error by hand `[Required]`

Compute the mean respondent age, its standard deviation, and the standard error `s/sqrt(n)` directly with base R on the Binti Rising data. Then confirm that `sd(replicate(2000, mean(sample(ages, 30))))` lands close to your computed SE.

*Hint:* `mean(ages)`, `sd(ages)`, `sqrt(length(ages))`; reuse the `set.seed(2026)` convention.

### G2. CI of the mean vs CLT shortcut `[Required]`

Build the t-based 95% CI with `t.test(ages)$conf.int`, and the CLT shortcut interval `mean +/- 1.96 * SE`. How close are the two endpoints?

*Hint:* extract with `t.test(ages)$conf.int[1]` and `[2]`.

### G3. Warning and displacement `[Required]`

Run the two-sample t-test of `displacement_days` between warning groups, then compute Cohen's d. Write the one-sentence report: estimate (days), CI, p-value, effect size, and what the household-level decision implication is - or is not.

*Hint:* mirror the lesson's section 5 code; the report sentence is the deliverable.

### G4. Proportions, deliberately reordered `[Required]`

Compute the disrupted-schooling share among households that did and did not receive warnings, the risk difference, and its 95% CI with `prop.test`. Why does the column order matter?

*Hint:* `tab[, c("yes", "no")]` after `table(binti$warning_f, binti$school_disrupted)`.

### G5. Bootstrap the mean asset loss `[Required]`

With `set.seed(2026)` and 2000 resamples, produce the 95% bootstrap CI for mean `asset_loss_kes`. Compare with the CLT shortcut interval - which is wider, and why?

*Hint:* `sample(losses, replace = TRUE)` inside `replicate()`; `quantile()` for the endpoints.

## Part 2 - Independent

### I1. Chi-square and Cramer's V

Test whether `school_materials_lost` is associated with `county`. Check expected counts, then compute Cramer's V. Report the association strength in one sentence.

### I2. Median bootstrap

Bootstrap the **median** asset loss (2000 resamples, seed 2026) and report its 95% CI. In one sentence: when would you prefer reporting the median to the mean for losses?

### I3. Sensitivity of the CLT

Repeat lesson section 2's simulation with a strongly skewed variable: the ratio of `asset_loss_kes` to `household_size` (drop non-positive or missing). Does the sampling distribution of its mean still look normal at n = 100? What does that tell you about "sufficiently large"?

### I4. The missing half of the report

A colleague writes: "Households in Tana River lost significantly more (p < 0.001)." Using the course data, produce the numbers their report omitted: the estimated difference in mean loss (KES) with a 95% CI, and Cohen's d or a risk difference - whichever fits the question better - and rewrite their sentence properly.

## Checkpoint

- [ ] I can explain the sampling distribution without notes.
- [ ] I ran all four test families on the course data.
- [ ] I reported every test with an estimate + CI + effect size, not a bare p-value.
- [ ] My sentences would survive a non-technical county-official reader.
