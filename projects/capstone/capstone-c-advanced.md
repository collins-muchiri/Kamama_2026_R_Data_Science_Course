# Capstone Tier C - End-to-End Predictive Modeling

**Level:** L5, Tier C (weights in `RUBRIC.md`: framework base - correctness
40 / code quality 25 / reproducibility 20 / interpretation 15)  
**Load:** plan six weeks (Weeks 27-32 in the current Standard plan); duration is not learner-pilot validated.    
**Prerequisites:** Stages 0-7 complete (modules 00-34 incl. 38-39; Module
40 recommended)

---

## Who this tier is for

Learners who want the full machine-learning pipeline as their exit
artifact: leakage-safe tidymodels workflows, resampling, tuning, honest
evaluation against a baseline, and interpretability - published as a
portfolio-grade repository. This is the tier for the Deep track and for
learners heading into data-science roles where ML engineering practice is
screened directly.

## Learning goals

1. Build a complete tidymodels pipeline: split -> recipe -> workflow ->
   resample -> tune -> evaluate, with preprocessing leakage-free.
2. Evaluate honestly: cross-validation, an explicit baseline, multiple
   metrics chosen to fit the question (not accuracy alone), and a held-out
   test used once, at the end.
3. Interpret the winning model (Module 28 skills) and connect
   interpretation back to the question.
4. Package everything reproducibly (Module 22/29/30/33 habits) into a
   repository a stranger can rerun from the README.

## Deliverables

A public GitHub repository of your own containing:

- `README.md` - question, data source + license, headline result with
  metric context, reproduction instructions.
- `data/` + provenance statement.
- `scripts/` - numbered pipeline: fetch/audit, clean, split+recipe,
  fit/baseline, tune, evaluate, interpret.
- `outputs/` - rendered report (model comparison table, ROC/curves,
  interpretation figures), parameterized-report output if you automate.
- `SELF_ASSESSMENT.md`.

## Suggested datasets (from `data/DATASETS.md`)

- World Bank / WHO panel data: predict a country-year outcome (e.g.,
  under-5 mortality band) - small, honest, forces leakage discipline on
  time-dependent features.
- binti-rising (in-repo, synthetic): predict `school_disrupted` from
  household features - the built-in outcome used by lab-08 and Modules
  23-28, so your capstone extends practiced ground.
- UCI ML Repository dataset of your choice (document the license).
- NASA POWER climate features joined to a county table (Tier C +
  climate-portfolio synergy; the fetch script pattern applies).

## Week plan

| Week | Focus | Evidence |
|---|---|---|
| 14 | Scoping (Module 35): prediction target + metric(s) chosen BEFORE seeing full results; audit; baseline definition; pipeline skeleton | audit + plan in repo |
| 15 | Modeling (Module 36): recipe + workflows; baseline fit; at least two candidate models; small deliberate tuning grid with documented seeds; cross-validation metrics; final held-out evaluation once | scripts + metrics table |
| 16 | Portfolio (Module 37): interpretation section; report; README; self-assessment | public repo |

## Quality bars (what distinguishes a Proficient Tier C)

- The evaluation metric(s) are chosen for the question (class imbalance ->
  precision/recall/F1 or AUC, not bare accuracy) and justified in the
  report.
- Preprocessing lives inside the recipe/workflow - fitted on training
  folds only - so no leakage is possible by construction.
- A naive baseline (majority class / mean / simple rule) is trained,
  evaluated identically, and reported next to the models.
- Tuning is deliberate (a small, documented grid), not an endless search;
  every seed recorded.
- The held-out test set is evaluated exactly once, at the end, and the
  report says so.
- Model interpretation (permutation importance, partial effects, or
  coefficient reading) with a plain-language "why" section and stated
  limits.

## Submission checklist

- [ ] README states question, source + license, headline result with
      metric context, reproduction steps.
- [ ] Dataset audit recorded; cleaning log written.
- [ ] Scripts run top-to-bottom from a fresh session; relative paths;
      every seed documented.
- [ ] Metric(s) chosen to fit the question and justified.
- [ ] Baseline trained and evaluated identically; comparison honest.
- [ ] At least two candidate models compared via cross-validation;
      preprocessing leakage-free (recipe/workflow).
- [ ] Held-out evaluation run once, at the end, stated in the report.
- [ ] Interpretation section connects model behavior to the question;
      limits stated.
- [ ] Data-provenance statement; AI-use disclosure.
- [ ] Self-assessment against the four weights recorded.

## Stretch goals (optional, Advanced)

- `renv`-locked environment (`renv.lock` committed) and a parameterized
  report for a second data slice (Modules 22/30/33 integration).
- A simple time-aware split for temporal data (Module 26 discipline) with
  the leakage discussion written out.
- Calibrated probability outputs or threshold selection tied to a stated
  cost of false positives vs false negatives.
