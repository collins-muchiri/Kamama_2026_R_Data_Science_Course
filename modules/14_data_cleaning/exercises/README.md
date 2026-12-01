# Module 14 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - First look, no cleaning (Easy)

1. Run the starter code below to read the raw export.
2. Store the raw row count in `n_raw` with `nrow()` and print it.
3. Count the distinct `submission_id` values with `n_distinct()` and print it.
4. Print `class(raw_survey$cash_amount_kes)` and write a one-sentence comment on why it arrived as that class.
5. In one more sentence: what does the difference between `n_raw` and the distinct id count tell you before you clean anything?

```r
library(tidyverse)
library(janitor)

raw_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
raw_survey <- readr::read_csv(raw_path, show_col_types = FALSE, progress = FALSE)
```

## Exercise 2 - Name repair drill (Easy)

1. Run the starter code to build a small table with messy headers.
2. Apply `janitor::clean_names()` and print the new names.
3. Use `stopifnot()` to assert the names are now `submission_id`, `county_name` and `girls_enrolled`.
4. In one sentence: why is it still worth running `clean_names()` on exports whose headers already look clean?

```r
messy_names <- tibble::tibble(
  "Submission ID"  = c("BR-0001", "BR-0002"),
  "County Name"    = c("Turkana", "Kilifi"),
  "girls enrolled" = c(2, 0)
)
```

## Exercise 3 - Duplicates, properly (Medium)

1. From a fresh raw read, count each duplicated `submission_id` twice: once with `count(submission_id)` filtered to `n > 1`, and once with `filter(submission_id %in% c("BR-0100", "BR-0125", "BR-0251")) |> count(submission_id)`.
2. Remove duplicates with `distinct(submission_id, .keep_all = TRUE)`.
3. Use `stopifnot()` to assert that the cleaned table has zero duplicated ids and that exactly 3 rows were removed.
4. In one sentence: why is "keep the first occurrence" a defensible rule for re-uploaded survey forms?

## Exercise 4 - The cash column, by hand (Medium)

1. From a fresh raw read, convert `cash_amount_kes` to numeric exactly as in the lesson: `as.numeric(str_remove_all(cash_amount_kes, ","))`.
2. Store `n_blank_cash`, the number of `NA` amounts after conversion, and `n_recipients`, the number of rows with `early_action_cash_received == "yes"`.
3. Print both counts side by side in a named vector: `c(blank = n_blank_cash, recipients = n_recipients)`.
4. Compute the mean cash amount among recipients only, with `na.rm = TRUE`.
5. In one sentence: if the two counts differ, what would that discrepancy mean, and why must the blanks not be filled with `0` either way?

## Exercise 5 - Skip-logic integrity check (Medium)

1. Build the `has_warning` flag: `mutate(has_warning = early_warning_received == "yes")`.
2. Compute `sum(is.na(lead_time_hours))` among warned households only - it must be `0`.
3. Compute `sum(!is.na(lead_time_hours))` among households that were never warned - it must also be `0`.
4. Write a one-sentence finding stating that blanks in `lead_time_hours` are structural, and a second sentence on why imputing `0` hours would corrupt the average lead time.

## Exercise 6 - One-pass county audit (Hard)

1. Read the raw export and build a mini pipeline in one chain: `janitor::clean_names()`, then `distinct(submission_id, .keep_all = TRUE)`, then parse `submission_date` with `lubridate::ymd()`, coerce `cash_amount_kes` with `str_remove_all()` and `as.numeric()`, and add a `warned` logical flag with `early_warning_received == "yes"`.
2. Keep only the columns `submission_id`, `submission_date`, `county`, `early_warning_received`, `early_action_cash_received`, `cash_amount_kes` and `displacement_days`.
3. Validate with a single `stopifnot()`: unique ids, all dates in 2026, counties in the five study counties, and no negative `displacement_days`.
4. Summarize per county: `households = n()`, `share_warned = mean(early_warning_received == "yes")`, `mean_displacement_days = mean(displacement_days)`, arranged by `households` in descending order.
5. Write the summary to `outputs/county-audit_binti-rising_2026.csv` with `write_csv()` (create `outputs/` defensively first), read it back, and assert with `stopifnot()` that the read-back has the same column names and the same number of rows.
6. In one sentence: why compute every count with code instead of hardcoding it?
