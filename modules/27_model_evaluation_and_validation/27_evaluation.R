# ============================================================
# Module 27 - Model evaluation and validation
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidymodels")  # run once, first time only
library(tidymodels)   # loads rsample, parsnip, recipes, workflows,
                      # yardstick, tune, broom, dplyr and ggplot2
# install.packages("readr")       # installed with tidyverse in Module 12
library(readr)
# install.packages("stringr")     # installed with tidyverse in Module 12
library(stringr)

# ---- 1. Why one split is not enough ------------------------

# Module 26 scored forecasts on one held-out window, and Module
# 21 compared models on a single test set. A single split is
# one random draw: reshuffle the rows and the score moves.
# With 142 countries, a fifth of the data is fewer than 30
# rows, and one unlucky draw can hide a good model or flatter
# a bad one.
#
# Resampling repeats the train/test experiment several times on
# different cuts of the same data and reports the spread of the
# resulting scores. The mean is steadier, and the spread tells
# you whether a difference between models is signal or noise.

# ---- 2. The vocabulary: train, validation, and test --------

# Three roles, three jobs:
# - training set:   the data the model's coefficients are
#                   estimated from
# - validation set: the data used to compare models and tune
#                   choices; cross-validation plays this role by
#                   reusing the training data many times
# - test set:       the data touched exactly once, at the end,
#                   for the honest final number
#
# Hold out a test set first, then cross-validate on the rest.

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |>
  filter(year == 2007) |>
  mutate(log_gdp = log10(gdpPercap))
nrow(gap_2007)    # 142 rows: one per country

set.seed(2026)    # ALWAYS seed before any random split
gap_split <- initial_split(gap_2007, prop = 0.8)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)
nrow(gap_train)   # about 80 percent of 142: see the printed value
nrow(gap_test)    # the remainder, untouched until section 6

# ---- 3. Baseline models: the bar to beat -------------------

# Before any model, build the cheapest rivals. A model that
# cannot beat these is not worth interpreting.

# Regression baseline: predict the training mean for everyone.
mean_rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}
baseline_rmse <- mean_rmse(gap_test$lifeExp, mean(gap_train$lifeExp))
baseline_rmse
#> the error of a model that ignores every predictor (computed)

# Classification baseline: predict the more common class for
# everyone (shown on the binti survey in section 7).

# ---- 4. k-fold cross-validation: the regression task -------

# Split the training data into v folds. Each fold takes one
# turn as a mini test set while the other four train the model.
# Five folds means five fitted models and five scores.

set.seed(2026)
gap_folds <- vfold_cv(gap_train, v = 5)
gap_folds
#> a 5-row tibble; the splits column holds each fold's training
#> and assessment sets

gap_lm <- linear_reg() |> set_engine("lm")

gap_wflow <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp + continent, data = gap_train)) |>
  add_model(gap_lm)

set.seed(2026)    # harmless here, but a firm habit before resampling
gap_res <- fit_resamples(gap_wflow, resamples = gap_folds)
collect_metrics(gap_res)
#> one row per default metric (rmse and rsq for regression):
#> mean, n, and std_err columns (computed)

# ---- 5. Metric sets with yardstick -------------------------

# Default metrics are a start; a metric_set makes your choice
# explicit and portable between models.
reg_metrics <- metric_set(rmse, mae, rsq)

set.seed(2026)
gap_res3 <- fit_resamples(gap_wflow, resamples = gap_folds,
                          metrics = reg_metrics)
collect_metrics(gap_res3)
#> three rows now: rmse, mae and rsq (computed)

# What each metric rewards:
# - rmse: root mean squared error, in years of life here; it
#   punishes large misses because errors are squared
# - mae:  mean absolute error, also in years; steadier under
#   outliers
# - rsq:  share of variance explained; higher is better, while
#   rmse and mae are lower-is-better

# ---- 6. Comparing two models honestly ----------------------

# The same folds, the same metrics, and a comparison that
# respects the noise: mean plus standard error across folds.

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

summarise_cv(per_fold_income)                     # income only
summarise_cv(collect_metrics(gap_res3, summarize = FALSE) |>
               filter(.metric == "rmse"))         # income + continent
#> two one-row tables (computed); a gap larger than a couple of
#> standard errors is a gap you can believe in

# The full honest sequence: cross-validate to choose, then test
# the winner exactly once.
wflow_full <- workflow() |>
  add_recipe(recipe(lifeExp ~ log_gdp + continent, data = gap_train)) |>
  add_model(gap_lm)

set.seed(2026)
final_fit <- last_fit(wflow_full, split = gap_split)
collect_metrics(final_fit)
#> rmse and rsq on the held-out test rows only: one honest
#> number, computed once

# ---- 7. Classification task: the binti survey --------------

# The compact cleaning below reconstructs Module 14's final
# cleaned table; see Module 14 for the full walkthrough of
# every step. Read the raw export first.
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

# Keep rows with a known outcome and known predictors, and put
# the event (TRUE) first so yardstick measures sensitivity for
# "school disrupted".
model_survey <- survey |>
  filter(!is.na(school_disrupted),
         !is.na(early_warning_received),
         !is.na(early_action_cash_received)) |>
  mutate(school_disrupted = factor(school_disrupted,
                                   levels = c(TRUE, FALSE)))

# Majority-class baseline: predict the more common class for
# everyone and see how far a real model must go to earn its keep.
mean(model_survey$school_disrupted == "FALSE")
#> the majority-class accuracy (computed)

binti_rec <- recipe(
  school_disrupted ~ early_warning_received + early_action_cash_received,
  data = model_survey
)
binti_lr <- logistic_reg() |> set_engine("glm")
binti_wflow <- workflow() |>
  add_recipe(binti_rec) |>
  add_model(binti_lr)

cls_metrics <- metric_set(accuracy, sensitivity, specificity, roc_auc)

set.seed(2026)
binti_folds <- vfold_cv(model_survey, v = 5, strata = school_disrupted)
#> strata = school_disrupted keeps the rarer class represented
#> in every fold

set.seed(2026)
binti_res <- fit_resamples(binti_wflow, resamples = binti_folds,
                           metrics = cls_metrics,
                           control = control_resamples(save_pred = TRUE))
collect_metrics(binti_res)
#> four rows: accuracy, sensitivity, specificity and roc_auc
#> (computed)

collect_predictions(binti_res)
#> one row per held-out household across all folds, with
#> .pred_class and .pred_TRUE columns

# Read the metrics together:
# - accuracy:   share of correct calls overall; flatters a model
#               on an imbalanced outcome
# - sensitivity: share of true events correctly flagged
# - specificity: share of non-events correctly left alone
# - roc_auc:    the trade-off across every decision threshold

# ---- 8. Overfitting, underfitting, and data leakage --------

# Overfitting: the model memorizes noise. Signature: excellent
# performance on training data, clearly worse on held-out
# folds. Underfitting: the model is too simple to capture the
# signal; training and validation scores are both poor. The
# baseline from section 3 is your anchor: a complex model that
# cannot beat the mean predictor is overfitting for nothing.
#
# Data leakage: any information from the validation or test
# sets that sneaks into fitting. The classic form is computing
# preprocessing (means, standard deviations, factor levels) on
# all the data before resampling, so every fold has peeked at
# the others.
#
#   # WRONG (illustration only): scaling with all-row statistics
#   # leaky_sd <- sd(gap_2007$log_gdp)   # sees every fold
#   #
#   # RIGHT: step_normalize(log_gdp) inside a recipe learns its
#   # mean and sd per fold, and a workflow enforces the recipe
#   # discipline automatically, making the mistake hard to make.
#
# If your cross-validated score is noticeably worse than the
# same model's training score, you have learned something real;
# trust the cross-validated number.

# ---- 9. One more resampler: the bootstrap ------------------

# bootstraps() resamples the rows WITH replacement; rows left
# out form the assessment set. Bootstraps shine for uncertainty
# estimates (how much would a number move across repeated
# samples?) more than for model selection, but they slot into
# the same fit_resamples() machinery.

set.seed(2026)
gap_boot <- bootstraps(gap_train, times = 5)
gap_boot
#> 5 rows: each split samples the training rows with replacement

fit_resamples(wflow_full, resamples = gap_boot) |>
  collect_metrics()
#> metrics averaged over 5 bootstrap resamples (computed)

# Done. Tick Module 27 in PROGRESS.md and move to the exercises.
