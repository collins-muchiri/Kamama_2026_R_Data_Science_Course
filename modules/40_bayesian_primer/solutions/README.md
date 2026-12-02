# Module 40 - Solutions

**Attempt first.** Seeded-free: all quantities are deterministic closed forms (grid results vary by grid resolution only).

## Guided

### G1. Update twice

```r
# sequential
qbeta(c(0.025, 0.5, 0.975), 2 + 3 + 4, 2 + 2 + 6)   # Beta(9, 10)
# one-shot
qbeta(c(0.025, 0.5, 0.975), 2 + 7, 2 + 8)           # Beta(9, 10)
```

They match **exactly** - same posterior parameters. Bayes updates are consistent: treating yesterday's posterior as today's prior (Bayesian learning over time) is equivalent to folding all data in at once. This coherence is one of the framework's main selling points.

### G2. Credible interval and a direct probability

```r
qbeta(c(0.5), 9, 5)
qbeta(c(0.025, 0.975), 9, 5)
pbeta(0.5, 9, 5, lower.tail = FALSE)
```

Sentence pattern: "The posterior median is [~0.65]; the 95% credible interval is [~0.39, ~0.86]; there is about a [~0.74] posterior probability that the true rate exceeds one half." (Verify the exact values in your session; the pattern is the deliverable.)

### G3. Compare with Module 38

```r
prop.test(7, 10)$conf.int
qbeta(c(0.025, 0.975), 9, 5)
```

They are close because the Beta(2,2) prior is weak and the interval midpoint lies in the data's neighbourhood. Divergence grows with informative priors or tiny samples: with prior Beta(20,20) the credible interval would shift visibly toward 0.5 while the frequentist CI would not move at all - it has no prior to move.

### G4. Watch the prior fade

At n = 50 the two posteriors still differ visibly in width and peak location; by n = 500 (350/150 split) their peaks sit within a grid cell of each other and the shapes nearly overlap. The likelihood swamps the prior as data accumulate - the practical rule is that prior choices matter most when data are scarce, which is exactly when you must disclose them.

## Independent

### I1. Choose and defend a prior

```r
# centred at 0.6 with moderate strength: Beta(12, 8) (mean 0.6,
# equivalent to ~20 prior observations)
prior_a <- 12; prior_b <- 8
qbeta(c(0.025, 0.5, 0.975), prior_a + 85, prior_b + 65)
```

Defense pattern: "The prior encodes [prior rollouts averaging ~60% reach]; Beta(12,8) adds the weight of about 20 hypothetical observations - informative enough to steady a 150-household sample, weak enough that 85/150 moves the median decisively toward the data." Always report the no-prior (Beta(1,1)) result alongside for comparison.

### I2. Grid posterior, non-conjugate twist

```r
grid <- seq(0.001, 0.999, by = 0.001)
prior <- dbeta(grid, 2, 2)
lik <- dbinom(7, 10, grid) + dbinom(8, 10, grid) +
       dbinom(9, 10, grid) + dbinom(10, 10, grid)
post <- prior * lik
post <- post / sum(post)
cum <- cumsum(post)
c(grid[which(cum >= 0.025)[1]],
  grid[which(cum >= 0.5)[1]],
  grid[which(cum >= 0.975)[1]])
```

The "at least 7" posterior shifts upward relative to the exact 7/10 posterior: the data are consistent with rates up to 1.0, so the likelihood no longer penalizes high p. Comparison sentence: "allowing better-than-observed outcomes raises the posterior median and tightens the upper tail around higher values."

### I3. Normal-Normal with your numbers

```r
mu0 <- 40; tau2 <- 8^2; sigma2 <- 6^2; n <- 25; ybar <- 44
prec <- 1/tau2 + n/sigma2
m <- (mu0/tau2 + n * ybar/sigma2) / prec
s <- sqrt(1/prec)
c(m, s)
```

The posterior mean lands near 43 (data-dominated: 25 observations at sd 6 outweigh a prior sd 8) with posterior sd near 1.2. Sentence: "A 4-litre data signal moved the central estimate from 40 to about 43, and uncertainty shrank from a prior sd of 8 to roughly 1.2."

### I4. The honesty test

Two mandatory disclosures:

1. **The prior** - the interval is conditional on it; without stating Beta(whatever), the probability claim is uninterpretable and unauditable.
2. **The model and data quality** - binomial sampling with independent households, correctly counted successes; a biased sample invalidates the posterior no matter how clean the arithmetic.

Optional third: clarify that the 95% is posterior belief under the model, not a long-run frequency guarantee.

## Knowledge-check answer key

1. Prior = belief about the unknown before data; likelihood = probability of the observed data given each possible parameter value; posterior = the renormalized product - belief after the data.
2. Conjugate means prior and posterior share the same family, so updating is parameter addition: Beta(2,2) + 3/5 -> Beta(5, 4).
3. `pbeta(0.5, 9, 5, lower.tail = FALSE)` is the posterior probability that the rate exceeds one half. A frequentist cannot say this because the parameter is treated as fixed - probability statements attach to procedures/data, not to the parameter itself.
4. Coincide: weak/uniform prior with moderate n (the Beta(9,5) vs prop.test case). Diverge: informative prior + small n - the credible interval follows the prior, the confidence interval follows only the data.
5. Defend: derive it from documented history/expert elicitation, state parameters openly, and show the posterior under a flat prior alongside. Stress-test: recompute under Beta(1,1) and a deliberately strong prior; report all three.
6. As n -> infinity the posterior mean converges to the sample mean (data precision dominates prior precision). Desirable because accumulated evidence should override prior belief - the model self-corrects.
