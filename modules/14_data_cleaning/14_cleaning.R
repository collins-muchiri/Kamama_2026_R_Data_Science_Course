# ============================================================
# Module 14 - Data cleaning: missing values, duplicates, type coercion
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# ---- 1. Packages ---------------------------------------------
# install.packages("tidyverse")  # run once, first time only
# install.packages("janitor")    # run once, first time only
# (lubridate ships inside the tidyverse)

library(tidyverse)
library(janitor)

# ---- 2. Read the raw export ----------------------------------
raw_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")

# Read it exactly as the survey platform delivered it. readr prints the
# column specification it guessed: watch for cash_amount_kes arriving
# as character (comma strings such as "5,139" defeat the numeric
# parser) and blank cells arriving as NA.
survey_raw <- readr::read_csv(raw_path)

nrow(survey_raw)
#> the number of rows in the raw export (computed, never hardcoded)

names(survey_raw)
#> submission_id, submission_date, county, respondent_age, respondent_gender,
#> household_size, girls_enrolled, early_warning_received, lead_time_hours,
#> early_action_cash_received, cash_amount_kes, displacement_days,
#> asset_loss_kes, school_materials_lost, school_disrupted

# ---- 3. Standardize names with janitor -----------------------
# The headers are already snake_case, but clean_names() is the standard
# first move on every import: it is a no-op here and a life-saver on
# the day an export arrives with "Submission ID" style headers.
survey <- survey_raw |> janitor::clean_names()

identical(names(survey), names(survey_raw))
#> [1] TRUE

# ---- 4. Remove duplicate submissions -------------------------
# Field exports can contain the same submission twice when a form is
# re-uploaded. Verify the count in code, look at the rows, then remove
# them with an explicit rule: keep the first occurrence.
sum(duplicated(survey$submission_id))
#> [1] 3   (exactly three ids appear twice: BR-0100, BR-0125 and BR-0251)

survey |>
  filter(duplicated(submission_id)) |>
  pull(submission_id)
#> the second occurrence of each duplicated id, in row order

survey <- survey |> dplyr::distinct(submission_id, .keep_all = TRUE)

sum(duplicated(survey$submission_id))
#> [1] 0

nrow(survey_raw) - nrow(survey)
#> [1] 3   (one row removed per duplicated id)

# ---- 5. Parse the submission date ----------------------------
# Dates arrive as text; parse them once, early.
survey <- survey |>
  dplyr::mutate(submission_date = lubridate::ymd(submission_date))

class(survey$submission_date)
#> [1] "Date"

unique(lubridate::year(survey$submission_date))
#> [1] 2026   (the export covers October and November 2026)

# ---- 6. girls_enrolled: the "-0.0" artifact ------------------
# An export can store zero as "-0.0". Numerically -0.0 == 0 is TRUE, so
# comparisons such as girls_enrolled < 0 never flag it, which is why we
# clamp the column instead of filtering it.
blank_enrolled <- is.na(survey$girls_enrolled)   # remember the true blanks

sum(survey$girls_enrolled < 0, na.rm = TRUE)
#> [1] 0   (negative zero is invisible to <)

survey <- survey |>
  dplyr::mutate(girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE))

sum(is.na(survey$girls_enrolled))
#> [1] 0   (side effect: pmax(..., na.rm = TRUE) swallowed the blanks too)

# Restore genuine missingness so an unknown count does not become an
# invented zero - the same NA-versus-0 distinction as the cash column.
# Compact alternative that never touches NA in the first place:
#   mutate(girls_enrolled = if_else(girls_enrolled == 0, 0, girls_enrolled))
survey <- survey |>
  dplyr::mutate(girls_enrolled = replace(girls_enrolled, blank_enrolled, NA_real_))

identical(is.na(survey$girls_enrolled), blank_enrolled)
#> [1] TRUE   (blanks are blanks again; the "-0.0" entries are now 0)

# ---- 7. Coerce cash_amount_kes -------------------------------
head(survey$cash_amount_kes)
#> a mix of comma strings such as "5,139", plain numbers, and NA where
#> the cell was empty

survey <- survey |>
  dplyr::mutate(
    cash_amount_kes = as.numeric(stringr::str_remove_all(cash_amount_kes, ","))
  )

class(survey$cash_amount_kes)
#> [1] "numeric"

# NA versus 0: a blank means no transfer was made at all, while a 0
# would mean a recorded transfer of zero shillings. as.numeric("")
# becomes NA, which is the truthful landing place for "did not
# receive". Never impute 0 into those blanks; state which group every
# summary describes.
sum(!is.na(survey$cash_amount_kes))
#> the number of recorded cash amounts (computed)

# ---- 8. Skip logic: lead_time_hours is valid missingness -----
# The form asked lead_time_hours only of warned households, so a blank
# here is structural, not an error. It must never be imputed as 0: a
# household with no warning did not wait "0 hours", it had no lead
# time at all.
survey <- survey |>
  dplyr::mutate(has_warning = early_warning_received == "yes")

sum(is.na(survey$lead_time_hours[survey$has_warning]))
#> [1] 0   (every warned household answered the lead-time question)

sum(is.na(survey$lead_time_hours[!survey$has_warning]))
#> equals the number of households that were never warned, exactly as
#> the skip logic predicts

# ---- 9. Convert yes/no columns to logical --------------------
yesno_cols <- c(
  "early_warning_received",
  "early_action_cash_received",
  "school_materials_lost",
  "school_disrupted"
)

survey <- survey |>
  dplyr::mutate(dplyr::across(dplyr::all_of(yesno_cols), \(x) x == "yes"))

# respondent_gender is female/male, not a yes/no answer, so it stays a
# plain character column. Logical columns make shares one call away:
identical(survey$has_warning, survey$early_warning_received)
#> [1] TRUE   (the derived flag and the converted column agree)

mean(survey$early_action_cash_received)
#> the share of households that received cash

sum(survey$school_disrupted)
#> the number of households reporting school disruption

# ---- 10. asset_loss_kes: leave the gaps as NA ----------------
sum(is.na(survey$asset_loss_kes))
#> the number of households with no recorded asset loss (computed)

# Decision: leave the blanks as NA. Unlike lead_time_hours there is no
# documented skip rule, so "confirmed no loss" cannot be distinguished
# from "never recorded". Imputing a single value would fabricate
# precision and shrink real variation; dropping rows would bias the
# sample if missingness is not random. Every later summary uses
# na.rm = TRUE and reports the missing count alongside the result.

# ---- 11. Validate with stopifnot -----------------------------
# No output means every check passed; a failure stops the script and
# names the broken condition. Note that all() returns NA if the vector
# contains NA, and stopifnot() rejects NA as well - fail-safe.
counties_expected <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")

stopifnot(
  "submission ids are unique" = sum(duplicated(survey$submission_id)) == 0,
  "submission dates fall in 2026" = all(lubridate::year(survey$submission_date) == 2026),
  "counties are the five study counties" = all(survey$county %in% counties_expected),
  "displacement days are never negative" = all(survey$displacement_days >= 0)
)

print("All validation checks passed.")
#> [1] "All validation checks passed."

# ---- 12. Audit table and save --------------------------------
# Everything below is computed from the tables, never hardcoded, so
# the audit stays correct if the export changes.
audit_metrics <- tibble::tribble(
  ~metric,                         ~value,
  "rows_read_from_csv",            nrow(survey_raw),
  "rows_in_cleaned_table",         nrow(survey),
  "duplicate_rows_removed",        nrow(survey_raw) - nrow(survey),
  "households_with_early_warning", sum(survey$early_warning_received),
  "households_receiving_cash",     sum(survey$early_action_cash_received)
)
audit_metrics

audit_missing <- tibble::tibble(
  column    = names(survey),
  n_missing = colSums(is.na(survey))
)
audit_missing |> dplyr::arrange(dplyr::desc(n_missing))
#> one row per column; blanks concentrate in respondent_age,
#> girls_enrolled, lead_time_hours, cash_amount_kes and asset_loss_kes

dir.create(file.path("outputs"), showWarnings = FALSE, recursive = TRUE)
saveRDS(survey, file.path("outputs", "binti-rising_cleaned.rds"))

# Verify the save by reading it back.
binti_check <- readRDS(file.path("outputs", "binti-rising_cleaned.rds"))
nrow(binti_check) == nrow(survey)
#> [1] TRUE

# Done. Tick Module 14 in PROGRESS.md and move to the exercises.
