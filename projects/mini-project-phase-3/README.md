# Mini-Project 3 - Automated Predictive Pipeline (Phase 3)

## Task

Build an automated R pipeline, `mini_project_phase_3.R`, that loads a public dataset, audits it, trains and evaluates a model, and renders a parameterized report. A new user should be able to run `Rscript mini_project_phase_3.R` from a fresh environment and regenerate the documented outputs.

## Recommended real dataset: UCI Bike Sharing

Use the UCI [Bike Sharing Dataset](https://archive.ics.uci.edu/dataset/275/bike-sharing-dataset), citing Fanaee-T, H. (2013), DOI [10.24432/C5W894](https://doi.org/10.24432/C5W894). It contains 17,389 hourly observations from the Capital Bikeshare system in Washington, D.C. (2011–2012), with weather, calendar and rental-count fields. The dataset is CC BY 4.0; attribute the source in every report and repository.

Download the UCI archive, extract `hour.csv` to `data/raw/`, and document the download date and archive version. Do not commit the downloaded file unless its current source terms and the repository size policy allow it.

**Prediction question:** can hour, calendar and weather features estimate hourly rental demand for operational capacity planning?

**Target leakage controls:**

- Predict `cnt` (total rentals).
- Exclude `casual` and `registered` from predictors because they are components of `cnt`.
- Exclude `instant` (row identifier) from predictors.
- Use `dteday` to order the data and create time features, not as an arbitrary numeric predictor.
- If the task is a true ahead-of-time forecast, do not use realised weather values that would not be known at prediction time; use forecast-available weather or state that the model is a same-hour estimate.

**Validation:** sort by date and use chronological training, validation and test windows (for example, first 70%, next 15%, final 15%). Do not randomly shuffle time-dependent observations. Compare with a simple seasonal/hour-of-week baseline before evaluating more complex models.

**Scope limitation:** the dataset describes a Washington, D.C. bike-share system in 2011–2012. It is useful for method training, not direct evidence about present-day Nairobi transport demand.

## Alternative datasets

- World Bank Kenya indicator series, retrieved with `data/fetch_scripts/fetch_worldbank_kenya.R`. Treat this as a small panel/time-series modelling exercise and use chronological validation.
- Binti Rising synthetic survey: suitable for pipeline practice, but every conclusion must be labelled synthetic and cannot be presented as real programme evidence.

## Pipeline stages

1. **Ingest and audit:** check schema, target range, duplicate timestamps, gaps and missing values.
2. **Split:** order chronologically before feature engineering that could leak future information.
3. **Baseline:** construct a transparent benchmark using historical hour/weekday averages or a suitable training-period summary.
4. **Model:** fit at least two candidate tidymodels models with preprocessing inside a recipe/workflow.
5. **Evaluate:** compare MAE and RMSE; explain what each metric means for operational planning. Inspect residuals and errors by hour, season and demand level.
6. **Report:** render a parameterized R Markdown report and export metrics/tables to `outputs/`.
7. **Reproduce:** document package versions, seed, source details and a clean run command.

## Requirements

- [ ] Runs unattended from a fresh session.
- [ ] Source, licence, retrieval date and exact target definition are recorded.
- [ ] One chronological split or rolling-origin resampling scheme is used.
- [ ] Direct target leakage is prevented and documented.
- [ ] Preprocessing is inside the workflow and trained only on analysis folds.
- [ ] Baseline and at least two candidate models are compared.
- [ ] Metrics and residual diagnostics are interpreted in domain terms.
- [ ] Parameterized report renders to `outputs/`; all paths are relative.
- [ ] Data limitations and intended deployment boundaries are stated.

## Self-check

Delete `outputs/` and rerun. Does the pipeline recreate everything? Does the final test window remain untouched during tuning? Could the model be used with information actually available at the stated prediction time?
