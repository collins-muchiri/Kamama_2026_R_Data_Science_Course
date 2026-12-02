# Module 39 - Exercises

**Attempt guided tasks with hints; attempt independent tasks before opening `../solutions/README.md`.**

## Part 1 - Guided

### G1. Watch the bias move `[Required]`

Run the section-1 simulation with seeds 1-5 (the script does this). Record naive and adjusted coefficients each time. Which one hovers near the true 0.1, and which drifts toward 0.2 + 0.1 = 0.3 territory? Explain why in one sentence.

*Hint:* the naive coefficient converges to E[y|treated] - E[y|untreated], not the causal effect.

### G2. Design and analyze your own experiment `[Required]`

Modify the section-2 simulation: make the true effect 1.0, the urban share 0.7, and n = 600. Run the balance check and the t-test. Report the estimated effect and its CI.

*Hint:* change `y0 <- 0.3 * urban + ...` weighting, `rbinom(n, 1, 0.7)`, `treat <- sample(...)`, effect added as `y0 + 1.0 * treat`.

### G3. A/B verdict `[Required]`

For the section-3 test, write the decision sentence: estimated difference, 95% CI, p-value, and whether you would ship variant B at n = 1000/arm.

*Hint:* pull `pt$estimate`, `pt$conf.int`, `pt$p.value` individually.

### G4. Simpson in your own words `[Required]`

Recompute the kidney-stone table's stratum rates and totals by hand-checking the script output. Which hospital received more large-stone (hard) cases, and what share of its patients were hard cases?

*Hint:* `simpson[simpson$severity == "large", ]`.

## Part 2 - Independent

### I1. Confounder hunt in the course data

In the Binti Rising survey, households that received anticipatory cash (`early_action_cash_received`) might differ systematically from others. Compare mean `household_size` across cash groups, then compare mean `asset_loss_kes`. Propose a DAG linking county, household size, cash receipt, and asset loss, and say which regression you would run to block the backdoor path.

### I2. Detect a Simpson reversal

Simulate your own paradox: two clinics, one gets mostly mild cases. Construct counts (like section 5) such that the better clinic loses in aggregate. Verify with `aggregate()` and per-stratum rates.

### I3. Power curve

Using `power_sim()`, estimate power at n = 500, 1000, 2000, 4000 for a 3pp true difference. Sketch (mentally or on paper) the power-vs-n curve and state the n at which power first exceeds 0.8.

### I4. Critique a headline

"Counties that ran early-warning programs had fewer displaced households." List four rival explanations from section 1 and one check you could run *with the course data* for each.

## Checkpoint

- [ ] I can name and illustrate all four rival explanations for an association.
- [ ] I demonstrated confounding bias numerically and removed it.
- [ ] I analyzed an A/B test with estimate, CI, and effect size.
- [ ] I can spot a Simpson reversal from a table.
