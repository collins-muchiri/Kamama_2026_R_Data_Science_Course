# ============================================================
# Lab 08 - Classify school disruption
# Course: Kamama_2026_R_Data_Science_Course
#
# Replace every # TODO below with working code, then run the
# file top to bottom (Ctrl+Enter line by line, or select all
# and click Run). A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidymodels")  # run once, first time only
library(tidyverse)
library(tidymodels)

source(file.path("data", "binti-rising", "load_data.R"))
# binti_raw is now in your session: the raw export, values untouched.

# ---- 1. Clean compactly ---------------------------------------

# TODO 1a: deduplicate submission ids with
#          dplyr::distinct(submission_id, .keep_all = TRUE), then
#          prove the fix with sum(duplicated(...)) - it must be 0

# TODO 1b: strip the commas from cash_amount_kes with
#          stringr::str_remove_all() and coerce with as.numeric();
#          blanks become NA - never invented zeros

# TODO 1c: recode the -0.0 artifacts in girls_enrolled with
#          pmax(girls_enrolled, 0, na.rm = TRUE), then restore the
#          genuine missing entries (Module 24 shows the two-step
#          pattern; check sum(is.na(...)) is still 8)

# TODO 1d: convert early_warning_received, early_action_cash_received,
#          school_materials_lost, and school_disrupted from
#          "yes"/"no" to logical with one dplyr::across() call

# ---- 2. Modeling frame and base rate --------------------------

# TODO 2a: convert county and respondent_gender to factors, select
#          the outcome and the predictors Module 24 selected, then
#          tidyr::drop_na(); print nrow(before) - nrow(after),
#          computed, never hardcoded

# TODO 2b: base_rate <- mean(school_disrupted); also print
#          1 - base_rate, the accuracy a lazy always-"no" model
#          earns; comment on why that number frames everything

# ---- 3. Split -------------------------------------------------

# TODO 3a: set.seed(2026), then rsample::initial_split(prop = 0.8,
#          strata = school_disrupted) into training and testing
#          sets; comment on why strata matters here

# ---- 4. Preprocess --------------------------------------------

# TODO 4a: make school_disrupted a two-level factor with FALSE
#          first, then recipes::recipe(school_disrupted ~ .,
#          data = binti_train) with step_dummy(county,
#          respondent_gender) and step_zv(all_predictors());
#          comment on what the FALSE-first ordering fixes

# ---- 5. Fit the logistic model --------------------------------

# TODO 5a: parsnip::logistic_reg() |> set_engine("glm") |>
#          set_mode("classification") inside workflow() with the
#          recipe; fit to the training data

# TODO 5b: broom::tidy() the extracted fit; read the coefficient
#          signs in a comment - which side of disruption does each
#          predictor push toward?

# ---- 6. Evaluate ----------------------------------------------

# TODO 6a: augment() the fitted workflow on the test set

# TODO 6b: conf_mat(truth = school_disrupted,
#          estimate = .pred_class, event_level = "second")

# TODO 6c: accuracy(), sensitivity(), specificity() with the same
#          event_level; comment on which error type dominates

# ---- 7. ROC curve ---------------------------------------------

# TODO 7a: roc_auc() against .pred_TRUE, and roc_curve() into a
#          data frame

# TODO 7b: ggplot sensitivity vs 1 - specificity with
#          geom_path(linewidth = 1) and the dashed diagonal, then
#          dir.create("outputs") and ggsave() the plot to outputs/

# ---- 8. Compare with a tree -----------------------------------

# TODO 8a: decision_tree() |> set_engine("rpart") |>
#          set_mode("classification") in a workflow with the same
#          recipe and split; fit, augment the test set, and compute
#          the same three rates

# TODO 8b: comment: which model wins which rate, and why a tree
#          rarely wins on both at once

# ---- 9. Interpret ---------------------------------------------

# TODO 9: write exactly five sentences, as comments: the base rate
#         and the bar it sets; which model earned which rate;
#         association, not causation; the small synthetic sample and
#         its wide uncertainty; why accuracy alone flatters an
#         unbalanced outcome
