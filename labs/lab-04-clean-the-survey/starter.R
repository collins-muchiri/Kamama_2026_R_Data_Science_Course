# ============================================================
# Lab 04 - Clean the survey (flagship lab)
# Course: Kamama_2026_R_Data_Science_Course
#
# Replace every # TODO below with working code, then run the
# file top to bottom (Ctrl+Enter line by line, or select all
# and click Run). A fresh session is assumed.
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
survey <- survey_raw |> janitor::clean_names()

# ---- 2. Duplicates -------------------------------------------

# TODO 2a: count duplicated submission ids with
#          sum(duplicated(survey$submission_id)) - expect 3

# TODO 2b: print the duplicated rows with filter(duplicated(...))
#          and pull(submission_id)

# TODO 2c: remove the duplicates with
#          dplyr::distinct(submission_id, .keep_all = TRUE),
#          reassign to survey, and re-check that the count is
#          now 0

# ---- 3. Dates ------------------------------------------------

# TODO 3: parse submission_date with lubridate::ymd(), confirm
#         the class is Date, and confirm sum(is.na()) is 0

# ---- 4. The -0.0 artifact ------------------------------------

# TODO 4a: comment first: why can girls_enrolled < 0 never flag
#          the -0.0 artifact?

# TODO 4b: recode with pmax(girls_enrolled, 0, na.rm = TRUE)

# TODO 4c: verify min(girls_enrolled, na.rm = TRUE) >= 0,
#          max(girls_enrolled, na.rm = TRUE) <= 5, and
#          sum(is.na(girls_enrolled)) is still 8

# ---- 5. Cash amounts -----------------------------------------

# TODO 5: strip commas with str_remove_all(cash_amount_kes, ",")
#         then coerce with as.numeric(); blanks become NA on
#         their own; print head() before and after so you can
#         see the change

# ---- 6. Skip logic -------------------------------------------

# TODO 6: group_by(early_warning_received) and summarize the row
#         count and the missing count of lead_time_hours;
#         confirm the pattern, then comment why imputing 0 here
#         would be a lie

# ---- 7. Logical columns and county ---------------------------

# TODO 7: with one dplyr::across() call, convert
#         early_warning_received, early_action_cash_received,
#         school_materials_lost, and school_disrupted to logical
#         via ~ .x == "yes"; convert county to factor

# ---- 8. Validate ---------------------------------------------

# TODO 8: write one stopifnot() block with named checks that
#         covers: unique ids, parsed dates inside 2026,
#         girls_enrolled within 0-5, county with 5 levels, the
#         skip-logic pattern, plausible ranges (ages 20-57,
#         household sizes 3-10, displacement 0-11), cash present
#         only for receivers, and the logical classes

# ---- 9. Audit ------------------------------------------------

# TODO 9: build an audit tibble with columns (column, class,
#         n_missing, n_distinct) using purrr::map_chr() and
#         purrr::map_int(), sorted by missing count, and print
#         it

# ---- 10. Save ------------------------------------------------

# TODO 10a: dir.create("outputs", showWarnings = FALSE)

# TODO 10b: saveRDS(survey, ...) to outputs/binti_survey_clean.rds

# TODO 10c: readRDS() it back and confirm identical() to survey
