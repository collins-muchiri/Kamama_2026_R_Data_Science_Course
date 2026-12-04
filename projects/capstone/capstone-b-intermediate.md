# Capstone Tier B - Statistical Investigation

**Level:** L5, Tier B (weights in `RUBRIC.md`: correctness 40 / code 20 /
reproducibility 15 / interpretation 25)  
**Load:** plan six weeks (Weeks 27-32 in the current Standard plan); duration is not learner-pilot validated.    
**Prerequisites:** Stages 0-5 complete (modules 00-21, 38, 39; Module 40
optional)

---

## Who this tier is for

Learners who want the course's full statistical depth as their exit
artifact: a question-driven investigation that carries an inference chain
from data to an argued conclusion, including a regression model with
diagnostics and an explicit causal-reasoning discussion. This is the tier
that exercises Modules 19-21, 38 and 39 hardest.

## Learning goals

1. Translate a real-world question into an answerable statistical question,
   including what would count as evidence.
2. Run a defensible inference chain: exploratory audit -> test/interval ->
   regression with diagnostics -> interpretation with effect sizes.
3. Reason about causality explicitly: confounders, what randomization would
   fix, what a DAG says about your design, where Simpson's paradox could
   bite (Module 39).
4. Compare against the simple approach and state what you cannot conclude.

## Deliverables

A public GitHub repository of your own containing:

- `README.md` - question, data source + license, headline finding with its
  uncertainty, reproduction instructions.
- `data/` + provenance statement (source, license, retrieval date,
  modifications).
- `scripts/` - audit, clean, inference, regression/diagnostics, figures.
- `outputs/` - the rendered report; a causal-reasoning section is required
  content, not an appendix.
- `SELF_ASSESSMENT.md`.

## Suggested datasets (from `data/DATASETS.md`)

- World Bank Kenya + neighbors: does the under-5 mortality decline hold
  after adjusting for GDP and urbanization? (regression + inference)
- WHO GHO immunization or mortality indicators: county/country contrasts
  with chi-square and regression.
- binti-rising (in-repo, synthetic): does early-warning receipt associate
  with less school disruption? An explicit teaching ground for confounding
  - the dataset README's framing rules apply.
- KNBS + openAfrica county tables for a Kenyan county-level investigation.

## Week plan

| Week | Focus | Evidence |
|---|---|---|
| 14 | Scoping (Module 35): SMART question; hypothesis sketch; audit; planned tests + model + baseline | audit + analysis plan |
| 15 | Analysis (Module 36): inference (Module 38 skills), regression with full diagnostics (Module 21), causal reasoning section (Module 39) | scripts + draft findings |
| 16 | Portfolio (Module 37): report, README, honest limits, self-assessment | public repo |

## Quality bars (what distinguishes a Proficient Tier B)

- Every test's assumptions checked on the record (not silently ignored).
- Effect sizes with confidence intervals; p-values never presented alone.
- Regression diagnostics run and discussed: residual structure,
  influential points, collinearity (VIF), functional form.
- The causal-reasoning section names at least: two plausible confounders,
  the direction of the bias they could cause, and what design change
  (randomization, matching, more data) would address them.
- A baseline comparison: the simple answer (means, proportions, naive
  differences) is stated next to the modeled answer, with a sentence on
  what the modeling added.

## Submission checklist

- [ ] README states question, source + license, headline finding with
      uncertainty, reproduction steps.
- [ ] Dataset audit recorded; cleaning log written.
- [ ] Scripts run top-to-bottom from a fresh session; relative paths;
      seeds documented.
- [ ] At least one inferential test AND one regression model, both with
      assumptions checked and discussed.
- [ ] Effect sizes and CIs reported; p-values never stand alone.
- [ ] Causal-reasoning section present (confounders, bias direction,
      design remedies).
- [ ] Baseline comparison present and honest.
- [ ] Limitations section; data-provenance statement; AI-use disclosure.
- [ ] Self-assessment against the four weights recorded.

## Stretch goals (optional, Advanced)

- A power analysis for your main test (Module 39 simulation skills).
- A Bayesian re-analysis of one estimate using Module 40's grid recipe,
  with prior-sensitivity discussion.
- Interaction terms or a simple logistic model where the question warrants
  it, with honest interpretation of coefficients.
