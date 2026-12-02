# Module 39 - Experimental design and causal reasoning

**Estimated time:** 5 hours  
**Prerequisites:** Module 38 - Inferential statistics; Module 21 - Linear regression  
**Track:** Required  
**Stage:** 5 (Statistical modeling)

## Learning Objectives

By the end of this module you will be able to:

1. Explain why correlation is not causation, and identify a confounder in a real analysis. [Understand]
2. Draw a small causal diagram (DAG) with treatment, outcome, and confounders, and name the paths that bias an estimate. [Understand]
3. Demonstrate confounding bias numerically by simulation, and remove it by adjusting in a regression. [Apply]
4. Explain why randomization balances confounders, and verify balance in a simulated experiment. [Apply]
5. Analyze an A/B test as a randomized experiment with `prop.test`. [Apply]
6. Detect Simpson's paradox: a reversed conclusion when a confounder is ignored. [Analyze]
7. State, for any observational claim, the main alternative explanations (confounding, selection, reverse causality, chance). [Evaluate]

Module 38 taught you to test whether a difference is distinguishable from noise. This module asks the harder question: is the difference a *causal effect*? The answer depends on how the data were generated, not on the statistics. The companion script is `39_design_causality.R`.

## 1. Correlation is not causation

Cash-transfer households in the Binti Rising survey have different outcomes from non-recipient households. Did the cash cause it - or are recipient households different in ways that matter? Four rival explanations apply to almost any observational association:

1. **Confounder:** a third variable causes both treatment and outcome.
2. **Selection:** who ends up "treated" is chosen non-randomly.
3. **Reverse causality:** the outcome drives the treatment.
4. **Chance:** sampling noise (Module 38's business).

## 2. Causal diagrams (DAGs), drawn simply

A DAG (directed acyclic graph) is just arrows between variables with meanings: an arrow A -> B means "A influences B". For the cash-transfer question:

```text
urban residence ─────> receives cash        (confounder path)
      │                 │
      └──────> household outcome <───┘
```

A **backdoor path** (treatment <- confounder -> outcome) biases the naive comparison. The fix is to *block* the path: condition on the confounder (stratify, or include it in a regression), or break it at the source by randomizing who gets treated.

## 3. See the bias, then remove it (simulation)

We simulate a world where cash genuinely helps slightly (+0.1) and urban households both receive cash more often and do better anyway (+0.2):

```r
set.seed(2026)
n <- 5000
z <- rbinom(n, 1, 0.5)                # z: urban residence (confounder)
x <- rbinom(n, 1, 0.3 + 0.4 * z)      # x: receives cash (more likely if urban)
y <- 0.2 * z + 0.1 * x + rnorm(n)     # y: outcome

coef(lm(y ~ x))       # naive estimate - inflated by the confounder
coef(lm(y ~ x + z))   # adjusted estimate - recovers the true 0.1
```

Run it and compare the two `x` coefficients. The naive model does not merely add noise; it reports a *wrong number*, consistently. Adjustment in a regression is blocking the backdoor path.

## 4. Randomization: why experiments are the gold standard

If treatment is assigned by coin flip, the confounders - known and unknown - end up balanced *in expectation* across groups. Simulate an experiment and check:

```r
set.seed(2026)
n <- 400
urban <- rbinom(n, 1, 0.5)            # a pre-existing characteristic
y0 <- 0.3 * urban + rnorm(n, 10, 2)   # potential outcome without treatment
treat <- sample(c(0, 1), n, replace = TRUE)   # randomization
y <- y0 + 0.5 * treat                 # true effect = 0.5

tapply(urban, treat, mean)            # balance check: similar shares
t.test(y[treat == 1], y[treat == 0])  # estimates the effect without knowing urban existed
```

The balance check is the experiment's hygiene: large imbalances on observed variables hint at a broken randomization. Unobserved confounders are balanced too - that is the entire advantage over observational adjustment.

## 5. A/B testing in practice

An A/B test is a randomized experiment with a yes/no outcome. Two message variants, conversion recorded:

```r
successes <- c(120, 150)   # variant A, variant B converted
trials    <- c(1000, 1000)
prop.test(successes, trials)
#> difference in proportions + CI + p-value

# Effect size for the decision:
(150/1000) - (120/1000)    # 3 percentage points
```

Design notes that make A/B tests trustworthy: decide the sample size *before* looking (peeking invalidates the p-value), keep the assignment honest, and pre-register the metric. Sample-size intuition by simulation:

```r
set.seed(2026)
power_sim <- function(n, p1 = 0.12, p2 = 0.15) {
  hits <- replicate(1000, {
    a <- rbinom(1, n, p1); b <- rbinom(1, n, p2)
    prop.test(c(a, b), c(n, n))$p.value < 0.05
  })
  mean(hits)
}
power_sim(1000)   # probability of detecting a true 3pp difference at n=1000/arm
power_sim(3000)   # grows as n grows: this is statistical power
```

## 6. Simpson's paradox: the reversed table

The published kidney-stone study (Charig et al., 1986; the standard textbook example) compared open surgery (A) with percutaneous nephrolithotomy (B):

```r
simpson <- data.frame(
  hospital = rep(c("A", "B"), each = 2),
  severity = rep(c("small", "large"), times = 2),
  treated  = c(87, 263, 270, 80),
  success  = c(81, 192, 234, 55)
)
simpson$rate <- simpson$success / simpson$treated
simpson

aggregate(success / treated ~ hospital, data = simpson, FUN = sum)  # careful!
```

Compute properly - aggregate totals and per-stratum rates:

```r
by_hosp <- aggregate(cbind(treated, success) ~ hospital, data = simpson, sum)
by_hosp$rate <- by_hosp$success / by_hosp$treated
by_hosp                       # B looks better overall

simpson$rate <- simpson$success / simpson$treated
simpson                       # A is better in BOTH severity strata
```

Treatment A wins within every stratum, yet loses overall - because B was given mostly the easier (small stone) cases. Severity is the confounder; the aggregate table blocked on nothing and lied. Any time a comparison pools over an imbalance, check the strata.

## 7. Reading an observational claim critically

For any headline like "X is associated with better Y", interrogate:

- What would the DAG look like? What paths are unblocked?
- Who selected into X? (Selection)
- Could Y cause X? (Reverse causality)
- Was any comparison pooled over an imbalance? (Simpson's paradox)
- Is the p-value doing the work of an effect size? (Module 38)

## Check yourself (knowledge check)

1. A study finds coffee drinkers live longer. Name two confounders that plausibly drive this, and sketch the DAG.
2. In the section-3 simulation, why is `lm(y ~ x + z)` trustworthy while `lm(y ~ x)` is not, given both are regressions?
3. What does randomization guarantee, in expectation, that adjustment cannot?
4. Why does peeking at an A/B test mid-run inflate the false-positive rate?
5. Construct one sentence explaining Simpson's paradox to a county official.
6. What is a balance check, and what can and cannot it detect?
7. "We adjusted for urban residence, so the estimate is causal." What is missing from that claim?

*(Answers in `solutions/README.md` - attempt first.)*

## Further reading

- Causal Inference: The Mixtape (free online draft by Scott Cunningham): https://mixtape.scunning.com/ - ch. 1-2 for DAGs and selection bias.
- "Statistical Rethinking" lecture 0-2 videos (Richard McElreath) - the DAG mindset.
- OpenIntro Statistics, ch. 1.3 - experiments vs observational studies.

**Next:** Module 23 - Machine learning fundamentals with tidymodels (Stage 6). For the optional Bayesian companion, take Module 40 first.

## Free YouTube video and hands-on practice

Open the [free Module 39 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-39-experimental-design-and-causal-reasoning). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
