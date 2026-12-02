# Module 14 - Data cleaning: missing values, duplicates, type coercion

**Estimated time:** 3-6 hours
**Prerequisites:** Module 13 (Exporting data)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Read a raw survey export with `readr::read_csv()` and inspect every column's type before changing anything.
2. Standardize column names with `janitor::clean_names()` and verify what it changed (or did not change).
3. Detect duplicate submissions, inspect them, and remove them with an explicit keep-first rule.
4. Parse text dates with `lubridate::ymd()` and repair impossible values such as the "-0.0" artifact.
5. Coerce a mixed text-and-number column to numeric, and explain why a blank (NA) and a zero are two different claims about the world.
6. Recognize skip logic as valid missingness, and decide with justification when missing values should be left as NA rather than imputed.
7. Validate a cleaned table with `stopifnot()`, produce a computed audit table, and save the result with `saveRDS()`.

## 1. Cleaning is where analysis really starts

Raw data from field collection almost never arrives ready to analyze. Survey platforms export repeated submissions when enumerators resend a form over a slow connection, numeric columns arrive as text because of thousand separators, dates arrive as text, and blanks appear in cells for reasons that are not errors at all. Cleaning is the work of turning that export into a table you can trust, and doing it in a script rather than by hand.

The rule that governs this whole module: every cleaning decision must be written as code, in order, so that the entire pipeline can be re-run from the raw file at any time. Hand-editing a CSV in a spreadsheet feels faster but destroys the audit trail; a script is documentation and action at the same time. You will clean the binti-rising household survey export end to end, and the habits here apply to any KoBo-style export you meet in Kenyan research and NGO work.

## 2. Meet the binti-rising survey export

The binti-rising survey is a synthetic household export created for this course. It mimics a real KoBoToolbox download: 15 columns about early warnings, cash assistance and school disruption, collected across five study counties (Tana River, Turkana, Kilifi, Samburu and Garissa). Read it exactly as the platform would give it to you:

```r
library(tidyverse)
library(janitor)

raw_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
survey_raw <- readr::read_csv(raw_path)
#> readr prints the column specification it guessed: cash_amount_kes
#> arrives as character because comma strings such as "5,139" defeat the
#> numeric parser, and empty cells arrive as NA

glimpse(survey_raw)
#> 15 columns: submission_id, submission_date, county, respondent_age,
#> respondent_gender, household_size, girls_enrolled, early_warning_received,
#> lead_time_hours, early_action_cash_received, cash_amount_kes,
#> displacement_days, asset_loss_kes, school_materials_lost, school_disrupted
```

Two things in that first read deserve attention. First, `readr` guessed the type of every column and told you; the guessed type of `cash_amount_kes` is `character` because a few cells hold comma strings such as `"5,139"` alongside plain numbers. Second, blank cells already became `NA`, which is readr's documented behavior. Both facts drive decisions later in the pipeline.

## 3. Standardize names with janitor::clean_names()

`janitor::clean_names()` converts every column name to snake_case, strips spaces and punctuation, and makes names safe to type. These headers are already clean, and that is exactly why running it is still the standard first move: on the day you receive an export with `Submission ID` or `Girls Enrolled` headers, the same line saves you, and it never damages a clean file:

```r
survey <- survey_raw |> janitor::clean_names()

identical(names(survey), names(survey_raw))
#> [1] TRUE   (already snake_case; clean_names() is safe to run on every import)
```

## 4. Duplicate submissions: count, inspect, remove

Field exports can contain the same submission twice: an enumerator re-submits a form after a timeout, or a device syncs twice. Never assume a count of duplicates; verify it in code, look at the offending rows, and then remove them with a stated rule. The rule in this course is keep the first occurrence, because the second copy is normally the re-upload:

```r
sum(duplicated(survey$submission_id))
#> [1] 3   (exactly three ids appear twice: BR-0100, BR-0125 and BR-0251)

survey |> filter(duplicated(submission_id)) |> pull(submission_id)
#> the second occurrence of each duplicated id, in row order

survey <- survey |> dplyr::distinct(submission_id, .keep_all = TRUE)

sum(duplicated(survey$submission_id))
#> [1] 0

nrow(survey_raw) - nrow(survey)
#> [1] 3   (one row removed per duplicated id)
```

`.keep_all = TRUE` keeps every column of the first occurrence instead of reducing the table to ids. Note what this section did that a spreadsheet delete would not: it counted first, showed its evidence, and left a one-line record of the rule.

## 5. Parse dates and repair impossible values

`submission_date` arrives as text. Parse it once, early, so every later calculation treats it as a real date:

```r
survey <- survey |>
  dplyr::mutate(submission_date = lubridate::ymd(submission_date))

class(survey$submission_date)
#> [1] "Date"

unique(lubridate::year(survey$submission_date))
#> [1] 2026   (the export covers October and November 2026)
```

Next, `girls_enrolled`. An export like this can store zero as `-0.0`, an artifact of the export process rather than a real negative enrollment. Numerically `-0.0 == 0` is `TRUE`, so comparisons such as `girls_enrolled < 0` never flag it, which is precisely why you clamp the column instead of filtering it. The course pipeline prescribes `pmax(girls_enrolled, 0, na.rm = TRUE)`:

```r
blank_enrolled <- is.na(survey$girls_enrolled)   # remember the true blanks

survey <- survey |>
  dplyr::mutate(girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE))

sum(survey$girls_enrolled < 0, na.rm = TRUE)
#> [1] 0

sum(is.na(survey$girls_enrolled))
#> [1] 0   (side effect: pmax(..., na.rm = TRUE) swallowed the blanks too)
```

That last line is a genuine lesson in itself. With `na.rm = TRUE`, `pmax()` drops `NA` from each comparison before taking the maximum, so a blank falls back to the other argument, `0`. An unknown count must not silently become an invented zero, so restore the blanks you remembered:

```r
survey <- survey |>
  dplyr::mutate(girls_enrolled = replace(girls_enrolled, blank_enrolled, NA_real_))

identical(is.na(survey$girls_enrolled), blank_enrolled)
#> [1] TRUE   (blanks are blanks again; the "-0.0" entries are now 0)
```

A compact alternative that never touches `NA` in the first place relies on `if_else()` returning `NA` wherever the condition itself is `NA`: `mutate(girls_enrolled = if_else(girls_enrolled == 0, 0, girls_enrolled))`. Whichever form you use, say in a comment which values it deliberately leaves alone.

## 6. cash_amount_kes: from text to number, and NA versus 0

The cash column mixes comma strings such as `"5,139"` with plain numbers, so it arrived as character. Strip the commas, then convert:

```r
survey <- survey |>
  dplyr::mutate(
    cash_amount_kes = as.numeric(stringr::str_remove_all(cash_amount_kes, ","))
  )

class(survey$cash_amount_kes)
#> [1] "numeric"
```

The blanks matter more than the commas. A blank cell means the household did not receive early-action cash, and `as.numeric("")` becomes `NA`, which is the truthful landing place. A `0` would be a different claim: a recorded transfer of zero shillings. Imputing `0` into those blanks would invent transfers that never happened and drag every average downward, so the blanks stay `NA`, and every summary states which group it describes:

```r
sum(!is.na(survey$cash_amount_kes))
#> the number of recorded cash amounts (computed, never hardcoded)

mean(survey$cash_amount_kes, na.rm = TRUE)
#> the mean over recorded amounts only, with the NA count reported
#> alongside it in any write-up
```

## 7. Skip logic: when a blank is the correct answer

The survey form asked `lead_time_hours` only of households that received an early warning, so the export has a blank lead time exactly where `early_warning_received` is `"no"`. That blank is structural: the question was never asked. It is valid missingness, not a data-entry failure, and it must never be imputed as `0`, because a household with no warning did not wait "0 hours" - it had no lead time at all:

```r
survey <- survey |>
  dplyr::mutate(has_warning = early_warning_received == "yes")

sum(is.na(survey$lead_time_hours[survey$has_warning]))
#> [1] 0   (every warned household answered the lead-time question)

sum(is.na(survey$lead_time_hours[!survey$has_warning]))
#> equals the number of households that were never warned, exactly as
#> the skip logic predicts
```

The honest summary of lead time filters to warned households first, which the `has_warning` column makes a one-liner. When you report it, name the group: "average lead time among warned households".

## 8. Yes/no columns and the asset_loss_kes decision

Four columns record yes/no answers. Convert them to logical with a comparison, which makes shares and counts one call away. `respondent_gender` is `female`/`male`, not a yes/no answer, so it stays a plain character column:

```r
survey <- survey |>
  dplyr::mutate(
    early_warning_received     = early_warning_received == "yes",
    early_action_cash_received = early_action_cash_received == "yes",
    school_materials_lost      = school_materials_lost == "yes",
    school_disrupted           = school_disrupted == "yes"
  )

identical(survey$has_warning, survey$early_warning_received)
#> [1] TRUE   (the derived flag and the converted column agree)

mean(survey$early_action_cash_received)
#> the share of households that received cash
```

Finally, `asset_loss_kes` has a number of blanks. Show the count in code, then make a decision you can defend:

```r
sum(is.na(survey$asset_loss_kes))
#> the number of households with no recorded asset loss (computed here,
#> never hardcoded)
```

This course leaves those blanks as `NA`, and the justification matters more than the choice. Unlike `lead_time_hours` there is no documented skip rule, so "confirmed no loss" cannot be distinguished from "never recorded". Imputing a single value such as the mean would fabricate precision, shrink real variation in a strongly right-skewed column, and silently change every downstream average. Dropping the rows would bias the sample if missingness is not random. Leaving them as `NA` keeps the uncertainty honest: every later summary uses `na.rm = TRUE` and reports the missing count alongside the result.

## 9. Validate, audit, and save

A cleaning script should end by proving its own claims. `stopifnot()` runs silent while every condition holds and stops with an error naming the failed condition the moment one fails. Naming the conditions turns the error message into documentation. Note that if `displacement_days` ever contained `NA`, `all()` would return `NA` and `stopifnot()` would reject it too - fail-safe behavior:

```r
counties_expected <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")

stopifnot(
  "submission ids are unique" = sum(duplicated(survey$submission_id)) == 0,
  "submission dates fall in 2026" = all(lubridate::year(survey$submission_date) == 2026),
  "counties are the five study counties" = all(survey$county %in% counties_expected),
  "displacement days are never negative" = all(survey$displacement_days >= 0)
)
#> no output: every check passed
```

Then compute an audit table - rows before and after, the duplicate count, cash recipients, and missing values per column. Everything is computed from the table, never hardcoded, so the audit stays correct if the export changes:

```r
audit_metrics <- tibble::tribble(
  ~metric,                         ~value,
  "rows_read_from_csv",            nrow(survey_raw),
  "rows_in_cleaned_table",         nrow(survey),
  "duplicate_rows_removed",        nrow(survey_raw) - nrow(survey),
  "households_with_early_warning", sum(survey$early_warning_received),
  "households_receiving_cash",     sum(survey$early_action_cash_received)
)
audit_metrics

audit_missing <- tibble::tibble(
  column    = names(survey),
  n_missing = colSums(is.na(survey))
)
audit_missing |> dplyr::arrange(dplyr::desc(n_missing))
#> one row per column; blanks concentrate in respondent_age,
#> girls_enrolled, lead_time_hours, cash_amount_kes and asset_loss_kes
```

Last, save the cleaned table as RDS. Module 13 established why: RDS is a lossless round trip, so the column types you just fought for survive the save:

```r
dir.create(file.path("outputs"), showWarnings = FALSE, recursive = TRUE)
saveRDS(survey, file.path("outputs", "binti-rising_cleaned.rds"))

binti_check <- readRDS(file.path("outputs", "binti-rising_cleaned.rds"))
nrow(binti_check) == nrow(survey)
#> [1] TRUE
```

## Key Takeaways

- Clean in code, in a fixed order: inspect, standardize names, remove duplicates, parse types, resolve missingness, validate, audit, save.
- A blank can be unknown, not applicable, or structurally skipped by survey logic; each case deserves a different treatment, decided explicitly.
- `NA` and `0` are different claims. Imputing `0` into blanks fabricates data; the honest pipeline keeps blanks as `NA` and reports them.
- `pmax(x, 0, na.rm = TRUE)` clamps negatives but also converts `NA` to the other argument; remember the side effect and restore genuine blanks deliberately.
- `stopifnot()` turns your assumptions into automatic checks that fail loudly and name the broken condition.
- Save cleaned tables with `saveRDS()` into `outputs/`: the round trip is lossless, so your types survive.

## Checklist before Module 15

- [ ] I ran `14_cleaning.R` top to bottom and `outputs/binti-rising_cleaned.rds` exists.
- [ ] I can explain why `lead_time_hours` blanks are valid missingness and why they are never imputed as `0`.
- [ ] I can explain the difference between a blank `cash_amount_kes` and a `cash_amount_kes` of `0`.
- [ ] I can detect and remove duplicates with `sum(duplicated())` and `distinct(.keep_all = TRUE)`, keeping the first occurrence.
- [ ] My cleaning pipeline ends with named `stopifnot()` checks and a computed audit table.

**Next:** Module 15 - Data reshaping: tidyr pivots and joins, where tidy tables are widened and lengthened, and lookup tables are combined with joins.

## Free YouTube video and hands-on practice

Open the [free Module 14 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-14-data-cleaning). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
