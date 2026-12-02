# Module 24 - Classification models

**Estimated time:** 3-6 hours
**Prerequisites:** Module 23 (Machine learning fundamentals with tidymodels)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Frame a binary classification problem and report the base rate before fitting any model.
2. Explain logistic regression from probability to odds to log-odds, and read its coefficients as log-odds shifts.
3. Rebuild the compact cleaning of the Binti Rising export - duplicate ids, comma-string cash amounts, the -0.0 artifact, yes/no columns - following Module 14.
4. Build a modeling frame with a two-level factor outcome, set aside incomplete rows deliberately, and report how many.
5. Fit `logistic_reg(engine = "glm")` in a workflow with `step_dummy()` and `step_zv()`, and request both class and probability predictions.
6. Read a confusion matrix and compute accuracy, sensitivity, and specificity with the correct event level, and choose a threshold deliberately.
7. Draw and read an ROC curve with AUC, compare against a decision tree, and report modest effects without accuracy or causal overreach.

## 1. Classification and the cost of being wrong

Regression predicted a number; classification predicts a category - here, whether a household reports school disruption: yes or no, TRUE or FALSE. The honest starting point is the base rate, the share of TRUE outcomes in the data. When the classes are imbalanced, accuracy alone flatters any model, so the base rate travels with every report.

```r
# mean() on a logical vector is the share of TRUE - the base rate.
mean(c(FALSE, FALSE, TRUE, FALSE))
#> [1] 0.25: one in four; a model that always says FALSE scores 0.75
```

That lazy model earns 0.75 accuracy while catching nothing. The tools in this module - sensitivity, specificity, thresholds, and the ROC curve - exist to describe a classifier without that flattery.

## 2. Logistic regression: probabilities, odds, log-odds

Logistic regression models the probability of the TRUE class, but it fits a straight line to the log-odds, not to the probability. The odds are p divided by one minus p; the log-odds are the natural log of the odds, and each coefficient is the shift in log-odds for a one-unit rise in its predictor.

```r
p <- 0.3
odds <- p / (1 - p)     # 0.3/0.7, about 0.43: three losses per two wins
log(odds)               # the log-odds, about -0.85
plogis(log(odds))       # back to a probability: 0.3
plogis(0)               # log-odds 0 is a probability of 0.5
```

The `plogis()` function - the inverse of `log()` applied to odds - maps any number back to a probability between 0 and 1, which is what makes the model well-behaved: predictions can never leave the unit interval, whatever the predictors do.

## 3. Rebuilding the modeling frame

The Binti Rising export needs the compact cleaning of Module 14 before it can be modeled: remove the duplicated submissions, parse the comma-string cash amounts, fix the -0.0 artifact, and convert the yes/no answers to logical columns.

```r
# install.packages("tidymodels")   # run once, first time only
library(tidymodels)

binti <- readr::read_csv(file.path(
  "data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"
))

# (1) Duplicates: keep the first occurrence of each submission id
#     (Module 14 found three ids appearing twice).
binti <- binti |> distinct(submission_id, .keep_all = TRUE)
sum(duplicated(binti$submission_id))
#> [1] 0

# (2) cash_amount_kes: comma strings such as "5,139" defeated the
#     numeric parser, so strip the commas and coerce.
binti <- binti |>
  mutate(cash_amount_kes = as.numeric(stringr::str_remove_all(cash_amount_kes, ",")))

# (3) The -0.0 artifact in girls_enrolled: clamp with pmax, then
#     restore genuine blanks - pmax(..., na.rm = TRUE) would
#     otherwise turn them into invented zeros (NA versus 0).
na_enrolled <- is.na(binti$girls_enrolled)
binti <- binti |>
  mutate(girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE)) |>
  mutate(girls_enrolled = replace(girls_enrolled, na_enrolled, NA_real_))

# (4) yes/no answers become logical columns.
yesno_cols <- c(
  "early_warning_received",
  "early_action_cash_received",
  "school_materials_lost",
  "school_disrupted"
)
binti <- binti |>
  mutate(across(all_of(yesno_cols), \(x) x == "yes"))
```

The modeling frame then selects the outcome and the features, drops rows where a model column is blank, and converts the outcome to a two-level factor. Dropping rows is a deliberate, reported choice - the alternative is imputation, and Module 14 argued that deserves care.

```r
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

nrow(binti) - nrow(binti_model)
#> rows set aside because a model column was blank (computed, never
#> hardcoded) - report this number alongside every result

base_rate <- mean(binti_model$school_disrupted)   # logical: share of TRUE
base_rate        # the disrupted share, the number all accuracy is
                 # judged against
1 - base_rate    # the lazy always-FALSE model's accuracy

binti_model <- binti_model |>
  mutate(school_disrupted = factor(school_disrupted, levels = c(FALSE, TRUE)))
#> FALSE is the reference level; TRUE is the event class the model
#> estimates probabilities for
```

## 4. Split, recipe, and workflow

The train/test discipline of Module 23 applies unchanged, with one addition: `strata = school_disrupted` keeps the minority class's share similar in both halves.

```r
set.seed(2026)
binti_split <- initial_split(binti_model, prop = 0.8, strata = school_disrupted)
binti_train <- training(binti_split)
binti_test  <- testing(binti_split)

binti_rec <- recipe(school_disrupted ~ ., data = binti_train) |>
  step_dummy(county, respondent_gender) |>
  step_zv(all_predictors())

logit_spec <- logistic_reg() |>
  set_engine("glm") |>
  set_mode("classification")

binti_fit <- workflow() |>
  add_recipe(binti_rec) |>
  add_model(logit_spec) |>
  fit(data = binti_train)

tidy(extract_fit_parsnip(binti_fit))
#> one row per coefficient: log-odds effects. Read the signs first -
#> which side of disruption each predictor pushes toward - then the
#> magnitudes, and keep them modest: this is a small synthetic sample
```

The recipe dummies the two categorical predictors and drops any all-zero columns; the logical yes/no columns pass through as 0/1.

## 5. Two kinds of prediction: class and probability

A classifier can report a hard label or a soft probability, and you will need both.

```r
binti_results <- augment(binti_fit, new_data = binti_test)

predict(binti_fit, new_data = binti_test, type = "class") |> head()
#> .pred_class: the hard label, TRUE above the 0.5 threshold

predict(binti_fit, new_data = binti_test, type = "prob") |> head()
#> .pred_FALSE and .pred_TRUE: the estimated probabilities

head(binti_results |> select(school_disrupted, .pred_class, .pred_TRUE))
```

The class prediction is just the probability compared against the threshold; the probability is the richer object, because it lets you choose the threshold later instead of accepting the default.

## 6. The confusion matrix and its three rates

The confusion matrix cross-tabulates truth against prediction, and three rates summarize it.

```r
conf_mat(binti_results, truth = school_disrupted,
         estimate = .pred_class, event_level = "second")
#> rows are the truth, columns the prediction; the diagonal is right,
#> the off-diagonal wrong. Expect most errors on the minority class

metrics(binti_results, truth = school_disrupted,
        estimate = .pred_class, event_level = "second")
#> accuracy and kap: the default classification metric set

sensitivity(binti_results, truth = school_disrupted,
            estimate = .pred_class, event_level = "second")
#> the share of TRUE cases the model catches; event_level = "second"
#> tells yardstick that TRUE, the second factor level, is the event

specificity(binti_results, truth = school_disrupted,
            estimate = .pred_class, event_level = "second")
#> the share of FALSE cases the model clears correctly
```

`event_level = "second"` matters: with FALSE as the first factor level, the default would silently score sensitivity against the wrong class. Sensitivity and specificity are rivals by construction - flagging more cases raises one and lowers the other - which brings us to thresholds.

## 7. Choosing a threshold

The 0.5 threshold is a default, not a law. Lowering it flags more cases as TRUE: sensitivity rises, specificity falls. Which trade-off is right depends on costs - a missed disruption versus a false alarm - not on the software's default.

```r
pred_03 <- factor(binti_results$.pred_TRUE >= 0.3, levels = c(FALSE, TRUE))

conf_mat(binti_results, truth = school_disrupted,
         estimate = pred_03, event_level = "second")

sensitivity(binti_results, truth = school_disrupted,
            estimate = pred_03, event_level = "second")
specificity(binti_results, truth = school_disrupted,
            estimate = pred_03, event_level = "second")
#> compare against the 0.5 matrix from the previous section: the
#> trade-off direction is the lesson, the exact counts are the data's
```

## 8. ROC curve and AUC

The ROC curve sweeps the threshold across its whole range and plots the resulting sensitivity against the false-positive rate (one minus specificity). The AUC condenses the curve to one number: the probability that a random TRUE case ranks above a random FALSE case.

```r
roc_auc(binti_results, truth = school_disrupted, .pred_TRUE,
        event_level = "second")
#> .estimate: 0.5 would mean coin-flip ranking; higher is better

roc_df <- roc_curve(binti_results, truth = school_disrupted, .pred_TRUE,
                    event_level = "second")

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
#> a useful curve bows above the dashed diagonal, which marks the
#> performance of random guessing
```

Because the AUC is computed across all thresholds, it summarizes ranking quality independent of any single operating point - which is why it, not raw accuracy, is the fair headline number under class imbalance.

## 9. A comparison tree and honest interpretation

The decision tree from Module 23 makes a natural challenger, sharing the same recipe for an apples-to-apples comparison.

```r
tree_spec <- decision_tree() |>
  set_engine("rpart") |>
  set_mode("classification")

tree_fit <- workflow() |>
  add_recipe(binti_rec) |>
  add_model(tree_spec) |>
  fit(data = binti_train)

tree_results <- augment(tree_fit, new_data = binti_test)

metrics(tree_results, truth = school_disrupted,
        estimate = .pred_class, event_level = "second")
sensitivity(tree_results, truth = school_disrupted,
            estimate = .pred_class, event_level = "second")
specificity(tree_results, truth = school_disrupted,
            estimate = .pred_class, event_level = "second")
#> compare the three numbers against the logistic model's: trees
#> split on single thresholds, so they usually trade one error type
#> for the other rather than winning on both
```

Three sentences of caution belong in every report of this analysis. First, the coefficients are log-odds shifts estimated in a small synthetic sample; the effect sizes are modest and the uncertainty around them is wide. Second, this is an observational survey - the model reports association, never cause. Third, a single accuracy number against an unbalanced base rate flatters the model; report the base rate, sensitivity, specificity, and the AUC together, and expect most errors to land on the minority class.

## Key Takeaways

- Classification predicts a category; under imbalance the base rate - `mean()` of the logical outcome - is the number every accuracy claim is judged against.
- Logistic regression fits a line to the log-odds; `plogis()` maps log-odds back to probabilities, and coefficients are log-odds shifts per unit of each predictor.
- The Module 14 cleaning discipline carries into modeling: distinct submission ids, comma-stripped cash amounts, the pmax fix for -0.0, yes/no columns as logicals, and an honestly reported row count after dropping blanks.
- `logistic_reg(engine = "glm")` in a workflow with `step_dummy()` and `step_zv()` gives class predictions (`type = "class"`) and probabilities (`type = "prob"`); the probability is the object thresholds act on.
- Read classifiers through the confusion matrix, sensitivity, and specificity with the correct `event_level`, and choose thresholds from costs, not defaults.
- The ROC curve sweeps every threshold and the AUC summarizes ranking quality threshold-free; under imbalance it, not accuracy, is the fair headline number.

## Checklist before Module 25

- [ ] I computed the base rate before fitting anything and can say why the always-FALSE model's accuracy is misleading.
- [ ] I can walk from probability to odds to log-odds with `plogis()` and read one coefficient as a log-odds shift.
- [ ] I rebuilt the compact cleaning from Module 14 - duplicates, commas, -0.0, yes/no logicals - and reported how many rows the modeling frame set aside.
- [ ] I fitted the logistic workflow with stratified splitting and produced both class and probability predictions.
- [ ] I read the confusion matrix with `event_level = "second"` and can state what sensitivity and specificity each measure.
- [ ] I moved the threshold, watched sensitivity and specificity trade places, and produced the ROC curve and AUC for both the logistic model and the tree.

**Next:** Module 25 - Clustering, where the response variable disappears and the task becomes finding structure among the features themselves.

## Free YouTube video and hands-on practice

Open the [free Module 24 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-24-classification-models). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
