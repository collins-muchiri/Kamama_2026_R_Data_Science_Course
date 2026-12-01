# ============================================================
# Lab 03 - Text and dates
# Course: Kamama_2026_R_Data_Science_Course
#
# Worked solution for lab-03-text-and-dates. Run this file top
# to bottom. Expected outputs are shown as #> comments. A fresh
# session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(tidyverse)

# ---- 1. County names -----------------------------------------
counties_raw <- c("NAIROBI", " kiambu ", "kisii", "Trans-Nzoia",
                  "elgeyo-marakwet", "Machakos")

counties_clean <- counties_raw |>
  stringr::str_trim() |>
  stringr::str_to_title()
counties_clean
#> "Nairobi" "Kiambu" "Kisii" "Trans-Nzoia" "Elgeyo-Marakwet" "Machakos"
#> (str_squish() would also collapse internal runs of spaces)

stringr::str_subset(counties_clean, "^K")
#> "Kiambu" "Kisii"

stringr::str_length(counties_clean)
#> 7 6 5 11 15 8

# ---- 2. Phone numbers ----------------------------------------
phones_raw <- c("0712345678", " 0722 345 678 ", "0733111222", "0110444555")

phones_clean <- phones_raw |>
  stringr::str_trim() |>
  stringr::str_remove_all(" ") |>
  stringr::str_replace("^0", "+254")
phones_clean
#> "+254712345678" "+254722345678" "+254733111222" "+254110444555"

all(stringr::str_detect(phones_clean, "^\\+254\\d{9}$"))
#> TRUE (every number now matches the Kenyan mobile pattern)
all(stringr::str_length(phones_clean) == 13)
#> TRUE (+254 plus 9 digits is exactly 13 characters)

# ---- 3. Read the survey --------------------------------------
survey_path <- file.path("data", "binti-rising",
                         "kobo-household-survey_synthetic_2026.csv")
binti <- readr::read_csv(survey_path)

class(binti$submission_date)
#> "character" (the CSV stores plain text; readr did not guess a
#> date format)
n_distinct(binti$submission_date)
#> the number of distinct interview dates in the file (computed)

# ---- 4. Parse the dates --------------------------------------
binti <- binti |>
  dplyr::mutate(submission_date = lubridate::ymd(submission_date))

class(binti$submission_date)
#> "Date"
sum(is.na(binti$submission_date))
#> 0 (every text date matched YYYY-MM-DD; a nonzero count would
#>   mean the format differs and ymd needs help)
n_distinct(binti$submission_date)
#> unchanged: parsing changed the type, not the values

# ---- 5. Summarize the window ---------------------------------
min(binti$submission_date)
#> the first interview date (October 2026)
max(binti$submission_date)
#> the last interview date (November 2026)

window_days <- as.numeric(max(binti$submission_date) -
                            min(binti$submission_date))
window_days
#> the interview window in days (computed)

table(lubridate::month(binti$submission_date, label = TRUE))
#> two labeled counts, one for October and one for November 2026

weekday_table <- binti |>
  dplyr::mutate(
    weekday = lubridate::wday(submission_date, label = TRUE,
                              week_start = 1)
  ) |>
  dplyr::count(weekday)
weekday_table
#> seven rows, Monday through Sunday, with the interview counts

weekday_table |>
  dplyr::arrange(dplyr::desc(n)) |>
  dplyr::slice(1)
#> the busiest weekday, computed from the table
weekday_table |>
  dplyr::arrange(n) |>
  dplyr::slice(1)
#> the quietest weekday, computed from the table

# ---- Takeaways -----------------------------------------------
# Text in, dates out: almost every "date" column in the wild is
# text until you parse it. Parse early, check for surprise NAs,
# and never trust a weekday summary you cannot reproduce from a
# labeled table. Lab-04 continues with this same file.
