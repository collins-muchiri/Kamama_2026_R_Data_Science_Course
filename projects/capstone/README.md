# Capstone Project (Weeks 27-32 in the Standard plan) - choose your tier

## Purpose

The capstone is the portfolio-grade finish of the course: a complete,
honest, reproducible analysis of a real, openly licensed dataset, published
in your own GitHub repository. It is the work you show: the demonstration
that you can take a question from vague to answerable, and take an answer
from your laptop to the public.

Choose a dataset that satisfies the licensing and openness requirements
described in `data/README.md` and the verified catalog
`data/DATASETS.md`. Data you authored yourself can complement it, but the
headline analysis must rest on data you did not fabricate.

## Choose your tier (v2.0)

| Tier | Brief | You demonstrate | Rubric weights (C / Q / R / I) |
|---|---|---|---|
| **A - Beginner EDA** | [`capstone-a-beginner.md`](capstone-a-beginner.md) | a complete, honest exploratory analysis of one public dataset, with inferential statistics | 35 / 20 / 20 / 25 |
| **B - Statistical investigation** | [`capstone-b-intermediate.md`](capstone-b-intermediate.md) | question-driven inference, regression with diagnostics, explicit causal reasoning | 40 / 20 / 15 / 25 |
| **C - End-to-end predictive modeling** | [`capstone-c-advanced.md`](capstone-c-advanced.md) | full tidymodels pipeline: resampling, tuning, honest evaluation, interpretability | 40 / 25 / 20 / 15 |

Common rubric, bands, and mandatory items: [`RUBRIC.md`](RUBRIC.md).
Choosing Tier A or B is a supported, respectable completion path - pick the
tier that matches your track (`docs/LEARNING_PATH.md`) and record the
choice in `PROGRESS.md`.

## Requirements (all tiers)

1. **A real question.** Scoped with the SMART framework from Module 35 and
   recorded in your README.
2. **An audited dataset.** Row counts, duplicate keys, missingness, value
   ranges, and a written data dictionary.
3. **A reproducible pipeline.** Relative paths, documented dependencies,
   seeded randomness, and a top-to-bottom run from a fresh session.
4. **Honest evaluation.** A simple baseline compared, preprocessing
   leakage-free, assumptions checked - specifics per tier.
5. **A written report a non-technical reader can follow.** Plain language
   up front, technical detail below, every figure labeled and captioned.
6. **A public GitHub repository of your own.** Clear README, organized
   structure (`data/`, scripts, `outputs/`), rendered report.

## Milestone plan

Milestone weeks follow `PROGRESS.md`; the notes below connect each week to
its module.

### Week 14 - Scoping (Module 35)

- Choose the dataset and confirm it meets the `data/README.md` policy.
- Write your SMART question and identify the minimum indicator that
  answers it.
- Run the dataset audit and record its results in the repository.
- Sketch the pipeline skeleton (folders, script names, output locations)
  and the simple baseline you intend to beat.

### Week 15 - Analysis (Module 36)

- Clean the data with a documented cleaning log.
- Build the analysis/modeling workflow your tier brief specifies.
- Compare against the baseline; iterate deliberately, not endlessly.
- Draft the interpretation: what the numbers say, and what they do not say.

### Week 16 - Portfolio and publishing (Module 37)

- Finish the written report for a non-technical reader.
- Polish the README: question, data source and license, headline finding,
  reproduction instructions.
- Publish the repository, then walk through it as a stranger would: can
  everything be reproduced from the README alone?
- Record your final self-assessment against `RUBRIC.md`.

## Final submission checklist

- [ ] The README states the question, the data source and its license, the
      headline finding, and reproduction instructions.
- [ ] The dataset audit results are recorded in the repository.
- [ ] The pipeline runs top to bottom from a fresh session.
- [ ] `set.seed()` is documented; no absolute paths anywhere.
- [ ] Evaluation is honest per your tier's quality bars (baseline
      comparison mandatory at every tier).
- [ ] The report is readable by a non-technical reader, with labeled and
      captioned figures.
- [ ] The repository is public, organized, and contains the rendered report.
- [ ] Data-provenance statement and AI-use disclosure included.
- [ ] Your self-assessment against `RUBRIC.md` weights is written down.
