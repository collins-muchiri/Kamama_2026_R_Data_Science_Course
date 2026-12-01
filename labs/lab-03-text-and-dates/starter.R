# ============================================================
# Lab 03 - Text and dates
# Course: Kamama_2026_R_Data_Science_Course
#
# Replace every # TODO below with working code, then run the
# file top to bottom (Ctrl+Enter line by line, or select all
# and click Run). A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(tidyverse)

# ---- 1. County names -----------------------------------------
counties_raw <- c("NAIROBI", " kiambu ", "kisii", "Trans-Nzoia",
                  "elgeyo-marakwet", "Machakos")

# TODO 1a: trim the stray whitespace and title-case every entry
#          into counties_clean, then print it

# TODO 1b: use str_subset() to keep only the counties that
#          start with "K"

# TODO 1c: show how long every cleaned county name is with
#          str_length()

# ---- 2. Phone numbers ----------------------------------------
phones_raw <- c("0712345678", " 0722 345 678 ", "0733111222", "0110444555")

# TODO 2a: trim, remove ALL internal spaces, and replace a
#          leading 0 with +254 into phones_clean, then print it

# TODO 2b: str_detect() every cleaned number against the pattern
#          "^\\+254\\d{9}$" and wrap it in all()

# TODO 2c: str_length() check: every cleaned number must be 13
#          characters; wrap that in all() too

# ---- 3. Read the survey --------------------------------------
survey_path <- file.path("data", "binti-rising",
                         "kobo-household-survey_synthetic_2026.csv")
binti <- readr::read_csv(survey_path)

# TODO 3a: check class(binti$submission_date)

# TODO 3b: count the distinct text dates with n_distinct() and
#          remember the count for TODO 4c

# ---- 4. Parse the dates --------------------------------------

# TODO 4a: mutate submission_date = ymd(submission_date)

# TODO 4b: confirm the class is Date and that sum(is.na()) is 0

# TODO 4c: run n_distinct() again and compare with TODO 3b

# ---- 5. Summarize the window ---------------------------------

# TODO 5a: print min(), max(), and the span in days via
#          as.numeric(max - min)

# TODO 5b: tabulate the month with month(label = TRUE)

# TODO 5c: build the weekday distribution: mutate(weekday =
#          wday(submission_date, label = TRUE, week_start = 1))
#          then count(weekday)

# TODO 5d: name the busiest and quietest weekday in a comment,
#          read from YOUR table
