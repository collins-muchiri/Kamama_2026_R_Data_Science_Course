# ============================================================
# Kamama_2026_R_Data_Science_Course - data loader: binti-rising
#
# Purpose: load the synthetic Binti Rising household survey (a
# KoboToolbox-format export) into the object binti_raw, with
# submission_date parsed as a Date and county converted to a
# factor. No values are cleaned here - type fixes only. Value-level
# cleaning (duplicates, comma strings, the -0.0 artifacts, the
# skip-logic blanks) is Module 14 and lab-04 territory; loaders
# never edit values.
#
# Run from anywhere in the project: paths are built with
# file.path() relative to the course project root (the folder that
# contains README.md), so the loader behaves identically on Linux,
# macOS, and Windows. source() it from the project root, exactly
# like every other course script.
#
# Runtime: well under a second, and nothing is downloaded.
# ============================================================

binti_raw <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  col_types = readr::cols(submission_date = readr::col_date())
)

binti_raw$county <- factor(binti_raw$county)

# Self-check: fail loudly if the export shape ever changes.
expected_cols <- c(
  "submission_id",
  "submission_date",
  "county",
  "respondent_age",
  "respondent_gender",
  "household_size",
  "girls_enrolled",
  "early_warning_received",
  "lead_time_hours",
  "early_action_cash_received",
  "cash_amount_kes",
  "displacement_days",
  "asset_loss_kes",
  "school_materials_lost",
  "school_disrupted"
)

stopifnot(
  "binti-rising: expected columns are missing from the CSV" =
    all(expected_cols %in% names(binti_raw)),
  "binti-rising: submission_date did not parse as Date" =
    inherits(binti_raw$submission_date, "Date"),
  "binti-rising: county did not convert to factor" =
    is.factor(binti_raw$county)
)

message(sprintf(
  "binti-rising loaded: %d rows x %d cols, dates %s to %s",
  nrow(binti_raw),
  ncol(binti_raw),
  min(binti_raw$submission_date),
  max(binti_raw$submission_date)
))
