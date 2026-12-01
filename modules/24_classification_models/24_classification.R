# ============================================================
# Module 24 - Classification models
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidymodels")  # run once, first time only
library(tidymodels)

# ---- 1. Setup: read the raw export ---------------------------

binti <- readr::read_csv(file.path(
  "data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"
))
names(binti)
#> submission_id, submission_date, county, respondent_age, respondent_gender,
#> household_size, girls_enrolled, early_warning_received, lead_time_hours,
#> early_action_cash_received, cash_amount_kes, displacement_days,
#> asset_loss_kes, school_materials_lost, school_disrupted

# ---- 2. Compact cleaning, reconstructed from Module 14 -------

# (1) Duplicates: three submission ids appear twice (BR-0100,
#     BR-0125, BR-0251); keep the first occurrence of each.
binti <- binti |> distinct(submission_id, .keep_all = TRUE)
sum(duplicated(binti$submission_id))
#> [1] 0

# (2) cash_amount_kes arrives as character because comma strings
#     such as "5,139" defeat the numeric parser; strip the commas
#     and coerce. Blanks become NA - no invented zeros.
binti <- binti |>
  mutate(cash_amount_kes = as.numeric(stringr::str_remove_all(cash_amount_kes, ",")))
class(binti$cash_amount_kes)
#> [1] "numeric"

# (3) The "-0.0" artifact in girls_enrolled: clamp with pmax, then
#     restore genuine blanks (pmax with na.rm = TRUE would otherwise
#     turn them into invented zeros - the NA-versus-0 rule from
#     Module 14).
na_enrolled <- is.na(binti$girls_enrolled)
binti <- binti |>
  mutate(girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE)) |>
  mutate(girls_enrolled = replace(girls_enrolled, na_enrolled, NA_real_))
min(binti$girls_enrolled, na.rm = TRUE)
#> [1] 0  (no negative zero survives)

# (4) yes/no answers become logical columns, exactly as in Module 14.
yesno_cols <- c(
  "early_warning_received",
  "early_action_cash_received",
  "school_materials_lost",
  "school_disrupted"
)
binti <- binti |>
  mutate(across(all_of(yesno_cols), \(x) x == "yes"))

# ---- 3. The modeling frame ------------------------------------

# Select the outcome and features, and drop rows where a model
# column is blank. Dropping is a deliberate, reported choice - the
# alternative is imputation, which Module 14 argued deserves care.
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
#> hardcoded); report this number alongside every result

# The base rate: always report it before any model. mean() of a
# logical column is the share of TRUE.
base_rate <- mean(binti_model$school_disrupted)
base_rate        # the share of households reporting school disruption
1 - base_rate    # the accuracy a lazy model earns by always saying FALSE

# Class-imbalance note: when the base rate sits far from 50/50, high
# accuracy can be earned by ignoring the minority class entirely.
# That is why sensitivity and specificity join accuracy below.

# Outcome as a two-level factor: FALSE is the reference level, TRUE
# is the event class the model estimates probabilities for.
binti_model <- binti_model |>
  mutate(school_disrupted = factor(school_disrupted, levels = c(FALSE, TRUE)))

# ---- 4. Split, recipe, and the logistic workflow ---------------

set.seed(2026)
binti_split <- initial_split(binti_model, prop = 0.8, strata = school_disrupted)
binti_train <- training(binti_split)
binti_test  <- testing(binti_split)
# strata = school_disrupted keeps the TRUE share similar in both
# halves - important when one class is the minority.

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
#> one row per coefficient: log-odds effects. Read the signs first
#> (which side of disruption each predictor pushes toward), then the
#> magnitudes - and keep them modest: a small synthetic sample

# ---- 5. Two kinds of prediction: class and probability ---------

binti_results <- augment(binti_fit, new_data = binti_test)

predict(binti_fit, new_data = binti_test, type = "class") |> head()
#> .pred_class: the hard yes/no label, TRUE above the 0.5 threshold

predict(binti_fit, new_data = binti_test, type = "prob") |> head()
#> .pred_FALSE and .pred_TRUE: the estimated probabilities

head(binti_results |> select(school_disrupted, .pred_class, .pred_TRUE))
#> the class column is just the probability compared with the
#> threshold; the probability is the richer object

# ---- 6. Confusion matrix and the three rates -------------------

cm <- conf_mat(binti_results, truth = school_disrupted,
               estimate = .pred_class, event_level = "second")
cm
#> rows are the truth, columns the prediction; the diagonal is right,
#> the off-diagonal wrong. Expect most errors on the minority class.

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

# ---- 7. Choosing a threshold -----------------------------------

# The 0.5 threshold is a default, not a law. Lower it to 0.3: more
# cases are flagged TRUE, sensitivity rises, specificity falls.
pred_03 <- factor(binti_results$.pred_TRUE >= 0.3, levels = c(FALSE, TRUE))

conf_mat(binti_results, truth = school_disrupted,
         estimate = pred_03, event_level = "second")

sensitivity(binti_results, truth = school_disrupted,
            estimate = pred_03, event_level = "second")
specificity(binti_results, truth = school_disrupted,
            estimate = pred_03, event_level = "second")
#> compare with the 0.5 matrix from the previous section: which
#> trade-off is right depends on costs - a missed disruption versus
#> a false alarm - not on the software's default

# ---- 8. ROC curve and AUC --------------------------------------

roc_auc(binti_results, truth = school_disrupted, .pred_TRUE,
        event_level = "second")
#> .estimate: the probability a random TRUE case ranks above a random
#> FALSE case; 0.5 would mean coin-flip ranking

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

# ---- 9. Comparison model: a decision tree ----------------------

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
#> compare against the logistic model's three numbers: trees split on
#> single thresholds, so they usually trade one error type for the
#> other rather than winning on both

# ---- 10. Honest interpretation ---------------------------------

# Three sentences that belong in every report of this analysis:
# 1. The coefficients are log-odds shifts estimated in a SMALL
#    SYNTHETIC sample; the effect sizes are modest and the
#    uncertainty around them is wide.
# 2. This is an observational survey: the model reports association,
#    never cause.
# 3. A single accuracy number against an unbalanced base rate
#    flatters the model; report the base rate, sensitivity,
#    specificity, and the AUC together, and expect most errors to
#    land on the minority class.

dir.create("outputs", showWarnings = FALSE)
ggsave(
  file.path("outputs", "binti_roc_curve.png"),
  plot = p_roc, width = 6, height = 5, dpi = 300
)
# -> a 1800 x 1500 pixel PNG (6 x 5 inches at 300 dpi)

# Done. Tick Module 24 in PROGRESS.md and move to the exercises.
