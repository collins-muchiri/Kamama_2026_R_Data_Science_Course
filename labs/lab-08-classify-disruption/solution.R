# ============================================================
# Lab 08 - Classify school disruption
# Course: Kamama_2026_R_Data_Science_Course
#
# Worked solution for lab-08-classify-disruption. Run this
# file top to bottom. Expected outputs are shown as #> comments.
# A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidymodels")  # run once, first time only
library(tidyverse)
library(tidymodels)

source(file.path("data", "binti-rising", "load_data.R"))

# ---- 1. Clean compactly ---------------------------------------
# The same compact cleaning reconstructed in Module 24, so the
# results here are comparable with the module.

binti <- binti_raw |> dplyr::distinct(submission_id, .keep_all = TRUE)

sum(duplicated(binti$submission_id))
#> [1] 0 - the three doubled ids (BR-0100, BR-0125, BR-0251) are
#> collapsed to their first upload

binti <- binti |>
  dplyr::mutate(
    cash_amount_kes = as.numeric(stringr::str_remove_all(cash_amount_kes, ","))
  )
#> cash_amount_kes is now numeric; blanks became NA on their own -
#> a blank means "did not receive cash", never zero shillings

na_enrolled <- is.na(binti$girls_enrolled)
binti <- binti |>
  dplyr::mutate(
    girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE),
    girls_enrolled = replace(girls_enrolled, na_enrolled, NA_real_)
  )
#> pmax() clamps the -0.0 artifacts up to 0, but with
#> na.rm = TRUE it would also turn NA into 0 - the replace() step
#> restores the genuine missing entries afterwards

sum(is.na(binti$girls_enrolled))
#> [1] 8 - the genuine missing entries survived the recode

yesno_cols <- c(
  "early_warning_received",
  "early_action_cash_received",
  "school_materials_lost",
  "school_disrupted"
)
binti <- binti |>
  dplyr::mutate(dplyr::across(dplyr::all_of(yesno_cols), \(x) x == "yes"))
#> the four yes/no columns are now logical: TRUE for "yes"

# ---- 2. Modeling frame and base rate --------------------------
# Select the outcome and the predictors Module 24 selected, then set
# aside rows with a blank in any model column. Dropping is a
# deliberate, reported choice - print the cost, never hide it.

binti_model <- binti |>
  dplyr::mutate(
    county            = factor(county),
    respondent_gender = factor(respondent_gender)
  ) |>
  dplyr::select(
    school_disrupted, county, respondent_gender, respondent_age,
    household_size, girls_enrolled, early_warning_received,
    lead_time_hours, early_action_cash_received, cash_amount_kes
  ) |>
  tidyr::drop_na()

nrow(binti) - nrow(binti_model)
#> rows set aside because a model column was blank (computed);
#> report this number alongside every result

# The base rate, always before any model. mean() of a logical
# column is the share of TRUE.
base_rate <- mean(binti_model$school_disrupted)
base_rate
#> the share of households reporting disrupted schooling (computed)
1 - base_rate
#> the accuracy a lazy model earns by always predicting FALSE -
#> any candidate model must beat this bar, not merely look high

# Two-level factor: FALSE is the reference level, TRUE is the event
# class the model estimates probabilities for. This ordering is what
# event_level = "second" refers to in every metric below.
binti_model <- binti_model |>
  dplyr::mutate(school_disrupted = factor(school_disrupted,
                                          levels = c(FALSE, TRUE)))

# ---- 3. Split -------------------------------------------------
set.seed(2026)
binti_split <- rsample::initial_split(binti_model, prop = 0.8,
                                      strata = school_disrupted)
binti_train <- rsample::training(binti_split)
binti_test  <- rsample::testing(binti_split)
#> strata = school_disrupted keeps the TRUE share similar in both
#> halves - important when one class is the minority

# ---- 4. Preprocess --------------------------------------------
binti_rec <- recipes::recipe(school_disrupted ~ ., data = binti_train) |>
  recipes::step_dummy(county, respondent_gender) |>
  recipes::step_zv(all_predictors())
#> step_dummy() codes the two categoricals as 0/1 columns;
#> step_zv() drops any predictor that never varies in the training
#> data, which glm() would otherwise choke on

# ---- 5. Fit the logistic model --------------------------------
logit_spec <- parsnip::logistic_reg() |>
  parsnip::set_engine("glm") |>
  parsnip::set_mode("classification")

binti_fit <- workflows::workflow() |>
  workflows::add_recipe(binti_rec) |>
  workflows::add_model(logit_spec) |>
  workflows::fit(data = binti_train)

broom::tidy(workflows::extract_fit_parsnip(binti_fit))
#> one row per coefficient, on the log-odds scale. Read the signs
#> first - which side of disruption each predictor pushes toward -
#> then the magnitudes, and keep them modest: this is a small
#> synthetic sample

# ---- 6. Evaluate ----------------------------------------------
binti_results <- workflows::augment(binti_fit, new_data = binti_test)

conf_mat(binti_results, truth = school_disrupted,
         estimate = .pred_class, event_level = "second")
#> a 2 x 2 table: rows are the truth, columns the prediction; the
#> diagonal is right, the off-diagonal wrong. With an unbalanced
#> base rate, expect most errors to land on the minority class

accuracy(binti_results, truth = school_disrupted,
         estimate = .pred_class, event_level = "second")
#> the overall share of correct calls (computed)

sensitivity(binti_results, truth = school_disrupted,
            estimate = .pred_class, event_level = "second")
#> the share of TRUE cases the model catches; event_level = "second"
#> tells yardstick that TRUE, the second factor level, is the event

specificity(binti_results, truth = school_disrupted,
            estimate = .pred_class, event_level = "second")
#> the share of FALSE cases the model clears correctly (computed)

# ---- 7. ROC curve ---------------------------------------------
roc_auc(binti_results, truth = school_disrupted, .pred_TRUE,
        event_level = "second")
#> one row with .estimate: the probability a random TRUE case ranks
#> above a random FALSE case; 0.5 would mean coin-flip ranking

roc_df <- yardstick::roc_curve(binti_results, truth = school_disrupted,
                               .pred_TRUE, event_level = "second")

p_roc <- ggplot2::ggplot(roc_df,
                         ggplot2::aes(x = 1 - specificity,
                                      y = sensitivity)) +
  ggplot2::geom_path(linewidth = 1) +
  ggplot2::geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  ggplot2::labs(
    title = "ROC curve: school disruption model (lab 08)",
    x = "1 - Specificity (false-positive rate)",
    y = "Sensitivity (true-positive rate)"
  ) +
  ggplot2::theme_bw()

p_roc
#> a useful curve bows above the dashed diagonal, which marks the
#> performance of random guessing

dir.create("outputs", showWarnings = FALSE)
ggplot2::ggsave(
  file.path("outputs", "binti_roc_curve_lab08.png"),
  plot = p_roc, width = 6, height = 5, dpi = 300
)

file.exists(file.path("outputs", "binti_roc_curve_lab08.png"))
#> [1] TRUE - the structural check, not a promise

# ---- 8. Compare with a tree -----------------------------------
tree_spec <- parsnip::decision_tree() |>
  parsnip::set_engine("rpart") |>
  parsnip::set_mode("classification")

tree_fit <- workflows::workflow() |>
  workflows::add_recipe(binti_rec) |>
  workflows::add_model(tree_spec) |>
  workflows::fit(data = binti_train)

tree_results <- workflows::augment(tree_fit, new_data = binti_test)

accuracy(tree_results, truth = school_disrupted,
         estimate = .pred_class, event_level = "second")
sensitivity(tree_results, truth = school_disrupted,
            estimate = .pred_class, event_level = "second")
specificity(tree_results, truth = school_disrupted,
            estimate = .pred_class, event_level = "second")
#> the same three rates for the tree (computed); compare them with
#> the logistic model's printed numbers. Trees split on single
#> thresholds, so they usually trade one error type for the other
#> rather than winning on both at once

# ---- 9. Interpret ---------------------------------------------
# Five sentences for the report, in plain language:
# 1. Before judging any model, look at the base rate printed above:
#    it is the share of households reporting disrupted schooling,
#    and it sets the bar an always-"no" rule would clear.
# 2. The logistic regression and the decision tree each earned the
#    accuracy, sensitivity, and specificity printed above, and the
#    honest comparison reads all three numbers together rather than
#    crowning one model on accuracy alone.
# 3. This is an observational survey, so the model reports
#    association between the predictors and disruption, never cause.
# 4. The sample is small and fully synthetic, so the coefficients
#    carry wide uncertainty and no number here describes a real
#    county.
# 5. Because the outcome is unbalanced, accuracy alone flatters the
#    model; report the base rate, sensitivity, specificity, and the
#    AUC together, and expect most mistakes to land on the minority
#    class.

# ---- Takeaways ------------------------------------------------
# Clean compactly, report the base rate, split with a seed,
# preprocess with a recipe, fit in a workflow, score with
# yardstick, and finish with sentences a programme officer could
# repeat without embarrassment. The same loop generalizes to any
# yes/no outcome the survey might carry next year.
