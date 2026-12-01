# Module 27 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(tidymodels)   # rsample, parsnip, recipes, workflows, yardstick,
                      # tune, broom, dplyr, ggplot2
library(readr)
library(stringr)

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |>
  filter(year == 2007) |>
  mutate(log_gdp = log10(gdpPercap))

set.seed(2026)
gap_split <- initial_split(gap_2007, prop = 0.8)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)

mean_rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

survey_raw <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

survey <- survey_raw |>
  filter(!duplicated(submission_id)) |>
  mutate(
    cash_amount_kes = as.numeric(str_remove_all(cash_amount_kes, ",")),
    girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE),
    across(c(early_warning_received, early_action_cash_received,
             school_materials_lost, school_disrupted),
           ~ .x == "yes")
  )

model_survey <- survey |>
  filter(!is.na(school_disrupted),
         !is.na(early_warning_received),
         !is.na(early_action_cash_received)) |>
  mutate(school_disrupted = factor(school_disrupted,
                                   levels = c(TRUE, FALSE)))
```

## Exercise 1 - Two baselines before anything else (Easy)

1. Compute `baseline_rmse` for the regression task: score the training mean against the test rows with `mean_rmse(gap_test$lifeExp, mean(gap_train$lifeExp))`, and add a comment stating which rows the mean came from and which rows it is scored on.
2. Compute the majority-class baseline for the classification task: `mean(model_survey$school_disrupted == "FALSE")`.
3. Add a comment: what strategy does that number correspond to, and what would it mean if a fancy classifier scored below it?

## Exercise 2 - Five-fold cross-validation on the regression (Easy)

1. Build `reg_metrics <- metric_set(rmse, mae, rsq)`.
2. With `set.seed(2026)`, create `gap_folds <- vfold_cv(gap_train, v = 5)` and print it.
3. Build the workflow from the lesson (recipe `lifeExp ~ log_gdp + continent`, model `linear_reg()` with the `"lm"` engine) and run `fit_resamples()` with `metrics = reg_metrics`.
4. Print `collect_metrics(gap_res)` and then `collect_metrics(gap_res, summarize = FALSE)`; in a comment, explain the exact number of rows each returns and why.

## Exercise 3 - Compare two models honestly (Medium)

1. Fit the income-only workflow (`lifeExp ~ log_gdp`) on the same `gap_folds` with the same `reg_metrics`, using `set.seed(2026)`.
2. Extract the per-fold RMSE values for both models with `collect_metrics(..., summarize = FALSE)` filtered to `.metric == "rmse"`.
3. Use the lesson's `summarise_cv()` helper on both per-fold tables and print the two one-row results.
4. Compute the RMSE gap between the models and divide it by the standard error of the difference you see in the printouts; in a comment, state whether the richer model wins by more than a couple of standard errors.
5. Confirm the winner with `last_fit(wflow_full, split = gap_split)` on the untouched test set and print `collect_metrics()`.

## Exercise 4 - Evaluate the classifier with a metric set (Medium)

1. Build the binti workflow exactly as in section 7 of the lesson: recipe `school_disrupted ~ early_warning_received + early_action_cash_received`, model `logistic_reg()` with the `"glm"` engine.
2. With `set.seed(2026)`, create `binti_folds <- vfold_cv(model_survey, v = 5, strata = school_disrupted)` and add a comment explaining what `strata` protects.
3. Build `cls_metrics <- metric_set(accuracy, sensitivity, specificity, roc_auc)` and run `fit_resamples()` with `control = control_resamples(save_pred = TRUE)`.
4. Print `collect_metrics(binti_res)` and compare the accuracy column against the majority-class baseline from Exercise 1; in a comment, say whether the model earns its keep on accuracy alone, and which of the four metrics you would lead with and why.

## Exercise 5 - Draw the ROC curve (Medium)

1. Pull the held-out predictions with `collect_predictions(binti_res)` and print the first few rows with `head()`.
2. Compute `roc_auc(preds, truth = school_disrupted, .pred_TRUE)`; add a comment explaining why no `event_level` argument is needed here, unlike in Module 24.
3. Build `roc_df <- roc_curve(preds, truth = school_disrupted, .pred_TRUE)` and plot it with `ggplot(roc_df, aes(x = 1 - specificity, y = sensitivity))`, `geom_path(linewidth = 1)`, and a dashed `geom_abline(slope = 1, intercept = 0)` diagonal.
4. In a comment, describe what the dashed diagonal represents and what a curve hugging it would say about the model.

## Exercise 6 - Leakage, on purpose (Hard)

1. Build the leaky pipeline: compute `leaky_mean <- mean(gap_2007$log_gdp)` and `leaky_sd <- sd(gap_2007$log_gdp)` from ALL 142 rows, then standardize `gap_train` with those statistics into `gap_train_leaky`, and cross-validate a plain `lifeExp ~ log_gdp + continent` linear model on `vfold_cv(gap_train_leaky, v = 5)` (seed 2026, `reg_metrics`).
2. Build the safe pipeline: on the raw `gap_train`, use a recipe that contains `step_normalize(log_gdp)` so each fold standardizes with its own statistics, and cross-validate it with the same folds structure, seed, and metrics.
3. Collect the mean RMSE of both and print them side by side in a two-row tibble with columns `pipeline` and `mean_rmse`.
4. In a comment, explain why the gap between the two is small for a simple linear model, then name one preprocessing decision that would make this leak catastrophic rather than invisible.
5. Close with the bootstrap: with `set.seed(2026)`, run `bootstraps(gap_train, times = 5)` through `fit_resamples()` for the safe recipe workflow, collect the mean RMSE, and add a sentence on how the bootstrap's estimate differs in character from the vfold estimate (what each resample is doing to the rows).
