# Module 39 - Solutions

**Attempt first.** Solutions reference `39_design_causality.R` outputs; seeded draws make results reproducible.

## Guided

### G1. Watch the bias move

The **adjusted** coefficient hovers near 0.1 across seeds; the **naive** one drifts toward ~0.3. Reason: the naive comparison pools over urban residence, and urban households both receive cash more often and have better outcomes - so part of the urban advantage is credited to cash. The bias is systematic (same direction every seed), which is why it is dangerous: averaging more data does not remove it.

### G2. Design and analyze your own experiment

```r
set.seed(2026)
n <- 600
urban <- rbinom(n, 1, 0.7)
y0 <- 0.3 * urban + rnorm(n, 10, 2)
treat <- sample(c(0, 1), n, replace = TRUE)
y <- y0 + 1.0 * treat
tapply(urban, treat, mean)                 #> both near 0.7: balanced
t.test(y[treat == 1], y[treat == 0])       #> difference near 1.0
```

The estimate lands close to 1.0 with a CI roughly of width 0.5-0.6 at n = 600 (about +/-0.3). Balance on `urban` holds despite its 0.7 prevalence - randomization balances confounders at *any* prevalence.

### G3. A/B verdict

Pattern (with your session's numbers): "Variant B converted an estimated 3 percentage points better (12% vs 15%; 95% CI [about 0.1pp, 5.9pp]; p = [your value]). At n = 1000/arm the lower CI bound is barely above zero, so the evidence is suggestive but thin - I would extend the test rather than ship on this alone." Note the honest move: the decision cites the CI width, not just the p-value.

### G4. Simpson in your own words

Hospital B received 270 small-stone and 80 large-stone cases - i.e., **77% of B's patients were the easy small-stone cases**, versus 25% for A (87 of 350). Sentence: "Hospital B's better-looking average is an artifact of treating mostly easier cases; within both easy and hard cases, Hospital A does better."

## Independent

### I1. Confounder hunt

```r
binti <- read.csv(file.path("data", "binti-rising",
                            "kobo-household-survey_synthetic_2026.csv"),
                  stringsAsFactors = FALSE)
tapply(binti$household_size, binti$early_action_cash_received, mean, na.rm = TRUE)
tapply(binti$asset_loss_kes, binti$early_action_cash_received, mean, na.rm = TRUE)
```

If the cash group's household size or losses differ, that difference is selection, not causation. DAG: `county -> cash receipt` (program targeting), `county -> asset loss` (flood exposure differs by county), `household size -> asset loss` (more assets at risk). Blocking regression: `lm(asset_loss_kes ~ early_action_cash_received + county + household_size, data = binti)` - adjusting for the backdoor paths through county and household size. (Cash amount column arrives as text with commas; if you use amounts, clean it first as in Module 14.)

### I2. Detect a Simpson reversal

Example construction (yours may differ): clinic X treats 900 mild (810 survive) and 100 severe (20 survive); clinic Y treats 100 mild (95 survive) and 900 severe (380 survive). Strata: X mild 90% > Y mild 95%? - adjust your numbers until **both** strata favor X while aggregate favors Y (X total 830/1000 = 83%, Y total 475/1000 = 47.5%: in this sketch Y loses everywhere - flip roles: give Y the mild-heavy mix). Verify with:

```r
clinic <- data.frame(
  clinic  = rep(c("X", "Y"), each = 2),
  severity = rep(c("mild", "severe"), times = 2),
  treated = c(900, 100, 100, 900),
  survived = c(810, 20, 95, 380)
)
clinic$rate <- clinic$survived / clinic$treated
aggregate(cbind(treated, survived) ~ clinic, data = clinic, sum)
```

The rule you must satisfy: stratum-wise winner X, aggregate winner Y - achievable whenever the worse-stratum dominates one clinic's caseload. If your first attempt fails, swap the caseload mixes and recompute.

### I3. Power curve

`power_sim(500)` is typically around 0.3-0.45; `power_sim(1000)` around 0.5-0.6; `power_sim(2000)` around 0.75-0.85; `power_sim(4000)` above 0.9. Power first reliably exceeds 0.8 near n = 2000/arm for a 3pp difference on a 12-15% base. The curve is S-shaped; small-n gains are steep, then flatten. (Simulated values vary slightly by seed - state ranges, not false precision.)

### I4. Critique a headline

- **Confounder:** program placement - counties with better infrastructure both run programs and displace less. *Check:* compare `displacement_days` by `county` first (is displacement county-driven?).
- **Selection:** programs launched where floods were *already* less damaging. *Check:* compare pre-outcome covariates (`household_size`, geography proxies) across counties.
- **Reverse causality:** counties with historically low displacement found it easiest to adopt programs. *Check:* look for program timing vs flood timing (not fully identifiable in the synthetic data - say so).
- **Chance:** sample noise. *Check:* the Module 38 test kit - estimate + CI + effect size instead of a bare p-value.

Any check the course data cannot support must be named as unanswerable, not papered over.

## Knowledge-check answer key

1. Plausible confounders: income/wealth (buys coffee and buys healthcare) and smoking (coffee drinkers differ in smoking); DAG arrows both point *into* longevity and *into* coffee consumption.
2. `lm(y ~ x + z)` blocks the backdoor path x <- z -> y by conditioning on z; `lm(y ~ x)` leaves it open, so the x coefficient mixes the causal effect with the confounder's contribution - a consistent, wrong number, not just noise.
3. Randomization balances *unobserved* confounders too (in expectation); adjustment can only block confounders you thought to measure.
4. Repeated testing inflates the chance of at least one spurious p < 0.05: five independent peeks roughly triple the 5% false-positive risk. Fix the sample size and analysis in advance.
5. "The hospital with the better overall survival rate was actually worse for both easy and hard patients - its average looked good only because it received mostly easy cases."
6. A balance check compares treated/untreated means on observed baseline variables. It can detect broken randomization on what you can see; it cannot prove balance on unobservables - only randomization can claim that in expectation.
7. Causality claims require no unmeasured confounding: adjustment removes bias only for measured confounders, and the DAG must justify that the measured set is sufficient. Residual confounding remains possible; the claim should be "adjusted estimate, under the stated assumptions".
