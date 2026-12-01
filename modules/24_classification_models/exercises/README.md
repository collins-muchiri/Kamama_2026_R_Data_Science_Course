# Module 24 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run - it rebuilds the lesson's modeling objects:

```r
library(tidymodels)

binti <- readr::read_csv(file.path(
  "data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"
))
binti <- binti |> distinct(submission_id, .keep_all = TRUE)
binti <- binti |>
  mutate(cash_amount_kes = as.numeric(stringr::str_remove_all(cash_amount_kes, ",")))
na_enrolled <- is.na(binti$girls_enrolled)
binti <- binti |>
  mutate(girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE)) |>
  mutate(girls_enrolled = replace(girls_enrolled, na_enrolled, NA_real_))
binti <- binti |>
  mutate(across(all_of(c(
    "early_warning_received", "early_action_cash_received",
    "school_materials_lost", "school_disrupted"
  )), \(x) x == "yes"))

binti_model <- binti |>
  mutate(
    county            = factor(county),
    respondent_gender = factor(respondent_gender)
  ) |>
  select(
    school_disrupted, county, respondent_gender, respondent_age,
    household_size, girls_enrolled, early_warning_received,
    lead_time_hours, early_action_cash_received, cash_amount_kes
  ) |>
  tidyr::drop_na()
base_rate <- mean(binti_model$school_disrupted)
binti_model <- binti_model |>
  mutate(school_disrupted = factor(school_disrupted, levels = c(FALSE, TRUE)))

set.seed(2026)
binti_split <- initial_split(binti_model, prop = 0.8, strata = school_disrupted)
binti_train <- training(binti_split)
binti_test  <- testing(binti_split)

binti_rec <- recipe(school_disrupted ~ ., data = binti_train) |>
  step_dummy(county, respondent_gender) |>
  step_zv(all_predictors())

logit_spec <- logistic_reg() |> set_engine("glm") |> set_mode("classification")
binti_fit <- workflow() |>
  add_recipe(binti_rec) |>
  add_model(logit_spec) |>
  fit(data = binti_train)
binti_results <- augment(binti_fit, new_data = binti_test)
```

## Exercise 1 - Base rate first (Easy)

1. Print `base_rate` and `1 - base_rate`, and add a comment saying what each number means for a model that always predicts FALSE.
2. Print `nrow(binti_train)` and `nrow(binti_test)` and confirm in a comment that the split conserved every modeling row.
3. Add a comment: what does `strata = school_disrupted` protect when the TRUE class is the minority?

## Exercise 2 - Recipe anatomy (Easy)

1. Run `summary(binti_rec)` and list which columns entered as dummies.
2. Count the dummy columns that `county` produced and the one that `respondent_gender` produced, and confirm the arithmetic in a comment (five counties, two genders, one reference level each).
3. Bake the prepped recipe and print its column names; add a comment saying what `step_zv()` is watching for.

## Exercise 3 - Threshold sweep (Medium)

1. Build a comparison over `thresholds <- c(0.3, 0.5, 0.7)`: for each threshold, turn `binti_results$.pred_TRUE >= t` into a factor with levels `c(FALSE, TRUE)` and record sensitivity and specificity.
2. Assemble the three rows into one tibble with columns `threshold`, `sensitivity`, and `specificity`, and print it.
3. Add a comment describing the direction of the trade-off across the three thresholds, and which threshold you would choose if a missed disruption cost far more than a false alarm.

## Exercise 4 - Specificity first (Medium)

1. Recompute the confusion matrix, sensitivity, and specificity for a high threshold: `pred_08 <- factor(binti_results$.pred_TRUE >= 0.8, levels = c(FALSE, TRUE))`.
2. Compare all three numbers against the 0.5 versions in comments.
3. Add a comment: describe one realistic situation where this high-threshold operating point is the right choice, and one where it is the wrong one.

## Exercise 5 - Tree versus logistic (Medium)

1. Fit the comparison tree exactly as in the lesson (`decision_tree()`, engine `"rpart"`, mode `"classification"`, same recipe) and `augment()` it over `binti_test`.
2. Compute accuracy, sensitivity, and specificity for both models with `event_level = "second"`, and print the two sets side by side.
3. Add a comment: which error type did each model favor, and did either dominate on both sensitivity and specificity?

## Exercise 6 - AUC and honest reporting (Hard)

1. Compute `roc_auc()` for both the logistic model and the tree using `.pred_TRUE` and `event_level = "second"`.
2. Write a 3-4 sentence comment: why the AUC is threshold-free while accuracy is not, and why a model can score high accuracy under imbalance yet a weak AUC.
3. Close the comment with the honest-reporting sentence for this analysis: what four numbers travel together in any report, and what two overreaches (accuracy and causal) must be avoided given a small synthetic observational sample.
