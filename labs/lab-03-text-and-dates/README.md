# Lab 03 - Text and dates

Supports Module 04 (strings and text basics) and Module 06 (dates and times).
Estimated time: 60-75 minutes.

## The story

Two small jobs from a county health office land on your desk. First, a list
of county names typed by hand arrives with stray spaces and inconsistent
capitalization, and a column of phone numbers must be standardized to the
+254 format before an SMS campaign. Second, the Binti Rising household survey
records interview dates as plain text, and you need to summarize when the
interviews actually happened.

## What you will practice

- `str_trim()` and `str_to_title()` for tidying text (with `str_squish()` as
  the one-call alternative)
- Anchored regular expressions with `str_replace()`, validated with
  `str_detect()` and `str_length()`
- Parsing text dates with `lubridate::ymd()`
- `min()`, `max()`, `month(label = TRUE)`, and `wday(label = TRUE)` to
  describe a date window

## The data

The survey file is
`data/binti-rising/kobo-household-survey_synthetic_2026.csv`, read with
`readr::read_csv()`. The `submission_date` column arrives as text in
YYYY-MM-DD form and spans October-November 2026. This lab only parses and
summarizes dates: the value-level quirks (duplicated ids, comma numbers,
-0.0 artifacts) belong to lab-04, so do not clean them here.

## Tasks

1. **County names.** Start from the raw vector given in starter.R. Trim the
   stray whitespace, convert every entry to title case, and print the result.
   Use `str_subset()` to keep only the counties that start with "K", and
   `str_length()` to show how long each cleaned name is.
2. **Phone numbers.** Normalize each number to +254 followed by the 9-digit
   subscriber number: trim, remove all internal spaces, then replace a
   leading 0 with +254 using an anchored pattern. Validate twice: every
   cleaned number must match the pattern `^\\+254\\d{9}$` via `str_detect()`,
   and every cleaned number must be 13 characters long via `str_length()`.
3. **Read the survey.** Read the CSV and check `class(binti$submission_date)`.
   It is character. Count the distinct text values with `n_distinct()` - you
   will reuse this count after parsing.
4. **Parse the dates.** Convert `submission_date` with `lubridate::ymd()`.
   Confirm the class is now Date, that parsing introduced no NA values
   (`sum(is.na(...))`), and that `n_distinct()` is unchanged.
5. **Summarize the window.** Print `min()`, `max()`, and the span in days
   (`as.numeric(max - min)`). Tabulate the month with
   `month(label = TRUE)` and the weekday with
   `wday(label = TRUE, week_start = 1)`. Name the busiest and the quietest
   weekday in a comment, read from your own table - do not hardcode an
   answer.

## Hints

- Module 04 covers `str_trim()`, `str_replace()`, `str_detect()`, and
  anchors; the `^` anchor is the whole point of task 2.
- Module 06 covers `ymd()`, `wday()`, and `month()`; `week_start = 1` makes
  Monday the first day, which is how a Kenyan office reads a week.
- If `ymd()` returns NAs, the format is not YYYY-MM-DD; that would be a
  signal to inspect the raw text, not to force a different parser blindly.

## Starter and solution

Work through the numbered `# TODO` markers in `starter.R` top to bottom.
Open `solution.R` only after you have attempted the step, and compare with
the `#>` comments, which show the expected printed output.

## Expected output

- A cleaned county vector in consistent title case with no leading or
  trailing spaces; the "starts with K" subset and the name lengths derive
  from it.
- A phone vector where every element matches the +254 pattern and has
  exactly 13 characters; the `str_detect()` check returns `TRUE` for every
  element.
- A parsed Date column: class Date, zero NAs introduced by parsing, and the
  same number of distinct values as before parsing.
- A window summary showing the first and last interview dates and the span
  in days, a month table covering October and November 2026, and a weekday
  table over seven labeled days starting with Monday.

## Self-check questions

1. What does the `^` anchor do in `str_replace(numbers, "^0", "+254")`, and
   how would the pattern behave differently without it?
2. `ymd()` needs no format argument for these dates. What would you use
   instead if the dates arrived as "14/10/2026"?
3. What does `wday(label = TRUE, week_start = 1)` return that a plain number
   does not, and why does `week_start = 1` matter in a Kenyan office?
4. Why is a Date column better than text for computing a window span?
