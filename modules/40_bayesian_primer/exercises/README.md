# Module 40 - Exercises

**Attempt before opening `../solutions/README.md`.**

## Part 1 - Guided

### G1. Update twice `[Required]`

Start with prior Beta(2, 2). You observe 3 conversions in 5 visits, then 4 more in 10. Update sequentially (posterior -> new prior) and in one shot from the original prior with all 13 observations. Do the two posteriors match? Why must they?

*Hint:* sequential: Beta(2+3, 2+2) then Beta(5+4, 4+6); one-shot: Beta(2+7, 2+8).

### G2. Credible interval and a direct probability `[Required]`

For the lesson's Beta(9, 5) posterior, report the median, the 95% credible interval, and the posterior probability that the rate exceeds 0.5. Put all three in one sentence.

*Hint:* `qbeta()` twice, `pbeta(..., lower.tail = FALSE)`.

### G3. Compare with Module 38 `[Required]`

Compute `prop.test(7, 10)$conf.int` and the Beta(9, 5) credible interval. Report both and one sentence on why they are close here.

*Hint:* weak prior + moderate data -> near-coincident intervals.

### G4. Watch the prior fade `[Required]`

Run the lesson's section 5 comparison at n = 50 and n = 500 (same 70% success rate). At which n do the Beta(1,1)-prior and Beta(20,20)-prior posteriors become nearly identical?

*Hint:* compare `grid[which.max(...)]` at both n.

## Part 2 - Independent

### I1. Choose and defend a prior

A county programme historically reached about 60% of targeted households (dozens of prior rollouts, each 100-200 households). Choose a Beta prior centred near 0.6 with moderate concentration, justify its parameters, then update with a new rollout of 85 successes in 150. Report the posterior median and 95% credible interval.

### I2. Grid posterior, non-conjugate twist

Using the section-7 grid recipe, compute the posterior when the data are instead "at least 7 of 10" (i.e., 7 or more successes). The likelihood is now a sum of dbinom terms. Report the new median and interval and compare with the exact 7/10 answer.

### I3. Normal-Normal with your numbers

Set a prior mean of 40 litres and prior sd of 8 for daily household water use; observation sd 6; a survey of 25 households has mean 44. Compute the posterior mean and sd, and state in one sentence how much the data moved your belief.

### I4. The honesty test

A colleague reports: "The Bayesian credible interval is [0.55, 0.79], so the programme reached at least 55% of households with 95% probability." Identify the two things this sentence must disclose before it is defensible.

## Checkpoint

- [ ] I can run a conjugate Beta-Binomial update by hand and in R.
- [ ] I can state what a credible interval claims and how it differs from a CI.
- [ ] I showed a prior's influence and its fade with n.
- [ ] I can build a grid posterior when no shortcut exists.
