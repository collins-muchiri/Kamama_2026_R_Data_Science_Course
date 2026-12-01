# Module 13 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Export and verify the Kenya series (Easy)

1. Run the starter code below to build the Kenya slice.
2. Write it to `outputs/kenya-lifeexp_gapminder_2026.csv` with `write_csv()`.
3. Confirm the header with `readLines(kenya_path, n = 1)` and read the file back into `kenya_check`.
4. Use `stopifnot()` to assert that `kenya_check` has 12 rows and exactly the same column names as `kenya`.

```r
library(dplyr)
library(readr)

source(file.path("data", "gapminder", "load_data.R"))

kenya <- gapminder |>
  filter(country == "Kenya") |>
  select(country, year, lifeExp, pop, gdpPercap)
```

## Exercise 2 - Missing values on disk (Easy)

1. Run the starter code below.
2. Export `dispatch_demo` to `outputs/dispatch-demo_notes_2026.csv` with the default `na` handling, then `readLines()` the file: where do the literal `NA` tokens appear?
3. Export it again to `outputs/dispatch-demo-notes-missing_2026.csv` with `na = "MISSING"`, and `readLines()` that file too.
4. Read the sentinel version back with `read_csv(..., na = c("", "NA", "MISSING"))` and check `is.na(dispatch_back$cash_amount_kes)`. Then try reading the same file with the default `na` strings and explain what happens to the column.

```r
dispatch_demo <- data.frame(
  county = c("Kilifi", "Machakos", NA),
  cash_amount_kes = c(9000, NA, 12000),
  note = c("M-Pesa confirmed, sent", "queued, M-Pesa down", NA)
)
```

## Exercise 3 - The RDS round trip (Medium)

1. Write the Africa-2007 slice to `outputs/africa-2007_gapminder_2026.rds` with `write_rds()`.
2. Remove `africa_2007` with `rm()` and confirm `exists("africa_2007")` is `FALSE`.
3. Restore it with `readRDS()` into `africa_2007_back` and confirm `identical(africa_2007, africa_2007_back)` is `TRUE`.
4. Add a comment of one sentence: why is RDS a poor choice for a five-year archive that partners outside the R world may need?

```r
africa_2007 <- gapminder |> filter(year == 2007, continent == "Africa")
```

## Exercise 4 - Commas inside fields (Medium)

1. Run the starter code below.
2. Export `quote_demo` to `outputs/quoting-demo_notes_2026.csv` and use `readLines()` to see which fields were wrapped in double quotes.
3. Read the file back into `quote_back` and confirm with `all.equal()` that the values survived the round trip unchanged.
4. Bonus: write the file a second time with `quote = "all"` into `outputs/quoting-demo-notes-all_2026.csv` and describe the difference in one comment.

```r
quote_demo <- data.frame(
  county = c("Nairobi", "Homa Bay"),
  village_note = c("Kibera, segment B", "Mbita point, jetty road")
)
```

## Exercise 5 - A two-sheet workbook (Medium)

1. Build `continent_summary_2007` from the 2007 gapminder rows: `group_by(continent)` then `summarize(n_countries = n(), mean_life_exp = mean(lifeExp))`.
2. Build `country_details_2007`: the 2007 rows with `select(continent, country, lifeExp, pop, gdpPercap)`.
3. Write both to ONE workbook at `outputs/continent-summary-2007_gapminder_2026.xlsx` using `write_xlsx()` with a named list (sheets `continent_summary` and `country_details`).
4. Read both sheets back with `read_excel()` and use `stopifnot()` to assert that the summary has 5 rows and both sheets have the same column names as the data frames you wrote.
5. In one sentence: why generate the workbook at runtime instead of committing the `.xlsx` to the repository?

## Exercise 6 - JSON, both directions (Medium)

1. Convert the Kenya slice from Exercise 1 to JSON with `toJSON(kenya, dataframe = "rows", pretty = TRUE)` and write it to `outputs/kenya-timeseries_gapminder_2026.json` with `writeLines()`.
2. Print the first 100 characters of the JSON string with `substr()`.
3. Read it back with `fromJSON()` into `kenya_json_back` and use `stopifnot()` to assert `identical(dim(kenya_json_back), c(12L, 5L))` and identical column names.
4. In one sentence: what does `dataframe = "rows"` change about the shape of the JSON?

## Exercise 7 - The convention-compliant pipeline (Hard)

1. Load the binti survey with `read_csv()` and build `binti_min_clean`: parse `submission_date` with `as.Date()`, then drop duplicated `submission_id`s keeping the first occurrence with `distinct(submission_id, .keep_all = TRUE)`.
2. Verify in code: `sum(duplicated(binti$submission_id))` before cleaning, and `anyDuplicated(binti_min_clean$submission_id)` after (it must be `0`).
3. Export `binti_min_clean` twice: as `outputs/binti-households-minimal-clean_binti-rising_2026.csv` and as `outputs/binti-households-minimal-clean_binti-rising_2026.rds`.
4. Read both back and use `stopifnot()` to assert that the CSV round trip has the same rows and columns, and that the RDS round trip is `identical()` to the original object.
5. In one sentence: why must the cleaned files go to `outputs/` and never be written back over the raw CSV in `data/`?
