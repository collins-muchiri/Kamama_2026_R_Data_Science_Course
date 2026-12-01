# Lab 04 - Clean the survey (flagship lab)

Supports Module 14 (data cleaning: missing values, duplicates, type
coercion). This is the flagship lab: everything from Modules 01-13 shows up
here in one realistic pipeline. Estimated time: 90-120 minutes.

## The story

The Binti Rising programme runs flood early-warning and anticipatory-action
surveys in five Kenyan counties. The KoboToolbox export in
`data/binti-rising/kobo-household-survey_synthetic_2026.csv` arrived "ready",
the way real exports do: three submissions were uploaded twice, one column
stores zero as -0.0, the cash amounts carry comma thousands separators, and a
skip-logic question left a trail of blanks that must NOT be read as zeros.
Your job is to turn this file into a table you would be willing to stake an
analysis on - and to prove it with checks, not hope.

## What you will practice

- Removing duplicates with an explicit rule and verifying the result
- Parsing text dates with `lubridate::ymd()`
- Recoding -0.0 artifacts with `pmax(girls_enrolled, 0, na.rm = TRUE)`
- Cleaning comma-separated numbers while preserving genuine NAs
- Respecting skip logic: keeping the `lead_time_hours` blanks as NA
- Converting yes/no columns to logical with `dplyr::across()`
- Writing a `stopifnot()` validation block and a computed audit table
- Saving the result with `saveRDS()` so downstream work gets identical types

## The data

Read the raw export with `readr::read_csv()`. The column dictionary in
`data/binti-rising/README.md` describes every column and its quirks. Facts
you can rely on: exactly 3 submission ids appear twice (BR-0100, BR-0125,
BR-0251); `girls_enrolled` holds values 0-5 with 8 missing entries and some
-0.0 artifacts; `lead_time_hours` is blank exactly when
`early_warning_received` is "no"; `cash_amount_kes` is blank when
`early_action_cash_received` is "no"; the outcome column is
`school_disrupted`.

## Tasks

1. **Read and standardize.** Read the CSV and run `janitor::clean_names()`.
   The headers are already snake_case, so `clean_names()` is a no-op here -
   but it belongs at the top of every pipeline you will ever write.
2. **Duplicates.** Count duplicated submission ids with
   `sum(duplicated(...))`, print the duplicated rows, remove them with
   `dplyr::distinct(submission_id, .keep_all = TRUE)`, and re-check that the
   count is now zero.
3. **Dates.** Parse `submission_date` with `lubridate::ymd()` and confirm the
   class is Date with no parse failures.
4. **The -0.0 artifact.** Recode `girls_enrolled` with
   `pmax(girls_enrolled, 0, na.rm = TRUE)`. First note in a comment why
   comparisons such as `girls_enrolled < 0` can never flag this artifact.
   Afterwards confirm that no value is below 0, none exceeds 5, and the 8
   missing entries are still missing.
5. **Cash amounts.** `cash_amount_kes` mixes "5,139"-style text with plain
   numbers, and a blank means the household did not receive cash. Strip the
   commas with `stringr::str_remove_all()` and coerce with `as.numeric()`,
   so blanks become NA on their own.
6. **Skip logic.** Group by `early_warning_received` and summarize the
   missing count of `lead_time_hours`: the blanks must sit exactly with the
   "no" households. Write a comment explaining why imputing 0 would be a
   lie - zero hours would mean "warned, with no time to act".
7. **Logical columns.** Convert `early_warning_received`,
   `early_action_cash_received`, `school_materials_lost`, and
   `school_disrupted` from "yes"/"no" text to TRUE/FALSE with one
   `dplyr::across()` call, and convert `county` to factor.
8. **Validate.** Write one `stopifnot()` block with named checks that fails
   loudly if any rule above is broken: unique ids, parsed dates inside 2026,
   `girls_enrolled` within 0-5, the skip-logic pattern, county with exactly
   5 levels, plausible ranges, and the logical classes.
9. **Audit.** Build a computed audit table - one row per column, with class,
   missing count, and distinct non-missing count (`purrr::map_chr()` and
   `purrr::map_int()` help) - printed sorted by missing count.
10. **Save.** `dir.create("outputs", showWarnings = FALSE)`, then
    `saveRDS()` the cleaned table to `outputs/binti_survey_clean.rds`. Read
    it back with `readRDS()` and confirm `identical()` to the in-memory
    table.

## Hints

- Module 14 walks this same pipeline in the same order; keep its script open
  beside the lab and compare line by line.
- `dplyr::distinct(submission_id, .keep_all = TRUE)` keeps the first
  occurrence of each id and drops the rest - state that rule in a comment
  before you run it.
- `stopifnot("name" = condition, ...)` accepts named checks, and each name
  becomes the error message when the check fails.
- `readr::parse_number()` is a one-call alternative to the
  strip-then-coerce route; try both, keep one, and note why.

## Starter and solution

Work through the numbered `# TODO` markers in `starter.R` top to bottom.
Open `solution.R` only after you have attempted the step, and compare with
the `#>` comments, which show the expected printed output.

## Expected output

- A cleaned table with zero duplicated submission ids - verify with
  `sum(duplicated(survey$submission_id))`; the printed count must be 0.
- A Date column with zero NAs and every date inside 2026.
- `girls_enrolled` with no value below 0 or above 5 and its 8 missing
  entries preserved; the audit table reports them.
- `lead_time_hours` missing exactly where `early_warning_received` is FALSE
  and present everywhere it is TRUE.
- `cash_amount_kes` numeric, with NA for every non-receiver and no negative
  amounts.
- A `stopifnot()` block that passes silently, an audit table with one row
  per column sorted by missing count, and a saved RDS that reads back
  `identical()` to the in-memory table. Three rows were removed along the
  way, so the cleaned table has three fewer rows than the raw export
  (compare the two `nrow()` calls).

## Self-check questions

1. Why is `dplyr::distinct(submission_id, .keep_all = TRUE)` safer than
   deleting rows by hand-picked row numbers?
2. `pmax(girls_enrolled, 0, na.rm = TRUE)` meets three kinds of values: a
   genuine 0, a -0.0 artifact, and NA. What does it return for each?
3. Why must the `lead_time_hours` blanks stay NA instead of becoming 0?
4. Why does `saveRDS()` preserve column types that a CSV round trip would
   destroy?
