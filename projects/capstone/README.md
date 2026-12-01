# Capstone Project (Weeks 14-16)

## Purpose

The capstone is the portfolio-grade finish of the course: a complete, honest, reproducible analysis of a real, openly licensed dataset, published in your own GitHub repository. It is the work you show: the demonstration that you can take a question from vague to answerable, and take an answer from your laptop to the public.

Choose a dataset that satisfies the licensing and openness requirements described in `data/README.md`. Data you authored yourself can complement it, but the headline analysis must rest on data you did not fabricate.

## Requirements

1. **A real question.** Scoped with the SMART framework from Module 35 and recorded in your README.
2. **An audited dataset.** Apply your `audit_dataset()` habits at the start: row counts, duplicate keys, missingness, value ranges, and a written data dictionary.
3. **A reproducible pipeline.** Relative paths, documented dependencies, seeded randomness, and a top-to-bottom run from a fresh session.
4. **At least one model with honest evaluation.** Cross-validated, compared against a simple baseline, preprocessing leakage-free, and interpreted with its limits.
5. **A written report a non-technical reader can follow.** Plain language up front, technical detail below, every figure labeled and captioned.
6. **A public GitHub repository of your own.** A clear README, an organized structure (`data/`, scripts, `outputs/`), and the rendered report.

## Milestone plan

Milestone weeks follow `PROGRESS.md`; the notes below connect each week to its module.

### Week 14 - Scoping (Module 35)

- Choose the dataset and confirm it meets the `data/README.md` policy.
- Write your SMART question and identify the minimum indicator that answers it.
- Run the dataset audit and record its results in the repository.
- Sketch the pipeline skeleton (folders, script names, output locations) and the simple baseline you intend to beat.

### Week 15 - Analysis (Module 36)

- Clean the data with a documented cleaning log.
- Build the modeling workflow: recipe, model, resampling, metric set.
- Compare at least one model against the baseline; iterate deliberately, not endlessly.
- Draft the interpretation: what the numbers say, and what they do not say.

### Week 16 - Portfolio and publishing (Module 37)

- Finish the written report for a non-technical reader.
- Polish the README: question, data source and license, headline finding, reproduction instructions.
- Publish the repository, then walk through it as a stranger would: can everything be reproduced from the README alone?
- Record your final self-assessment against the rubric below.

## Grading rubric

| Dimension | Weight | What excellent looks like |
|---|---|---|
| Correctness | 40% | The question is answered by the analysis; the model is evaluated on held-out data; every number in the report traces back to the pipeline. |
| Code quality | 25% | Functions do one job; names are consistent; the code reads top to bottom; comments explain decisions. |
| Reproducibility | 20% | A fresh session reruns everything from the README; seeds documented; paths relative; dependencies stated. |
| Interpretation | 15% | Claims match the evidence; the baseline comparison is honest; limits are stated; a non-technical reader finishes understanding the finding. |

Portfolio presentation expectations, assessed alongside the rubric: the repository is public and navigable at a glance; the README answers what, why, and how-to-reproduce within the first screen; folders follow a predictable layout; the rendered report is linked from the README; and the commit history shows the project developing rather than arriving as a single dump.

## Final submission checklist

- [ ] The README states the question, the data source and its license, the headline finding, and reproduction instructions.
- [ ] The dataset audit results are recorded in the repository.
- [ ] The pipeline runs top to bottom from a fresh session.
- [ ] `set.seed()` is documented; no absolute paths anywhere.
- [ ] At least one model is cross-validated, leakage-free, and compared against a baseline.
- [ ] The report is readable by a non-technical reader, with labeled and captioned figures.
- [ ] The repository is public, organized, and contains the rendered report.
- [ ] Your self-assessment against the four rubric weights is written down.
