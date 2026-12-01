# ============================================================
# Lab 04 - Clean the survey (flagship lab)
# Course: Kamama_2026_R_Data_Science_Course
#
# Worked solution for lab-04-clean-the-survey. Run this file
# top to bottom. Expected outputs are shown as #> comments. A
# fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
# install.packages("janitor")    # run once, first time only
library(tidyverse)
library(janitor)

# ---- 1. Read and standardize ---------------------------------
raw_path <- file.path("data", "binti-rising",
                      "kobo-household-survey_synthetic_2026.csv")

survey_raw <- readr::read_csv(raw_path)
#> readr prints the column specification it guessed: notice that
#> cash_amount_kes arrives as character (comma strings defeat the
#> numeric parser) and blank cells arrive as NA.

survey <- survey_raw |> janitor::clean_names()
identical(names(survey), names(survey_raw))
#> TRUE (the headers were already snake_case; clean_names() is
#> the standard first move on every import)

# ---- 2. Duplicates -------------------------------------------
# Field exports can contain the same submission twice when a
# form is re-uploaded. Verify in code, look at the rows, then
# remove with an explicit rule: keep the first occurrence.
sum(duplicated(survey$submission_id))
#> 3 (exactly three ids appear twice: BR-0100, BR-0125, BR-0251)

survey |>
  dplyr::filter(duplicated(submission_id)) |>
  dplyr::pull(submission_id)
#> the second occurrence of each duplicated id, in row order

survey <- survey |> dplyr::distinct(submission_id, .keep_all = TRUE)

sum(duplicated(survey$submission_id))
#> 0
nrow(survey_raw) - nrow(survey)
#> 3 (one row removed per duplicated id)

# ---- 3. Dates ------------------------------------------------
survey <- survey |>
  dplyr::mutate(submission_date = lubridate::ymd(submission_date))

class(survey$submission_date)
#> "Date"
sum(is.na(survey$submission_date))
#> 0 (every text date matched YYYY-MM-DD)

# ---- 4. The -0.0 artifact in girls_enrolled ------------------
# The export stores some zeros as "-0.0". Numerically -0.0 == 0
# is TRUE, so comparisons such as girls_enrolled < 0 never flag
# it - the artifact is invisible to ordinary tests. pmax()
# raises every value to at least 0, which normalizes the
# artifact while leaving genuine zeros and NA values untouched.
survey <- survey |>
  dplyr::mutate(girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE))

min(survey$girls_enrolled, na.rm = TRUE)
#> 0
max(survey$girls_enrolled, na.rm = TRUE)
#> 5 (the documented range is 0-5)
sum(is.na(survey$girls_enrolled))
#> 8 (the documented missing count; pmax() did not touch the NAs)

# ---- 5. Cash amounts -----------------------------------------
head(survey$cash_amount_kes)
#> a mix of comma strings, plain numbers, and NA for the
#> households that did not receive cash

survey <- survey |>
  dplyr::mutate(
    cash_amount_kes = cash_amount_kes |>
      stringr::str_remove_all(",") |>
      as.numeric()
  )
# as.numeric() keeps the blanks (already NA from readr) as NA
# and turns every comma string into a proper number.
# readr::parse_number(cash_amount_kes) is a one-call alternative
# to the strip-then-coerce route.

sum(is.na(survey$cash_amount_kes))
#> one NA per household that did not receive cash (computed)

# ---- 6. Skip logic in lead_time_hours ------------------------
# The lead-time question was only asked of households that
# received an early warning. A blank therefore means "question
# not asked", NOT zero hours. Imputing 0 would invent a
# household that was warned with no time to act - a different
# thing entirely, and a wrong one.
survey |>
  dplyr::group_by(early_warning_received) |>
  dplyr::summarize(
    n = dplyr::n(),
    n_missing_lead_time = sum(is.na(lead_time_hours))
  )
#> two rows: the missing lead times sit exactly with the "no"
#> households, and the "yes" households all have a lead time

# ---- 7. Logical columns and county factor --------------------
survey <- survey |>
  dplyr::mutate(
    dplyr::across(
      c(early_warning_received, early_action_cash_received,
        school_materials_lost, school_disrupted),
      ~ .x == "yes"
    ),
    county = factor(county)
  )
# .x == "yes" maps "yes" to TRUE, "no" to FALSE, and leaves NA
# as NA - the same NA behavior you met in lab-01.

# ---- 8. Validate ---------------------------------------------
# stopifnot() passes silently when every condition is TRUE and
# stops with the check's name when one fails.
stopifnot(
  "submission ids are unique" =
    sum(duplicated(survey$submission_id)) == 0,
  "all dates parsed" =
    !any(is.na(survey$submission_date)),
  "dates are inside 2026" =
    all(lubridate::year(survey$submission_date) == 2026),
  "girls_enrolled never below 0" =
    all(survey$girls_enrolled >= 0, na.rm = TRUE),
  "girls_enrolled never above 5" =
    all(survey$girls_enrolled <= 5, na.rm = TRUE),
  "county has exactly 5 levels" =
    nlevels(survey$county) == 5,
  "no lead time recorded without a warning" =
    all(is.na(survey$lead_time_hours[!survey$early_warning_received])),
  "every warned household has a lead time" =
    !any(is.na(survey$lead_time_hours[survey$early_warning_received])),
  "lead times plausible (24-95 hours)" =
    all(survey$lead_time_hours >= 24 &
          survey$lead_time_hours <= 95, na.rm = TRUE),
  "no cash amounts recorded for non-receivers" =
    all(is.na(survey$cash_amount_kes[!survey$early_action_cash_received])),
  "cash amounts are non-negative" =
    all(survey$cash_amount_kes >= 0, na.rm = TRUE),
  "yes/no columns are logical" =
    is.logical(survey$early_warning_received) &&
      is.logical(survey$early_action_cash_received) &&
      is.logical(survey$school_materials_lost) &&
      is.logical(survey$school_disrupted),
  "respondent ages plausible (20-57)" =
    all(survey$respondent_age >= 20 &
          survey$respondent_age <= 57, na.rm = TRUE),
  "household sizes plausible (3-10)" =
    all(survey$household_size >= 3 &
          survey$household_size <= 10, na.rm = TRUE),
  "displacement days plausible (0-11)" =
    all(survey$displacement_days >= 0 &
          survey$displacement_days <= 11, na.rm = TRUE),
  "asset losses are non-negative" =
    all(survey$asset_loss_kes >= 0, na.rm = TRUE)
)
#> (silent: every check passed)

# ---- 9. Audit table ------------------------------------------
# One computed row per column - never a hand-typed summary.
audit <- tibble::tibble(
  column = names(survey),
  class = purrr::map_chr(survey, ~ class(.x)[1]),
  n_missing = purrr::map_int(survey, ~ sum(is.na(.x))),
  n_distinct = purrr::map_int(survey, ~ dplyr::n_distinct(.x[!is.na(.x)]))
) |>
  dplyr::arrange(dplyr::desc(n_missing))
audit
#> one row per column, sorted by missing count; the skip-logic
#> blanks and the did-not-receive cash blanks lead the table,
#> and girls_enrolled shows its 8 missing entries

# ---- 10. Save ------------------------------------------------
dir.create("outputs", showWarnings = FALSE)

clean_path <- file.path("outputs", "binti_survey_clean.rds")
saveRDS(survey, clean_path)

restored <- readRDS(clean_path)
identical(survey, restored)
#> TRUE (the RDS preserves types exactly, unlike a CSV round
#> trip, which would flatten factors and dates back to text)

# ---- Takeaways -----------------------------------------------
# The pipeline is now: read -> clean_names -> dedupe -> parse
# dates -> fix artifacts -> honor skip logic -> logical types ->
# stopifnot -> audit -> saveRDS. Module 15 and labs 08 and 09
# build directly on outputs/binti_survey_clean.rds.
