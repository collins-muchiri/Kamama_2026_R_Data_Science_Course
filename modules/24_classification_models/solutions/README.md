# Module 24 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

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

## Exercise 1 - Base rate first

```r
base_rate          # the share of households reporting disruption
1 - base_rate      # the always-FALSE model's accuracy

nrow(binti_train)
nrow(binti_test)
nrow(binti_train) + nrow(binti_test)
#> equals nrow(binti_model): the split conserved every modeling row
```

`base_rate` is the share of TRUE outcomes in the modeling frame, so `1 - base_rate` is exactly what a lazy model scores by predicting FALSE for everyone - high accuracy, zero sensitivity. Stratified splitting keeps the TRUE share similar in both halves, so the test set grades the model on the same class balance it learned from, and the minority class appears in testing often enough to measure sensitivity at all.

## Exercise 2 - Recipe anatomy

```r
summary(binti_rec)

baked <- bake(prep(binti_rec, training = binti_train), new_data = NULL)
names(baked)
```

The dummies come from `county` and `respondent_gender` only. Five counties produce four dummy columns and two genders produce one, because each categorical keeps one level out as the reference - four plus one plus the reference columns matches the arithmetic in the comment. The baked frame shows the numeric predictors, the dummies, and the untouched logical columns; `step_zv()` watches for any predictor with zero variance across the training rows, which would carry no signal and would also break the model matrix.

## Exercise 3 - Threshold sweep

```r
thresholds <- c(0.3, 0.5, 0.7)

threshold_compare <- tibble(threshold = thresholds) |>
  mutate(
    pred = map(threshold, \(t) factor(binti_results$.pred_TRUE >= t,
                                      levels = c(FALSE, TRUE))),
    sensitivity = map_dbl(pred, \(p) sensitivity(
      binti_results, truth = school_disrupted, estimate = p,
      event_level = "second")$.estimate),
    specificity = map_dbl(pred, \(p) specificity(
      binti_results, truth = school_disrupted, estimate = p,
      event_level = "second")$.estimate)
  )

threshold_compare
```

Reading the three rows: as the threshold rises from 0.3 to 0.7, sensitivity falls and specificity rises - the same trade-off the lesson showed with a single threshold, now seen across the range. If a missed disruption cost far more than a false alarm, the 0.3 operating point is the right choice, because it catches the most TRUE cases at the price of extra false alarms.

## Exercise 4 - Specificity first

```r
pred_08 <- factor(binti_results$.pred_TRUE >= 0.8, levels = c(FALSE, TRUE))

conf_mat(binti_results, truth = school_disrupted,
         estimate = pred_08, event_level = "second")

sensitivity(binti_results, truth = school_disrupted,
            estimate = pred_08, event_level = "second")
specificity(binti_results, truth = school_disrupted,
            estimate = pred_08, event_level = "second")
```

Against the 0.5 versions, the 0.8 threshold lowers sensitivity and raises specificity: the model now flags a case only when it is quite confident, so it clears most FALSE households correctly and misses more of the TRUE ones. That operating point suits a setting where false alarms are expensive - dispatching cash transfers or inspections to households that need nothing - and mis suits a setting where a missed case is the costly error, such as rapid response to a reported disruption.

## Exercise 5 - Tree versus logistic

```r
tree_spec <- decision_tree() |>
  set_engine("rpart") |>
  set_mode("classification")

tree_fit <- workflow() |>
  add_recipe(binti_rec) |>
  add_model(tree_spec) |>
  fit(data = binti_train)
tree_results <- augment(tree_fit, new_data = binti_test)

metrics(binti_results, truth = school_disrupted, estimate = .pred_class,
        event_level = "second")
metrics(tree_results, truth = school_disrupted, estimate = .pred_class,
        event_level = "second")

sensitivity(binti_results, truth = school_disrupted, estimate = .pred_class,
            event_level = "second")
sensitivity(tree_results, truth = school_disrupted, estimate = .pred_class,
            event_level = "second")
specificity(binti_results, truth = school_disrupted, estimate = .pred_class,
            event_level = "second")
specificity(tree_results, truth = school_disrupted, estimate = .pred_class,
            event_level = "second")
```

The two models split their errors differently: the tree's hard threshold splits tend to push it toward one error type - typically fewer false alarms and more missed TRUE cases, or the reverse depending on the sample - while the logistic model's probability ranking spreads errors more evenly. On a small sample neither model should dominate on both sensitivity and specificity; if your printout shows one winning on both, check that both used the same `event_level` before believing it.

## Exercise 6 - AUC and honest reporting

```r
roc_auc(binti_results, truth = school_disrupted, .pred_TRUE,
        event_level = "second")
roc_auc(tree_results, truth = school_disrupted, tree_results$.pred_TRUE,
        event_level = "second")
```

The AUC is threshold-free because it scores the ranking of probabilities across every possible threshold at once - the probability that a random TRUE case ranks above a random FALSE case - whereas accuracy is scored at one operating point. Under imbalance, accuracy can look strong while the ranking is barely better than chance: a model biased toward the majority class earns the base rate's accuracy without ordering the cases usefully, which a weak AUC exposes. The honest report carries four numbers together - the base rate, sensitivity, specificity, and the AUC - and avoids two overreaches: it does not lead with accuracy against an unbalanced base rate, and it describes log-odds associations from a small synthetic observational sample rather than claiming causes.

## Where to go next

Tick Module 24 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 25.
