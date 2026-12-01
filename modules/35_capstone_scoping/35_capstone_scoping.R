# ============================================================
# Module 35 - Capstone project: scoping and data selection
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("dplyr")  # run once, first time only
# install.packages("readr")  # run once, first time only
library(dplyr)
library(readr)

# ---- 1. Setup: the four datasets this audit inspects ---------

source(file.path("data", "gapminder", "load_data.R"))

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

data(iris)         # 150 flowers, 3 species
data(ToothGrowth)  # 60 guinea-pig observations

# ---- 2. Why audit before you commit --------------------------

# A capstone dataset is a commitment: weeks of cleaning, modeling,
# and writing sit on top of it. The audit prices that commitment in
# one compact row BEFORE you commit - sizes, completeness, missing-
# ness, duplicates, and column classes. Ten minutes here saves the
# classic Week 15 disaster: discovering mid-analysis that a column
# you need is unreadable text or full of gaps.

# ---- 3. audit_dataset(): one compact row per dataset ---------

audit_dataset <- function(df, name) {
  tibble::tibble(
    dataset         = name,
    n_rows          = nrow(df),
    n_cols          = ncol(df),
    n_complete_cols = sum(colSums(is.na(df)) == 0),
    total_missing   = sum(is.na(df)),
    duplicate_rows  = sum(duplicated(df)),
    column_classes  = paste(
      unique(vapply(df, function(x) class(x)[1], character(1))),
      collapse = ", "
    )
  )
}

# vapply() names the expected output type, unlike sapply(); the
# audit READS the data as-is and fixes nothing - its job is to tell
# you the price of admission.

# ---- 4. Audit gapminder --------------------------------------

audit_dataset(gapminder, "gapminder")
#> one compact row: 1704 rows, 6 columns, 6 complete columns,
#> 0 missing values, 0 duplicate rows (each country-year appears
#> once, so two full rows cannot match); the classes string lists
#> the distinct column types in the loader's data.frame

# ---- 5. Audit the Binti Rising household survey --------------

audit_dataset(binti, "binti_rising")
#> one compact row; every value is computed live from the CSV
#> itself - read them off your own run. The classes string is
#> expected to show chr where thousand separators kept a column as
#> text (cash_amount_kes), a cleaning task for Module 36.

# The survey carries exactly three duplicated submission ids:
binti |>
  count(submission_id) |>
  filter(n > 1)
#> BR-0100, BR-0125, BR-0251: the ids that appear more than once

length(binti |>
  count(submission_id) |>
  filter(n > 1) |>
  pull(submission_id))
#> 3 duplicated ids

# duplicate_rows in the audit counts FULL-row duplicates; id-level
# duplicates can differ in other columns and still be one survey
# submission recorded twice. The Module 14 cleaning verbs handle
# both: distinct() for full rows, distinct(submission_id,
# .keep_all = TRUE) for repeated ids.

# ---- 6. Audit iris and ToothGrowth ---------------------------

audit_dataset(iris, "iris")
#> one compact row: 150 rows, 5 columns, 3 species in the last
#> column, and the missing/duplicate counts computed live (iris is
#> famously complete - check your own run agrees)

audit_dataset(ToothGrowth, "ToothGrowth")
#> one compact row: 60 rows, 3 columns (len, supp, dose); the rest
#> computed live

# Compare the four rows as a calibration exercise: a perfectly
# clean teaching set, a realistic survey with id duplicates and
# comma-formatted numbers, and two compact built-ins.

# ---- 7. Combine and write the audit table --------------------

capstone_audit <- dplyr::bind_rows(
  audit_dataset(gapminder, "gapminder"),
  audit_dataset(binti, "binti_rising"),
  audit_dataset(iris, "iris"),
  audit_dataset(ToothGrowth, "ToothGrowth")
)

capstone_audit
#> four compact rows, one per audited dataset

dir.create("outputs", showWarnings = FALSE)
readr::write_csv(capstone_audit, file.path("outputs", "capstone_audit.csv"))
# -> outputs/capstone_audit.csv: the same four rows on disk

# ---- 8. Reading the audit: what each column tells you --------

message("Reading the audit:")
message("- n_rows, n_cols: big enough to model, small enough to commit (about 25 MB rule).")
message("- n_complete_cols vs n_cols: columns with missing values need a cleaning decision, not hope.")
message("- total_missing: zero is not automatically good - check the data is not pre-summarised into nothing to model.")
message("- duplicate_rows: full-row duplicates are usually entry errors; id-level duplicates (see binti) need distinct().")
message("- column_classes: character columns that should be numbers (see cash_amount_kes) are cleaning work for Module 36.")

# ---- 9. From audit to proposal -------------------------------

# The audit is the evidence for the hardest proposal field: WHY this
# data can answer your question. In the exercises you will draft the
# one-page proposal with explicit Answer here: fields - question,
# data, method, model, evaluation, milestones, risks - using this
# audit as proof the project is feasible.
#
# The SMART check and the audit together answer the two commitment
# questions:
#   Can the question be asked of this data?  -> response + features named
#   Can this data be worked with honestly?   -> the audit row above

# Done. Tick Module 35 in PROGRESS.md and move to the exercises.
