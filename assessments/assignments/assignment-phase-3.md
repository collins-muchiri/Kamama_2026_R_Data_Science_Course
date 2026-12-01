# Assignment - Phase 3 (Weeks 9-13)

## Purpose

Phase 3 turned models into pipelines: tidymodels workflows, resampling, honest evaluation, automation with purrr, and parameterized reporting. This assignment asks for a pipeline that runs unattended and leaves evidence behind: exported results and a rendered report.

## The task

Write a pipeline script named `assignment_phase_3.R` that, from a fresh session and with no interaction:

1. Loads a course dataset (gapminder via the loader, or the Binti survey after cleaning it in a documented function).
2. Defines a modeling task (for example, predicting `lifeExp` from `gdpPercap`, `pop`, and `continent` in the gapminder 2007 data).
3. Trains and cross-validates at least two tidymodels models (for example a linear regression and a decision tree) on the same `vfold_cv()` folds with a shared `metric_set()`.
4. Writes the comparison results to `outputs/` as CSV.
5. Renders a parameterized R Markdown report (for example `assignment_phase_3_report.Rmd`) that takes at least one parameter (such as a continent or county name) and shows the results for that parameter value.

## Requirements

- [ ] `set.seed()` is called once, before any splitting or resampling, and the value is documented.
- [ ] Preprocessing lives in a recipe inside workflows, so no information leaks from held-out data.
- [ ] A simple baseline (the mean outcome, or the majority class) is computed and reported alongside the models.
- [ ] The test set, if used, is touched exactly once at the end.
- [ ] The report renders through `rmarkdown::render()` with explicit `params`, and the rendered output is saved under `outputs/`.
- [ ] The pipeline runs unattended: restart R, then `Rscript assignment_phase_3.R` completes with no errors and no manual steps.
- [ ] All paths are relative; the code uses the native pipe `|>`, snake_case names, and no `sapply()`.
- [ ] The final script prints a one-paragraph summary of what it did and what it found.

## Deliverables

1. `assignment_phase_3.R`
2. The parameterized report file `assignment_phase_3_report.Rmd`
3. The exported results and rendered report under `outputs/`.

## How this assignment is graded

The course rubric applies with these weights: Correctness 40%, Code quality 25%, Reproducibility 20%, Interpretation 15%. Here, reproducibility faces a harder test: the pipeline is run from a fresh session, exactly as your documentation describes.

## Self-grading

| Dimension | Weight | Ask yourself |
|---|---|---|
| Correctness | 40% | Are the metrics computed on held-out data only? Does the comparison include the baseline? |
| Code quality | 25% | Are the pipeline steps obvious from top to bottom? Are functions and names clear? |
| Reproducibility | 20% | Does it truly run unattended from a fresh session? Does every output land in a predictable location? |
| Interpretation | 15% | Does the rendered report say, in plain language, which model won and how much that is worth? |
