# Module 12 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Peek before you load (Easy)

Use the starter path below for all three tasks.

1. Print the first three raw lines of the survey with `readLines(binti_path, n = 3)`.
2. Extract the header line (`readLines(binti_path, n = 1)`) and count its fields with `strsplit(header_line, ",")[[1]]` and `length()`. How many are there?
3. In one sentence: why peek instead of loading straight away?

```r
binti_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
```

## Exercise 2 - Base versus readr (Easy)

1. Read the survey with `read.csv(binti_path)` into `binti_base`, and with `read_csv(binti_path, show_col_types = FALSE, progress = FALSE)` into `binti_readr`.
2. Compare `class(binti_base)` and `class(binti_readr)`.
3. Confirm both have the same number of columns with `ncol()`.

## Exercise 3 - Only the columns you need (Medium)

1. Read the full survey into `binti_full` with `read_csv(..., show_col_types = FALSE, progress = FALSE)`.
2. Read it again into `binti_small` with `col_select = c(submission_id, respondent_age, cash_amount_kes)`.
3. Check `names(binti_small)` and that `nrow(binti_small) == nrow(binti_full)`.

## Exercise 4 - Skip the preamble (Medium)

1. Run the starter code below to create a file with two preamble lines.
2. Read it with `skip = 2` and confirm the result has 3 rows and the correct column names.
3. Bonus: read it again with `comment = "#"` instead of `skip`, and confirm the column names match.

```r
preamble_path <- file.path("outputs", "team-notes_preamble_demo_2026.csv")
writeLines(
  c(
    "# Prepared by the Binti Rising field team",
    "# Synthetic course data - not for distribution",
    "submission_id,county,household_size",
    "BR-9501,Kisumu,6",
    "BR-9502,Mombasa,4",
    "BR-9503,Nakuru,5"
  ),
  preamble_path
)
```

## Exercise 5 - Missing value sentinels (Medium)

1. Run the starter code below.
2. Read the file with DEFAULT na strings and check `class()` of `displacement_days`. Which single token poisoned the column?
3. Read it again with `na = c("", "NA", "-")` and report `is.na()` for both numeric columns.

```r
sentinel_path <- file.path("outputs", "displacement-report-na_demo_2026.csv")
writeLines(
  c(
    "submission_id,displacement_days,asset_loss_kes",
    "BR-9301,3,12000",
    "BR-9302,-,8500",
    "BR-9303,NA,",
    "BR-9304,5,7000"
  ),
  sentinel_path
)
```

## Exercise 6 - Catch a parse problem (Medium)

1. Run the starter code below.
2. Read the file with an explicit `col_types = cols(submission_id = col_character(), cash_amount_kes = col_double())` and observe the warning.
3. Call `problems()` and report which row and column failed.
4. Confirm the failed value arrived as `NA` with `is.na()`.

```r
bad_path <- file.path("outputs", "cash-report-bad_demo_2026.csv")
writeLines(
  c(
    "submission_id,cash_amount_kes",
    "BR-9401,45000",
    "BR-9402,not recorded",
    "BR-9403,61000"
  ),
  bad_path
)
```

## Exercise 7 - Excel and JSON, both directions (Hard)

1. Create two slices: `africa_2007 <- gapminder |> filter(year == 2007, continent == "Africa")` and the same for `Europe` into `europe_2007`.
2. Write both to ONE workbook at `outputs/continents-2007_gapminder_2026.xlsx` using `write_xlsx()` with a named list.
3. Read the `europe_2007` sheet back with `read_excel(xlsx_path, sheet = "europe_2007")` and confirm `identical(names(europe_back), names(europe_2007))`.
4. Convert `africa_2007` to JSON with `toJSON(africa_2007, dataframe = "rows")`, read it back with `fromJSON(..., simplifyDataFrame = FALSE)`, extract the first country's name from the list form, and confirm it equals `africa_2007$country[1]`.
5. In one sentence: what does `simplifyDataFrame = FALSE` change about the return value?
