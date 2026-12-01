# Mini-Project 3 - Automated Pipeline (Phase 3)

## Task

Build one automated pipeline, `mini_project_phase_3.R`, that pulls or loads data, trains and evaluates a model, and renders a parameterized report, all without human intervention. The test is simple: someone else runs `Rscript mini_project_phase_3.R` in a fresh session, and everything appears where your documentation says it will.

Pipeline stages:

1. **Pull or load.** Load a course dataset (gapminder via `source(file.path("data", "gapminder", "load_data.R"))`, or the Binti survey cleaned inside a documented function), or download an openly licensed dataset if your script can do so reliably.
2. **Model.** Train and cross-validate at least one tidymodels model (two if you want a comparison), with a recipe inside a workflow, a documented `set.seed()`, and a simple baseline for context.
3. **Report.** Render a parameterized R Markdown report (at least one parameter, such as a continent or county) with `rmarkdown::render(..., params = list(...))`, saving the output under `outputs/`.
4. **Evidence.** Write metrics and any summary tables to `outputs/` as CSV.

## Requirements

- [ ] The pipeline runs unattended from a fresh session with no errors and no manual steps.
- [ ] `set.seed()` is called once, before any randomness, and documented.
- [ ] Preprocessing is leakage-free: the recipe lives inside a workflow and is prepped per resample.
- [ ] A baseline comparison is included.
- [ ] The parameterized report renders with explicit `params`, and the rendered file is saved under `outputs/`.
- [ ] All outputs land in predictable locations; all paths are relative.
- [ ] Native pipe `|>`, snake_case names, no `sapply()`.
- [ ] The script ends by printing a short summary of what it produced.

## Self-check

- Delete your `outputs/` folder and rerun: does everything regenerate?
- Hand the script to a classmate: can they run it and read the report without asking you anything?
- Would the parameterized report still render correctly if the parameter value changed?
- Does the printed summary state the headline result in one sentence?
- Could you explain, in plain language, why the model's metric is or is not better than the baseline?
