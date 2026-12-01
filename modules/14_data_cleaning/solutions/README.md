# Module 14 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - First look, no cleaning (Easy)

```r
library(tidyverse)
library(janitor)

raw_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
raw_survey <- readr::read_csv(raw_path, show_col_types = FALSE, progress = FALSE)

n_raw <- nrow(raw_survey)
n_raw

n_distinct(raw_survey$submission_id)

class(raw_survey$cash_amount_kes)
#> [1] "character"
```

`cash_amount_kes` arrived as character because comma strings such as `"5,139"` defeat the numeric parser, so readr fell back to text. The distinct id count is smaller than `n_raw` by exactly the number of duplicated rows, which tells you duplicates exist before you have removed anything - inspection first is the habit this module builds.

## Exercise 2 - Name repair drill (Easy)

```r
messy_names <- tibble::tibble(
  "Submission ID"  = c("BR-0001", "BR-0002"),
  "County Name"    = c("Turkana", "Kilifi"),
  "girls enrolled" = c(2, 0)
)

cleaned_names <- janitor::clean_names(messy_names)
names(cleaned_names)
#> [1] "submission_id"  "county_name"    "girls_enrolled"

stopifnot(
  identical(names(cleaned_names), c("submission_id", "county_name", "girls_enrolled"))
)
```

`clean_names()` converts every header to snake_case, so names are safe to type and consistent across exports. It is still worth running on already-clean headers because it is a no-op there, and the one-line habit means you never meet a space-containing column name mid-pipeline.

## Exercise 3 - Duplicates, properly (Medium)

```r
raw_survey <- readr::read_csv(raw_path, show_col_types = FALSE, progress = FALSE)

raw_survey |>
  dplyr::count(submission_id) |>
  dplyr::filter(n > 1)
#> three rows, one per duplicated id, each counted twice

raw_survey |>
  dplyr::filter(submission_id %in% c("BR-0100", "BR-0125", "BR-0251")) |>
  dplyr::count(submission_id)
#> n = 2 for each of the three ids

survey_deduped <- raw_survey |>
  dplyr::distinct(submission_id, .keep_all = TRUE)

stopifnot(
  sum(duplicated(survey_deduped$submission_id)) == 0,
  nrow(raw_survey) - nrow(survey_deduped) == 3
)
```

Each of the three ids appears exactly twice, so removing the second occurrence removes exactly 3 rows. Keeping the first occurrence is defensible because a re-upload normally follows the original: the second copy is the retry, and the first is the submission the platform recorded when the form actually arrived.

## Exercise 4 - The cash column, by hand (Medium)

```r
raw_survey <- readr::read_csv(raw_path, show_col_types = FALSE, progress = FALSE)

survey_cash <- raw_survey |>
  dplyr::mutate(
    cash_amount_kes = as.numeric(stringr::str_remove_all(cash_amount_kes, ","))
  )

n_blank_cash <- sum(is.na(survey_cash$cash_amount_kes))
n_recipients <- sum(raw_survey$early_action_cash_received == "yes")

c(blank = n_blank_cash, recipients = n_recipients)

mean(survey_cash$cash_amount_kes[survey_cash$early_action_cash_received == "yes"],
     na.rm = TRUE)
```

If the two counts match, every cash recipient has a recorded amount; if they differ, either a recipient has no amount or an amount exists without a recipient flag, and both cases deserve investigation before any summary is trusted. The blanks must not be filled with `0` because a blank means no transfer was made, while `0` would claim a recorded transfer of zero shillings - imputing it would invent data and pull the mean toward zero.

## Exercise 5 - Skip-logic integrity check (Medium)

```r
survey <- raw_survey |>
  dplyr::mutate(has_warning = early_warning_received == "yes")

sum(is.na(survey$lead_time_hours[survey$has_warning]))
#> [1] 0

sum(!is.na(survey$lead_time_hours[!survey$has_warning]))
#> [1] 0
```

A correct finding reads: blanks in `lead_time_hours` are structural, because the survey form never asked the question of unwarned households, so the value is unknown rather than zero. Imputing `0` hours would fabricate a lead time that never happened and drag every lead-time average toward zero; the honest summary filters to warned households first.

## Exercise 6 - One-pass county audit (Hard)

```r
library(tidyverse)
library(janitor)

raw_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")

counties_expected <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")

county_audit <- readr::read_csv(raw_path, show_col_types = FALSE, progress = FALSE) |>
  janitor::clean_names() |>
  dplyr::distinct(submission_id, .keep_all = TRUE) |>
  dplyr::mutate(
    submission_date = lubridate::ymd(submission_date),
    cash_amount_kes = as.numeric(stringr::str_remove_all(cash_amount_kes, ",")),
    warned          = early_warning_received == "yes"
  ) |>
  dplyr::select(
    submission_id, submission_date, county,
    early_warning_received, early_action_cash_received,
    cash_amount_kes, displacement_days
  )

stopifnot(
  sum(duplicated(county_audit$submission_id)) == 0,
  all(lubridate::year(county_audit$submission_date) == 2026),
  all(county_audit$county %in% counties_expected),
  all(county_audit$displacement_days >= 0)
)

county_profile <- county_audit |>
  dplyr::group_by(county) |>
  dplyr::summarise(
    households             = dplyr::n(),
    share_warned           = mean(early_warning_received == "yes"),
    mean_displacement_days = mean(displacement_days),
    .groups = "drop"
  ) |>
  dplyr::arrange(dplyr::desc(households))

county_profile

dir.create(file.path("outputs"), showWarnings = FALSE, recursive = TRUE)
audit_path <- file.path("outputs", "county-audit_binti-rising_2026.csv")
write_csv(county_profile, audit_path)

audit_back <- read_csv(audit_path, show_col_types = FALSE, progress = FALSE)
stopifnot(
  identical(names(audit_back), names(county_profile)),
  nrow(audit_back) == nrow(county_profile)
)
```

The chain performs the same cleaning decisions as the lesson in a single pipeline, then proves them with one `stopifnot()` before any summary is computed. Every count is computed from the file rather than hardcoded, so if the export is ever replaced with a new vintage, the whole audit re-computes instead of silently asserting stale numbers.

## Where to go next

Tick Module 14 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 15.
