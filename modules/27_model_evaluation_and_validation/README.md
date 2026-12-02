# Module 27 - Model evaluation and validation

**Estimated time:** 3-6 hours
**Prerequisites:** Module 26 (Prediction and time series basics)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain why a single train/test split gives a noisy estimate of model skill.
2. Keep the training, validation, and test roles separate, holding out a test set with `rsample::initial_split()` and touching it once.
3. Compute the two baselines every model must beat: the mean predictor for regression and the majority class for classification.
4. Run k-fold cross-validation with `vfold_cv()` and `fit_resamples()` and collect per-fold estimates.
5. Build regression and classification metric sets with `yardstick::metric_set()` (`rmse`, `mae`, `rsq`; `accuracy`, `sensitivity`, `specificity`, `roc_auc`).
6. Compare two models honestly on the same folds using means and standard errors, then confirm the winner with `last_fit()`.
7. Diagnose overfitting and underfitting and explain how recipes and workflows prevent data leakage.

## 1. Why one split is not enough

Module 26 scored forecasts on one held-out window. That is the right instinct, but one window is one random draw: re-cut the same data and the score moves. With 142 countries, a fifth of the data is under 30 rows, and a single unlucky draw can hide a good model or flatter a bad one. Resampling fixes this by repeating the train/test experiment several times on different cuts of the same data: the mean score is steadier, and the spread tells you whether a difference between models is signal or noise.

## 2. The vocabulary: train, validation, and test

Three roles, three jobs. The training set fits the coefficients. The validation set compares models and tunes choices; cross-validation plays this role by reusing the training data many times. The test set is touched exactly once, at the end, for the honest final number. Hold the test set out first, then cross-validate on the rest.

```r
# install.packages("tidymodels")  # run once, first time only
library(tidymodels)   # rsample, parsnip, recipes, workflows,
                      # yardstick, tune, broom, dplyr, ggplot2

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |>
  filter(year == 2007) |>
  mutate(log_gdp = log10(gdpPercap))
nrow(gap_2007)    # 142 rows: one per country

set.seed(2026)    # always seed before any random split
gap_split <- initial_split(gap_2007, prop = 0.8)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)
nrow(gap_train)   # about 80 percent of 142: see the printed value
nrow(gap_test)    # the remainder, untouched until section 6
```

## 3. Baseline models: the bar to beat

Before any model, build the cheapest rivals. For regression, predict the training mean for every observation. For classification, predict the more common class for everyone. A model that cannot beat its baseline is not worth interpreting, no matter how impressive its output looks.

```r
mean_rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

baseline_rmse <- mean_rmse(gap_test$lifeExp, mean(gap_train$lifeExp))
baseline_rmse
#> the error of a model that ignores every predictor (computed)
```

Note the discipline: the baseline's mean comes from training data only, and it is scored on held-out rows. The majority-class baseline appears with the survey data in section 7.

## 4. k-fold cross-validation: the regression task

Split the training data into v folds. Each fold takes one turn as a mini test set while the other four train the model. Five folds means five fitted models and five scores, and `fit_resamples()` runs the whole loop for you.

```r
set.seed(2026)
gap_folds <- vfold_cv(gap_train, v = 5)
gap_folds
#> a 5-row tibble; the splits column holds each fold's training
#> and assessment sets

gap_lm <- linear_reg() |> set_engine("lm")

gap_wflow <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp + continent, data = gap_train)) |>
  add_model(gap_lm)

set.seed(2026)    # harmless here, but a firm habit
gap_res <- fit_resamples(gap_wflow, resamples = gap_folds)
collect_metrics(gap_res)
#> one row per default metric (rmse and rsq for regression),
#> with mean, n and std_err columns (computed)
```

The recipe holds the preprocessing and the model spec holds the engine; the workflow binds them so that every fold is fitted identically.

## 5. Metric sets with yardstick

Default metrics are a start, but a `metric_set()` makes your choice explicit and portable between models.

```r
reg_metrics <- metric_set(rmse, mae, rsq)

set.seed(2026)
gap_res3 <- fit_resamples(gap_wflow, resamples = gap_folds,
                          metrics = reg_metrics)
collect_metrics(gap_res3)
#> three rows now: rmse, mae and rsq (computed)
```

Know what each metric rewards. RMSE, the root mean squared error, is in years of life here and punishes large misses because errors are squared. MAE, the mean absolute error, is also in years and is steadier under outliers. R-squared is the share of variance explained; higher is better, while RMSE and MAE are lower-is-better.

## 6. Comparing two models honestly

The honest comparison uses the same folds, the same metrics, and a difference that respects the noise: mean plus standard error across folds.

```r
wflow_income <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp, data = gap_train)) |>
  add_model(gap_lm)

set.seed(2026)
res_income <- fit_resamples(wflow_income, resamples = gap_folds,
                            metrics = reg_metrics)

per_fold_income <- collect_metrics(res_income, summarize = FALSE) |>
  filter(.metric == "rmse")
per_fold_income
#> 5 rows: one rmse per fold (computed)

summarise_cv <- function(per_fold) {
  tibble(
    mean_rmse = mean(per_fold$.estimate),
    se_rmse   = sd(per_fold$.estimate) / sqrt(nrow(per_fold))
  )
}

summarise_cv(per_fold_income)                # income only
summarise_cv(collect_metrics(gap_res3, summarize = FALSE) |>
               filter(.metric == "rmse"))    # income + continent
#> two one-row tables (computed); a gap larger than a couple of
#> standard errors is a gap you can believe in
```

Then close the loop: cross-validation chooses, the test set judges once.

```r
wflow_full <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp + continent, data = gap_train)) |>
  add_model(gap_lm)

set.seed(2026)
final_fit <- last_fit(wflow_full, split = gap_split)
collect_metrics(final_fit)
#> rmse and rsq on the held-out test rows only: one honest
#> number, computed once
```

## 7. Classification task: the binti survey

The compact cleaning below reconstructs Module 14's final cleaned table; Module 14 walks through every step in full. We remove the three re-uploaded submission ids, strip the commas that broke `cash_amount_kes`, clamp the `-0.0` artifact in `girls_enrolled`, and convert the yes/no columns to logical.

```r
# install.packages("readr")     # installed with tidyverse in Module 12
library(readr)
# install.packages("stringr")   # installed with tidyverse in Module 12
library(stringr)

survey_raw <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

sum(duplicated(survey_raw$submission_id))
#> 3: the re-uploaded ids BR-0100, BR-0125 and BR-0251

survey <- survey_raw |>
  filter(!duplicated(submission_id)) |>          # keep the first upload
  mutate(
    cash_amount_kes = as.numeric(str_remove_all(cash_amount_kes, ",")),
    girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE),
    across(c(early_warning_received, early_action_cash_received,
             school_materials_lost, school_disrupted),
           ~ .x == "yes")
  )
```

For modeling, keep rows with a known outcome and known predictors, and put the event level first so that sensitivity measures the class we care about: households reporting school disruption.

```r
model_survey <- survey |>
  filter(!is.na(school_disrupted),
         !is.na(early_warning_received),
         !is.na(early_action_cash_received)) |>
  mutate(school_disrupted = factor(school_disrupted,
                                   levels = c(TRUE, FALSE)))

mean(model_survey$school_disrupted == "FALSE")
#> the majority-class accuracy: the classification baseline

cls_metrics <- metric_set(accuracy, sensitivity, specificity, roc_auc)

binti_wflow <- workflow() |>
  add_recipe(recipe(school_disrupted ~ early_warning_received +
                      early_action_cash_received,
                    data = model_survey)) |>
  add_model(logistic_reg() |> set_engine("glm"))

set.seed(2026)
binti_folds <- vfold_cv(model_survey, v = 5, strata = school_disrupted)
#> strata keeps the rarer class represented in every fold

set.seed(2026)
binti_res <- fit_resamples(binti_wflow, resamples = binti_folds,
                           metrics = cls_metrics,
                           control = control_resamples(save_pred = TRUE))
collect_metrics(binti_res)
#> four rows: accuracy, sensitivity, specificity and roc_auc
#> (computed)
```

Read the metrics together. Accuracy alone flatters a model on an imbalanced outcome: a majority-class classifier scores well while missing every event. Sensitivity asks how many true events the model flags; specificity asks how many non-events it correctly leaves alone; `roc_auc` summarizes the trade-off across every decision threshold.

## 8. Overfitting, underfitting, and data leakage

Overfitting means the model memorized noise: excellent training performance, clearly worse held-out performance. Underfitting means the model is too simple to capture the signal: poor scores everywhere. The baseline from section 3 is the anchor; a complex model that cannot beat the mean predictor is overfitting for nothing.

Data leakage is any information from validation or test data that sneaks into fitting. The classic version is computing preprocessing statistics, means, standard deviations, factor levels, on all the data before resampling, so every fold has peeked at the others. A recipe computes its statistics inside each fold's training portion only, and a workflow enforces that discipline automatically; fitting `step_normalize()` inside the recipe is safe, scaling by hand on the full data frame beforehand is not.

## 9. One more resampler: the bootstrap

`bootstraps()` resamples rows with replacement, and the rows left out form each resample's assessment set. Bootstraps shine for uncertainty, asking how much a quantity would move across repeated samples, more than for model selection, but they slot into the same `fit_resamples()` machinery.

```r
set.seed(2026)
gap_boot <- bootstraps(gap_train, times = 5)
gap_boot
#> 5 rows: each split samples the training rows with replacement

fit_resamples(wflow_full, resamples = gap_boot) |>
  collect_metrics()
#> metrics averaged over 5 bootstrap resamples (computed)
```

## Key Takeaways

- A single test set is one noisy draw; k-fold cross-validation repeats the experiment and reports a mean with a standard error.
- Keep the roles separate: training data fits, cross-validation chooses, and the test set is touched exactly once at the end.
- Baselines first: the mean predictor for regression and the majority class for classification define the bar every model must clear.
- `yardstick::metric_set()` makes metrics explicit; know what each one rewards before you quote it.
- Compare models on the same folds with means and standard errors, and trust only gaps larger than a couple of standard errors.
- Recipes and workflows compute preprocessing inside each training fold, which is your main defense against data leakage.

## Checklist before Module 28

- [ ] I can explain the difference between the training, validation, and test roles.
- [ ] I built metric sets for regression and classification and can say what each metric rewards.
- [ ] I ran `vfold_cv()` plus `fit_resamples()` on both the gapminder and binti tasks and collected per-fold estimates.
- [ ] I compared two models with mean RMSE and standard errors, then confirmed the winner with `last_fit()` on the untouched test set.
- [ ] I computed both baselines before judging any model.
- [ ] I can explain in two sentences how workflows prevent data leakage.

**Next:** Module 28 - Model interpretability, where you open the models you have been scoring and learn to explain what they rely on.

## Free YouTube video and hands-on practice

Open the [free Module 27 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-27-model-evaluation-and-validation). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
