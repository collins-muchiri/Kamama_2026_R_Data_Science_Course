# Module 27 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1

```r
baseline_rmse <- mean_rmse(gap_test$lifeExp, mean(gap_train$lifeExp))
baseline_rmse
#> the error of a model that ignores every predictor (computed)

majority_accuracy <- mean(model_survey$school_disrupted == "FALSE")
majority_accuracy
#> the share of households a "predict FALSE for everyone" rule
#> would classify correctly (computed)
```

The regression baseline estimates its mean from training rows only and is scored on held-out test rows, which keeps the comparison honest. The classification baseline is the accuracy of a classifier that never predicts the event; any real model must clear this bar before its extra complexity is worth discussing.

## Exercise 2

```r
reg_metrics <- metric_set(rmse, mae, rsq)

set.seed(2026)
gap_folds <- vfold_cv(gap_train, v = 5)
gap_folds
#> a 5-row tibble; one row per fold

gap_lm <- linear_reg() |> set_engine("lm")

gap_wflow <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp + continent, data = gap_train)) |>
  add_model(gap_lm)

set.seed(2026)
gap_res <- fit_resamples(gap_wflow, resamples = gap_folds,
                         metrics = reg_metrics)

collect_metrics(gap_res)
#> 3 rows: rmse, mae and rsq, each with its mean, n and std_err

collect_metrics(gap_res, summarize = FALSE)
#> 15 rows: 5 folds x 3 metrics, one raw estimate per fold
```

The summarized version collapses the resamples to one row per metric with a mean and standard error; the unsummarized version keeps the raw estimate of every fold, which is what you need for honest model-to-model comparisons.

## Exercise 3

```r
wflow_income <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp, data = gap_train)) |>
  add_model(gap_lm)

set.seed(2026)
res_income <- fit_resamples(wflow_income, resamples = gap_folds,
                            metrics = reg_metrics)

summarise_cv <- function(per_fold) {
  tibble(
    mean_rmse = mean(per_fold$.estimate),
    se_rmse   = sd(per_fold$.estimate) / sqrt(nrow(per_fold))
  )
}

rmse_income <- collect_metrics(res_income, summarize = FALSE) |>
  filter(.metric == "rmse")
rmse_full <- collect_metrics(gap_res, summarize = FALSE) |>
  filter(.metric == "rmse")

summarise_cv(rmse_income)    # income only (computed)
summarise_cv(rmse_full)      # income + continent (computed)

se_diff <- sd(rmse_full$.estimate - rmse_income$.estimate) /
  sqrt(length(rmse_income$.estimate))
mean(rmse_income$.estimate) - mean(rmse_full$.estimate)   # the gap (computed)
(mean(rmse_income$.estimate) - mean(rmse_full$.estimate)) / se_diff
#> the gap measured in standard errors of the paired difference (computed)
```

Because both models were scored on the same folds, the per-fold errors are paired, so the standard error of their difference is the honest yardstick for the gap. If the richer model wins by more than a couple of standard errors, that is a difference worth believing; then `last_fit()` gives the winner its single, final test-set number.

```r
wflow_full <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp + continent, data = gap_train)) |>
  add_model(gap_lm)

set.seed(2026)
final_fit <- last_fit(wflow_full, split = gap_split)
collect_metrics(final_fit)
#> rmse and rsq on the held-out test rows only (computed)
```

## Exercise 4

```r
binti_rec <- recipe(
  school_disrupted ~ early_warning_received + early_action_cash_received,
  data = model_survey
)
binti_lr <- logistic_reg() |> set_engine("glm")
binti_wflow <- workflow() |>
  add_recipe(binti_rec) |>
  add_model(binti_lr)

set.seed(2026)
binti_folds <- vfold_cv(model_survey, v = 5, strata = school_disrupted)
#> strata = school_disrupted keeps the rarer class represented
#> in every fold, instead of letting a fold miss it by chance

cls_metrics <- metric_set(accuracy, sensitivity, specificity, roc_auc)

set.seed(2026)
binti_res <- fit_resamples(binti_wflow, resamples = binti_folds,
                           metrics = cls_metrics,
                           control = control_resamples(save_pred = TRUE))
collect_metrics(binti_res)
#> 4 rows: accuracy, sensitivity, specificity and roc_auc (computed)
```

Compare the accuracy row with the majority-class baseline from Exercise 1: if the model's cross-validated accuracy barely clears that baseline, it earns its keep only through sensitivity, specificity, or `roc_auc`. Under class imbalance, `roc_auc` is the fair headline metric because it scores the ranking across every threshold rather than flattering whichever class is more common.

## Exercise 5

```r
preds <- collect_predictions(binti_res)
head(preds)
#> one row per held-out household, with .pred_class and .pred_TRUE
#> among the columns

roc_auc(preds, truth = school_disrupted, .pred_TRUE)
#> (computed); the event level is the FIRST factor level here

roc_df <- roc_curve(preds, truth = school_disrupted, .pred_TRUE)

p_roc <- ggplot(roc_df, aes(x = 1 - specificity, y = sensitivity)) +
  geom_path(linewidth = 1) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  labs(
    title = "ROC curve: school disruption model",
    x = "1 - Specificity (false-positive rate)",
    y = "Sensitivity (true-positive rate)"
  ) +
  theme_bw()

p_roc
```

In this module `school_disrupted` was re-factored with `TRUE` first, so yardstick's default `event_level = "first"` already scores sensitivity for the event, and no extra argument is needed (Module 24 ordered the levels the other way and had to pass `event_level = "second"`). The dashed diagonal is what random guessing achieves at every threshold; a curve that hugs it means the model's probabilities carry almost no information about which households were disrupted.

## Exercise 6

```r
# 1. The leaky pipeline: statistics from ALL 142 rows, held-out
#    rows included.
leaky_mean <- mean(gap_2007$log_gdp)
leaky_sd   <- sd(gap_2007$log_gdp)

gap_train_leaky <- gap_train |>
  mutate(log_gdp = (log_gdp - leaky_mean) / leaky_sd)

set.seed(2026)
leaky_folds <- vfold_cv(gap_train_leaky, v = 5)

leaky_wflow <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp + continent,
                    data = gap_train_leaky)) |>
  add_model(gap_lm)

set.seed(2026)
leaky_res <- fit_resamples(leaky_wflow, resamples = leaky_folds,
                           metrics = reg_metrics)

# 2. The safe pipeline: the recipe standardizes inside each fold.
set.seed(2026)
safe_folds <- vfold_cv(gap_train, v = 5)

safe_wflow <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp + continent, data = gap_train) |>
               step_normalize(log_gdp)) |>
  add_model(gap_lm)

set.seed(2026)
safe_res <- fit_resamples(safe_wflow, resamples = safe_folds,
                          metrics = reg_metrics)

# 3. Side by side.
leaky_rmse <- collect_metrics(leaky_res) |> filter(.metric == "rmse")
safe_rmse  <- collect_metrics(safe_res)  |> filter(.metric == "rmse")

tibble(
  pipeline  = c("leaky (all-data statistics)", "safe (per-fold recipe)"),
  mean_rmse = c(leaky_rmse$mean, safe_rmse$mean)
)
#> two rows; both means computed
```

For a plain linear model, standardizing is a linear reparameterization, and the intercept absorbs it, so the two pipelines make nearly identical predictions and the leak stays invisible; that is precisely why leakage is dangerous, because it does not announce itself in the score. The same shortcut becomes a real error with scale-sensitive engines (regularized regression, nearest neighbors) or with preprocessing that touches the outcome, such as encoding a category by its average outcome computed across all rows: there, statistics borrowed from held-out rows genuinely move the predictions.

```r
# 5. The bootstrap, for contrast.
set.seed(2026)
gap_boot <- bootstraps(gap_train, times = 5)

boot_res <- fit_resamples(safe_wflow, resamples = gap_boot,
                          metrics = reg_metrics)
collect_metrics(boot_res)
#> mean rmse over 5 bootstrap resamples (computed)
```

Cross-validation trains each fold's model on a disjoint share of the rows and scores it on the rows left out, while the bootstrap samples rows with replacement and scores the rows that happened to be left out; each bootstrap training set overlaps the others and contains duplicated rows, so its mean behaves differently and is better suited to uncertainty statements than to picking a winner.

## Where to go next

Tick Module 27 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 28.
