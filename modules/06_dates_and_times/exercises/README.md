# Module 06 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Parse the field notes (Easy)

```r
logged_dates <- c("2026-10-15", "15/10/2026", "Oct 15, 2026", "15-10-2026")
```

1. Parse each element with the lubridate parser that matches its written order, and store the results in `parsed_dates`.
2. Print `parsed_dates` and confirm all four elements hold the same underlying date.
3. Parse `"2026-10-15 09:30"` with `ymd_hm()` and print its class.
4. Run `ymd("15/10/2026")` and explain in a comment why the warning is a feature rather than a nuisance.

## Exercise 2 - Madaraka Day, dissected (Easy)

Madaraka Day falls on 1 June every year.

1. Store `madaraka <- ymd("2026-06-01")`.
2. Print `year()`, `month()` both with and without `label = TRUE`, `day()`, `mday()`, and `wday()` with `label = TRUE`.
3. Use `format()` to produce the string `"Monday, 01 June 2026"`.
4. Use `format()` with `%j` to get the day of the year.

## Exercise 3 - Durations versus periods (Easy)

1. Store `leave_start <- ymd("2026-12-23")`, then print `leave_start + days(9)` and `leave_start + ddays(9)`. Explain in a comment why the two agree in Kenya.
2. Print `days(9)` and `ddays(9)` themselves, and write one sentence on the difference between a period and a duration.
3. Check `leap_year()` for 2026, 2024, and 2100, and comment on the rule for century years.

## Exercise 4 - Give airquality a calendar (Medium)

1. Build `date <- make_date(1973, Month, Day)` on the built-in `airquality` data and confirm it has 153 rows.
2. Confirm the date range runs from `1973-05-01` to `1973-09-30` and that `Ozone` has 37 missing values.
3. Add `month_label = month(date, label = TRUE)` and count rows per month; comment on how the counts line up with months of 31, 30, 31, 31, and 30 days.
4. Compute the mean `Temp` per `month_label` and report the hottest month by name.

## Exercise 5 - The survey timeline (Medium)

1. Load the binti survey, forcing `submission_date` to stay text:

```r
binti_survey <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  col_types = readr::cols(submission_date = readr::col_character())
)
```

2. Parse `interview_date <- ymd(submission_date)` and confirm zero parse failures.
3. Print `range()` and `n_distinct()` of `interview_date`, and comment on what each tells a field coordinator.
4. Build a sorted count of visits per weekday using `wday(..., label = TRUE)`.

## Exercise 6 - Duplicate audit (Medium)

Continuing with `binti_survey` from Exercise 5.

1. Confirm `sum(duplicated(binti_survey$submission_id))` equals 3.
2. Filter to `submission_id %in% c("BR-0100", "BR-0125", "BR-0251")`, arrange by `submission_id` and `interview_date`, and print the result.
3. Build `binti_unique` with `filter(!duplicated(submission_id))` and verify that `nrow(binti_unique)` equals `nrow(binti_survey) - 3`.

## Exercise 7 - A fieldwork report line (Hard)

Continuing with `binti_survey` and its `interview_date` column.

1. Create `field_window <- min(interview_date) %--% max(interview_date)` and print `time_length(field_window, "days")`.
2. Confirm that `time_length(field_window, "seconds") / 86400` gives the same number, and explain in a comment why the two agree exactly in East Africa.
3. Compose and print a single report string of the form: "Fieldwork ran from DD Month YYYY to DD Month YYYY across N working days.", using `format()` for the dates and `n_distinct()` for N.
4. Print `wday(..., label = TRUE)` for the first and last interview day and confirm `leap_year(2026)` is `FALSE`.
