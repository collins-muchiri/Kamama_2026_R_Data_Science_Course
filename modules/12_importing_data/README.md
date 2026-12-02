# Module 12 - Importing data: CSV, Excel, JSON

**Estimated time:** 4 hours
**Prerequisites:** Module 11 (Working with files and paths)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Peek at any new file with `readLines()` before loading it, and explain why peeking prevents surprises.
2. Choose knowingly between base `read.csv()` and `readr::read_csv()`, and describe what each returns.
3. Control type guessing with an explicit `col_types = cols(...)` specification.
4. Tame messy files with `col_select`, `skip`, `na` strings, and `read_delim()`.
5. Diagnose failed parses with `readr::problems()` instead of guessing.
6. Import Excel files with `readxl::read_excel()` and explain why a temporary `writexl` export means no binary file needs to be committed.
7. Convert between JSON and R with `jsonlite`, and load the binti survey with a full explicit column specification.

## 1. The course datasets, and peeking before you load

The course keeps raw data in `data/`. Scripts read from it; nothing in this module ever writes into it. The gapminder table arrives through the course's own loader, and the binti household survey is a plain CSV.

```r
source(file.path("data", "gapminder", "load_data.R"))

dim(gapminder)
#> [1] 1704    6

names(gapminder)
#> [1] "country"   "continent" "year"      "lifeExp"   "pop"       "gdpPercap"

binti_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
```

Before loading anything, **peek** at it: `readLines()` shows raw lines with no parsing at all, so you see exactly what the parser will see.

```r
readLines(binti_path, n = 3)
#> line 1 is the header: submission_id,submission_date,county,...
#> lines 2-3 are the first data rows, printed exactly as stored
```

Peeking catches wrong delimiters, preamble rows, and encoding surprises before they become parse problems.

## 2. Base read.csv versus readr::read_csv

Both functions read CSVs, but their defaults differ in ways that matter for real work.

```r
binti_base <- read.csv(binti_path)
class(binti_base)
#> [1] "data.frame"

binti_guess <- read_csv(binti_path, show_col_types = FALSE, progress = FALSE)
class(binti_guess)
#> [1] "tbl_df" "tbl" "data.frame"
```

`read_csv()` returns a **tibble**: printing is compact, and subsetting never collapses to a vector by accident. It also reports the column types it guessed (silence that report with `show_col_types = FALSE`) and shows a progress bar for slow, large reads (turn it off with `progress = FALSE`). To see exactly what readr guessed, inspect the stored specification:

```r
spec(binti_guess)
#> cols(
#>   submission_id = col_character(),
#>   ...           (one entry per column)
#> )
```

Base `read.csv()` is fine in a pinch, but readr's explicit, consistent behavior is the better habit for pipelines.

## 3. Type guessing and explicit col_types

readr guesses each column's type from its first rows (1000 by default). Guessing is convenient and occasionally wrong: IDs like `"0012"` become numbers, dates stay text, `yes`/`no` stays character. For columns you care about, state the type yourself:

```r
binti_typed <- read_csv(
  binti_path,
  col_types = cols(
    submission_id = col_character(),
    submission_date = col_date(format = "%Y-%m-%d"),
    county = col_character(),
    respondent_age = col_double(),
    cash_amount_kes = col_double(),
    .default = col_character()
  ),
  na = c("", "NA", "n/a"),
  progress = FALSE
)

class(binti_typed$submission_date)
#> [1] "Date"
```

The module script lists all fifteen columns explicitly; `.default` handles the rest so the call stays readable. Because you declared `submission_date` as a date with format `%Y-%m-%d`, it arrives as a proper `Date`, ready for time arithmetic.

## 4. col_select, skip, and read_delim

`col_select` loads only the columns you need - cheaper memory and faster on wide files:

```r
binti_small <- read_csv(
  binti_path,
  col_select = c(submission_id, county, cash_amount_kes),
  show_col_types = FALSE,
  progress = FALSE
)
names(binti_small)
#> [1] "submission_id"   "county"          "cash_amount_kes"
```

Some files carry preamble lines (titles, source notes) before the real header. Build a small example in `outputs/` and skip past them:

```r
preamble_path <- file.path("outputs", "preamble-extract_demo_2026.csv")
writeLines(
  c(
    "Binti Rising - cash transfer pilot extract",
    "Synthetic course data, prepared for Module 12",
    "submission_id,county,cash_amount_kes",
    "BR-9001,Kisumu,45000",
    "BR-9002,Mombasa,52000",
    "BR-9003,Nakuru,38000"
  ),
  preamble_path
)

read_csv(preamble_path, skip = 2, show_col_types = FALSE, progress = FALSE)
#> # A tibble: 3 x 3
#>   submission_id county cash_amount_kes
#>   <chr>         <chr>            <dbl>
#> 1 BR-9001       Kisumu           45000
#> 2 BR-9002       Mombasa          52000
#> 3 BR-9003       Nakuru           38000
```

Not every file is comma-separated. `read_delim()` reads any single-character delimiter (`"|"`, `"\t"`, `";"`), and `read_tsv()` is the shortcut for tab-separated files.

## 5. Missing values and na strings

Files mark missing values in different ways: empty cells, `"NA"`, `"n/a"`, `"-"`. readr's defaults are `""` and `"NA"`; tell it about your file's sentinels or one stray token poisons a whole column.

```r
na_demo_path <- file.path("outputs", "cash-report-na_demo_2026.csv")
writeLines(
  c(
    "submission_id,cash_amount_kes,displacement_days",
    "BR-9101,45000,3",
    "BR-9102,n/a,",
    "BR-9103,61000,NA"
  ),
  na_demo_path
)

cash_na_default <- read_csv(na_demo_path, show_col_types = FALSE, progress = FALSE)
class(cash_na_default$cash_amount_kes)
#> [1] "character"   - one unlisted "n/a" turned the whole column to text

cash_na_fixed <- read_csv(
  na_demo_path,
  na = c("", "NA", "n/a"),
  show_col_types = FALSE,
  progress = FALSE
)
cash_na_fixed$cash_amount_kes
#> [1] 45000     NA 61000
```

## 6. Diagnosing parse problems with problems()

When a value cannot be parsed, readr does not crash: it records the failure in a problems tibble, warns you, and the value becomes `NA`.

```r
bad_path <- file.path("outputs", "cash-report-bad_demo_2026.csv")
writeLines(
  c(
    "submission_id,cash_amount_kes",
    "BR-9201,45000",
    "BR-9202,twelve thousand",
    "BR-9203,61000"
  ),
  bad_path
)

cash_bad <- read_csv(
  bad_path,
  col_types = cols(
    submission_id = col_character(),
    cash_amount_kes = col_double()
  ),
  progress = FALSE
)
#> a warning invites you to call problems()

problems(cash_bad)
#> one row: row 2, column cash_amount_kes,
#> expected "a double", actual "twelve thousand"

is.na(cash_bad$cash_amount_kes)
#> [1] FALSE  TRUE FALSE
```

`problems()` is the audit trail; the `NA` values are yours to decide about.

## 7. Excel with readxl, via a temporary writexl export

Real projects receive `.xlsx` files. `readxl::read_excel()` reads them directly - no Excel installation required. To practice without committing a binary file to the repository, this module first **exports** a slice of gapminder to a temporary xlsx with `writexl::write_xlsx()`, then reads it back; the script regenerates the file on every run, so nothing binary needs to be committed.

```r
gapminder_2007 <- gapminder |> filter(year == 2007)

xlsx_path <- file.path("outputs", "gapminder-2007_temp.xlsx")
write_xlsx(gapminder_2007, xlsx_path)

gap_2007_back <- read_excel(xlsx_path)

nrow(gap_2007_back) == nrow(gapminder_2007)
#> [1] TRUE
```

Useful `read_excel()` arguments: `sheet =` (number or name), `range = "A1:E10"`, `n_max = 5`, and `col_types = c("text", "numeric", ...)`. Like readr, readxl returns a tibble and guesses types.

## 8. JSON with jsonlite

JSON (JavaScript Object Notation) is the lingua franca of web APIs: nested objects, arrays, scalars. `jsonlite::toJSON()` and `fromJSON()` convert between JSON text and R objects, and **simplification** decides how far JSON is coerced on the way in.

```r
kenya <- gapminder |> filter(country == "Kenya")
nrow(kenya)
#> [1] 12   (1952-2007 in steps of 5)

kenya_json <- toJSON(kenya, dataframe = "rows", pretty = TRUE)
class(kenya_json)
#> [1] "json"      "character"
```

Reading that JSON back with default simplification rebuilds a data frame; with `simplifyDataFrame = FALSE` you get nested lists instead - the raw structure, useful when you want to see exactly what arrived:

```r
kenya_back <- fromJSON(kenya_json)
identical(dim(kenya_back), dim(kenya))
#> [1] TRUE

kenya_list <- fromJSON(kenya_json, simplifyDataFrame = FALSE)
kenya_list[[1]]$year
#> [1] 1952
```

## 9. The binti survey with one explicit load

End with the load you would actually keep in a pipeline: explicit types, explicit `na` strings, then a health check. The remaining numeric columns are covered by `.default`.

```r
binti <- read_csv(
  binti_path,
  col_types = cols(
    submission_id = col_character(),
    submission_date = col_date(format = "%Y-%m-%d"),
    county = col_character(),
    respondent_gender = col_character(),
    early_warning_received = col_character(),
    early_action_cash_received = col_character(),
    school_materials_lost = col_character(),
    school_disrupted = col_character(),
    .default = col_double()
  ),
  na = c("", "NA", "n/a"),
  progress = FALSE
)

problems(binti)
#> an empty (zero-row) tibble means every value parsed cleanly

class(binti$submission_date)
#> [1] "Date"
```

From here on, every dataset in the course enters your session through a load like this one: peeked at, typed explicitly, and checked with `problems()`.

## Key Takeaways

- Peek before you load: `readLines(file, n = 5)` shows the raw shape for free.
- `read_csv()` gives a tibble, explicit types, and an audit trail; `read.csv()` is the fallback, not the default.
- Guessing is convenient but wrong often enough: state `col_types` for the columns you care about.
- `skip`, `col_select`, `na` strings, and `read_delim()` tame messy real-world files.
- `problems()` is readr's error log; `readxl` and `jsonlite` cover Excel and JSON without leaving R.

## Checklist before Module 13

- [ ] I peek at any new file with `readLines()` before loading it.
- [ ] I reach for `read_csv()` by default and can justify when `read.csv()` is acceptable.
- [ ] I can write a `cols()` specification with `col_date()`, `col_double()`, and `col_character()`.
- [ ] I can diagnose a bad import with `problems()` instead of guessing.
- [ ] I have imported the survey CSV, a temporary xlsx, and a JSON round trip in one session.

**Next:** Module 13 - Exporting data, where you write results back out in the formats your collaborators need.

## Free YouTube video and hands-on practice

Open the [free Module 12 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-12-importing-data). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
