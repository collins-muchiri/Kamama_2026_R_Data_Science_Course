# Lab 08 - Classify school disruption

Supports Module 23 (tidymodels fundamentals) and Module 24 (classification
models). Estimated time: 90-120 minutes.

## The story

The Binti Rising team wants to know which households are most likely to
report that flooding disrupted their children's schooling. That question
is a classification problem: the outcome `school_disrupted` is yes/no, and
Module 24 built a model for it. Here you rebuild that model end to end,
on your own: clean the export compactly, report the base rate before you
touch any model, split the data with a fixed seed, preprocess with a
recipe, fit a logistic regression inside a workflow, score it properly,
let a decision tree try to beat it, and then write the part that matters
most - a five-sentence interpretation that says exactly what the numbers
do and do not support.

## What you will practice

- Compact inline cleaning: deduplication, comma-stripping, the -0.0
  recode, and yes/no-to-logical conversion
- Reporting the base rate with `mean()` before judging any model
- `set.seed()` with `rsample::initial_split()` and outcome strata
- `recipes::recipe()` with `step_dummy()` and `step_zv()`
- `parsnip::logistic_reg()` with `engine = "glm"` inside a `workflow()`
- `yardstick::conf_mat()`, `accuracy()`, `sensitivity()`,
  `specificity()`, and `roc_auc()`, plus a saved ROC curve
- A `decision_tree()` with `engine = "rpart"` on the same split
- Plain-language interpretation with honesty cautions

## The data

Load the raw export with `source(file.path("data", "binti-rising",
"load_data.R"))`, which calls `readr::read_csv()` and puts `binti_raw`
in your session. The column dictionary in `data/binti-rising/README.md`
describes every column and its quirks. Facts you can rely on - and can
verify, rather than trust: exactly 3 submission ids appear twice
(BR-0100, BR-0125, BR-0251), so
`sum(duplicated(binti_raw$submission_id))` prints 3; `girls_enrolled`
holds 8 missing entries and some -0.0 artifacts; `cash_amount_kes` mixes
"5,139"-style text with plain numbers; `lead_time_hours` is blank exactly
when `early_warning_received` is "no" (Kobo skip logic - keep those
blanks as NA); and the outcome column is `school_disrupted`. The survey
covers five counties: Tana River, Turkana, Kilifi, Samburu, and Garissa.

## Tasks

1. **Clean compactly.** Deduplicate submission ids with
   `dplyr::distinct(submission_id, .keep_all = TRUE)` and prove the fix
   with `sum(duplicated(...))`. Strip the commas from `cash_amount_kes`
   with `stringr::str_remove_all()` and coerce with `as.numeric()`, so
   blanks become NA on their own. Recode the -0.0 artifacts in
   `girls_enrolled` with `pmax(girls_enrolled, 0, na.rm = TRUE)` while
   keeping the 8 genuine missing entries missing. Convert
   `early_warning_received`, `early_action_cash_received`,
   `school_materials_lost`, and `school_disrupted` to logical with one
   `dplyr::across()` call.
2. **Build the modeling frame and report the base rate.** Convert
   `county` and `respondent_gender` to factors, select the outcome and
   the predictors Module 24 selected, set aside rows with any missing
   model column using `tidyr::drop_na()`, and print how many rows were
   set aside (computed, never hardcoded). Then compute
   `mean(school_disrupted)` - the base rate - and `1 - base_rate`, and
   explain in a comment why the second number is the score a lazy
   always-"no" model would earn.
3. **Split.** Call `set.seed(2026)`, then
   `rsample::initial_split(prop = 0.8, strata = school_disrupted)` and
   build the training and testing sets. Comment on why the `strata`
   argument matters when one outcome class is the minority.
4. **Preprocess.** Create
   `recipes::recipe(school_disrupted ~ ., data = binti_train)` with
   `step_dummy(county, respondent_gender)` and
   `step_zv(all_predictors())`. Make sure `school_disrupted` is a
   two-level factor with FALSE first, and note in a comment what that
   ordering fixes.
5. **Fit the logistic model.** Combine
   `parsnip::logistic_reg()` with `set_engine("glm")` and
   `set_mode("classification")` into a `workflow()` together with the
   recipe, fit to the training data, and inspect the coefficients with
   `broom::tidy()` on the extracted fit. Read the signs first: which
   side of disruption does each predictor push toward?
6. **Evaluate.** `augment()` the fitted workflow on the test set, print
   the `conf_mat()` with `truth = school_disrupted`,
   `estimate = .pred_class`, and `event_level = "second"`, then compute
   `accuracy()`, `sensitivity()`, and `specificity()` with the same
   `event_level`. Comment on which error type dominates and why.
7. **ROC curve.** Compute `roc_auc()` against `.pred_TRUE`, build the
   `roc_curve()` data frame, plot sensitivity against 1 - specificity
   with `geom_path(linewidth = 1)` and the dashed diagonal, and save the
   plot to `outputs/` with `ggsave()` after `dir.create("outputs")`.
8. **Compare with a tree.** Fit
   `decision_tree()` with `engine = "rpart"` and
   `set_mode("classification")` in a workflow using the same recipe and
   split, augment the test set, and compute the same three rates.
   Comment on which model wins which rate.
9. **Interpret in five sentences.** Write exactly five sentences as
   comments: the base rate and the bar it sets; which model earned which
   rate; association, not causation; the small synthetic sample and its
   wide uncertainty; and why accuracy alone flatters an unbalanced
   outcome.

## Hints

- Module 23 introduces the recipe-workflow-parsnip trio; Module 24
  builds this exact model on this exact data. Keep the Module 24 script
  open beside the lab and compare section by section.
- `event_level = "second"` tells yardstick that TRUE, the second factor
  level, is the event. Without it, the metrics answer a different
  question.
- `pmax(girls_enrolled, 0, na.rm = TRUE)` quietly turns NA into 0.
  Preserve the genuine missing entries with a `replace()` step - Module
  24 shows the two-line pattern.
- `tidyr::drop_na()` on the modeling frame is a deliberate, reported
  choice; print the number of set-aside rows rather than letting it
  happen silently.

## Starter and solution

Work through the numbered `# TODO` markers in `starter.R` top to bottom.
Open `solution.R` only after you have attempted the step, and compare
with the `#>` comments, which show the expected shape of the printed
output.

## Expected output

All checks below are structural - verify each one with code, and never
trust a memorized number.

- After cleaning, `sum(duplicated(binti$submission_id))` prints 0, and
  `sum(is.na(binti$girls_enrolled))` still prints 8.
- The base rate prints as a single proportion, and `1 - base_rate` is
  visibly the score an always-"no" model would earn.
- The confusion matrix prints as a 2 x 2 table; `accuracy()`,
  `sensitivity()`, and `specificity()` each return a one-row tibble with
  an `.estimate` column.
- `roc_auc()` returns a one-row tibble, and the saved ROC curve exists:
  `file.exists(file.path("outputs", "binti_roc_curve_lab08.png"))`
  prints TRUE.
- The decision tree produces the same trio of rate tibbles on the same
  test set, and the final comment block contains exactly five
  sentences.

## Self-check questions

1. Why must the base rate be reported before any accuracy figure?
2. What does `event_level = "second"` change in `conf_mat()` and
   `sensitivity()`, and what goes wrong if you omit it?
3. `pmax(girls_enrolled, 0, na.rm = TRUE)` meets three kinds of values:
   a genuine 0, a -0.0 artifact, and NA. What does it return for each,
   and how do you restore the NAs?
4. Why does a decision tree rarely beat the logistic model on both
   sensitivity and specificity at the same time?
