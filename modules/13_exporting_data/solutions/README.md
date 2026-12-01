# Module 13 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Export and verify the Kenya series (Easy)

```r
library(dplyr)
library(readr)

source(file.path("data", "gapminder", "load_data.R"))

kenya <- gapminder |>
  filter(country == "Kenya") |>
  select(country, year, lifeExp, pop, gdpPercap)

kenya_path <- file.path("outputs", "kenya-lifeexp_gapminder_2026.csv")
write_csv(kenya, kenya_path)

readLines(kenya_path, n = 1)
#> [1] "country,year,lifeExp,pop,gdpPercap"

kenya_check <- read_csv(kenya_path, show_col_types = FALSE, progress = FALSE)

stopifnot(
  identical(names(kenya_check), names(kenya)),
  nrow(kenya_check) == 12
)
```

Kenya has one gapminder row per survey year (1952 to 2007 in steps of 5), so the export has 12 rows and the read-back header matches the `select()` order exactly. Writing without verifying is only half a workflow; the `stopifnot()` guard turns a hope into a check.

## Exercise 2 - Missing values on disk (Easy)

```r
library(readr)

dispatch_demo <- data.frame(
  county = c("Kilifi", "Machakos", NA),
  cash_amount_kes = c(9000, NA, 12000),
  note = c("M-Pesa confirmed, sent", "queued, M-Pesa down", NA)
)

dispatch_path <- file.path("outputs", "dispatch-demo_notes_2026.csv")
write_csv(dispatch_demo, dispatch_path)
readLines(dispatch_path)
#> [1] "county,cash_amount_kes,note"
#> [2] "Kilifi,9000,\"M-Pesa confirmed, sent\""
#> [3] "Machakos,NA,\"queued, M-Pesa down\""
#> [4] ",12000,NA"

dispatch_path2 <- file.path("outputs", "dispatch-demo-notes-missing_2026.csv")
write_csv(dispatch_demo, dispatch_path2, na = "MISSING")
readLines(dispatch_path2)
#> [1] "county,cash_amount_kes,note"
#> [2] "Kilifi,9000,\"M-Pesa confirmed, sent\""
#> [3] "Machakos,MISSING,\"queued, M-Pesa down\""
#> [4] ",12000,MISSING"

dispatch_back <- read_csv(
  dispatch_path2,
  na = c("", "NA", "MISSING"),
  show_col_types = FALSE,
  progress = FALSE
)
is.na(dispatch_back$cash_amount_kes)
#> [1] FALSE  TRUE FALSE

dispatch_default <- read_csv(dispatch_path2, show_col_types = FALSE, progress = FALSE)
class(dispatch_default$cash_amount_kes)
#> [1] "character"
```

With the default handling, every missing value is written as the literal text `NA`, which is why the `NA` tokens appear for the second row's amount and for the third row's county and note (use `na = ""` instead if your reader needs blanks). Reading the sentinel file back requires `na = c("", "NA", "MISSING")`; with the default strings, the token `MISSING` cannot parse as a number, so `cash_amount_kes` arrives as character - the same poisoning trap you met in Module 12, now viewed from the writing side.

## Exercise 3 - The RDS round trip (Medium)

```r
library(readr)

africa_2007 <- gapminder |> filter(year == 2007, continent == "Africa")

africa_rds_path <- file.path("outputs", "africa-2007_gapminder_2026.rds")
write_rds(africa_2007, africa_rds_path)

rm(africa_2007)
exists("africa_2007")
#> [1] FALSE

africa_2007_back <- readRDS(africa_rds_path)
identical(africa_2007_back, gapminder |> filter(year == 2007, continent == "Africa"))
#> [1] TRUE
```

The restored object is a byte-for-byte copy of what was written, so it matches a freshly filtered slice exactly - `identical()` is `TRUE` where a CSV round trip would need `all.equal()` and still lose column attributes. A good one-sentence archive answer: RDS is R-only and version-bound, so a five-year archive should be CSV (or another open format) that any tool and any future R version can read.

## Exercise 4 - Commas inside fields (Medium)

```r
library(readr)

quote_demo <- data.frame(
  county = c("Nairobi", "Homa Bay"),
  village_note = c("Kibera, segment B", "Mbita point, jetty road")
)

quote_path <- file.path("outputs", "quoting-demo_notes_2026.csv")
write_csv(quote_demo, quote_path)
readLines(quote_path)
#> [1] "county,village_note"
#> [2] "Nairobi,\"Kibera, segment B\""
#> [3] "Homa Bay,\"Mbita point, jetty road\""

quote_back <- read_csv(quote_path, show_col_types = FALSE, progress = FALSE)
all.equal(quote_back, quote_demo)
#> [1] TRUE

# Bonus: quote = "all" wraps EVERY field in double quotes,
# quote = "necessary" (the default) wraps only the two fields
# that contain a comma.
quote_path2 <- file.path("outputs", "quoting-demo-notes-all_2026.csv")
write_csv(quote_demo, quote_path2, quote = "all")
readLines(quote_path2)
#> every field, including "Nairobi" and the header names, is quoted
```

Only the two fields containing a comma need quoting, so the default `quote = "necessary"` wraps exactly those and leaves `Nairobi` and `Homa Bay` bare. Reading the file back restores both comma-containing strings as single values, which `all.equal()` confirms.

## Exercise 5 - A two-sheet workbook (Medium)

```r
library(dplyr)
library(writexl)
library(readxl)

continent_summary_2007 <- gapminder |>
  filter(year == 2007) |>
  group_by(continent) |>
  summarize(
    n_countries = n(),
    mean_life_exp = mean(lifeExp)
  )

country_details_2007 <- gapminder |>
  filter(year == 2007) |>
  select(continent, country, lifeExp, pop, gdpPercap)

xlsx_path <- file.path("outputs", "continent-summary-2007_gapminder_2026.xlsx")
write_xlsx(
  list(
    continent_summary = continent_summary_2007,
    country_details = country_details_2007
  ),
  xlsx_path
)

summary_back <- read_excel(xlsx_path, sheet = "continent_summary")
details_back <- read_excel(xlsx_path, sheet = "country_details")

stopifnot(
  nrow(summary_back) == 5,
  identical(names(summary_back), names(continent_summary_2007)),
  identical(names(details_back), names(country_details_2007))
)
```

A named list is the interface: each element becomes one sheet and each name becomes the sheet name, which is why reading back `continent_summary` works. The summary has 5 rows because gapminder has exactly five continents; committing the binary workbook would bloat the repository and drift out of date, while generating it at runtime keeps every number traceable to the source data.

## Exercise 6 - JSON, both directions (Medium)

```r
library(readr)
library(jsonlite)

kenya <- gapminder |>
  filter(country == "Kenya") |>
  select(country, year, lifeExp, pop, gdpPercap)

kenya_json <- toJSON(kenya, dataframe = "rows", pretty = TRUE)
json_path <- file.path("outputs", "kenya-timeseries_gapminder_2026.json")
writeLines(kenya_json, json_path)

substr(kenya_json, 1, 100)
#> the first 100 characters of an indented JSON array of row objects

kenya_json_back <- fromJSON(json_path)

stopifnot(
  identical(dim(kenya_json_back), c(12L, 5L)),
  identical(names(kenya_json_back), names(kenya))
)
```

`dataframe = "rows"` writes the data frame as an array of objects - one JSON object per row with named fields - rather than as an object of arrays per column, and `pretty = TRUE` indents it so humans can read it. The round trip returns the same 12-by-5 shape and the same column names as the original tibble.

## Exercise 7 - The convention-compliant pipeline (Hard)

```r
library(dplyr)
library(readr)

binti <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)

binti_min_clean <- binti |>
  mutate(submission_date = as.Date(submission_date)) |>
  distinct(submission_id, .keep_all = TRUE)

# Verify the cleaning, in code rather than by eye
sum(duplicated(binti$submission_id))
#> [1] 3   (the duplicated rows for BR-0100, BR-0125 and BR-0251)
anyDuplicated(binti_min_clean$submission_id)
#> [1] 0
inherits(binti_min_clean$submission_date, "Date")
#> [1] TRUE

# Two exports, both following dataset-name_source_year naming
binti_csv_path <- file.path("outputs", "binti-households-minimal-clean_binti-rising_2026.csv")
binti_rds_path <- file.path("outputs", "binti-households-minimal-clean_binti-rising_2026.rds")
write_csv(binti_min_clean, binti_csv_path)
write_rds(binti_min_clean, binti_rds_path)

# Read both back and assert the round trips
binti_csv_back <- read_csv(binti_csv_path, show_col_types = FALSE, progress = FALSE)
binti_rds_back <- readRDS(binti_rds_path)

stopifnot(
  identical(names(binti_csv_back), names(binti_min_clean)),
  nrow(binti_csv_back) == nrow(binti_min_clean),
  identical(binti_rds_back, binti_min_clean)
)
```

The pipeline parses the date, removes exactly the duplicated submissions while keeping the first occurrence, and proves both facts with `sum(duplicated(...))` and `anyDuplicated()` before exporting in two formats. The cleaned files belong in `outputs/` because `data/` holds the raw inputs: overwriting the raw CSV would destroy the original evidence that every downstream number depends on, and no script could ever reproduce it.

## Where to go next

Tick Module 13 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 14.
