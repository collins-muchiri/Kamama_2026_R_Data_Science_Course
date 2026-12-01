# Module 12 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Peek before you load (Easy)

```r
library(readr)

binti_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")

# 1. First three raw lines
first_lines <- readLines(binti_path, n = 3)
first_lines

# 2. Count the header fields
header_line <- readLines(binti_path, n = 1)
header_fields <- strsplit(header_line, ",")[[1]]
length(header_fields)
#> [1] 15
```

There are 15 comma-separated fields, matching the 15 survey columns from `submission_id` through `school_disrupted`.

**Why:** Peeking costs milliseconds and catches surprises before they become parse warnings: you confirm the delimiter, the header row, and the shape of the file before committing to a load. A one-sentence answer such as "peek first so you know the structure and delimiter before the parser guesses" is the goal of task 3.

## Exercise 2 - Base versus readr (Easy)

```r
library(readr)

binti_base <- read.csv(binti_path)
binti_readr <- read_csv(binti_path, show_col_types = FALSE, progress = FALSE)

class(binti_base)
#> [1] "data.frame"
class(binti_readr)
#> [1] "spec_tbl_df" "tbl_df"      "tbl"         "data.frame"

ncol(binti_base)
#> [1] 15
ncol(binti_readr)
#> [1] 15
```

`read.csv()` returns a plain base `data.frame`, while `readr::read_csv()` returns a tibble (an enhanced data frame), so its class vector names the tibble classes as well. Both readers find all 15 columns; the difference is the object type and the stricter parsing behavior of readr, not the shape.

## Exercise 3 - Only the columns you need (Medium)

```r
library(readr)

binti_full <- read_csv(binti_path, show_col_types = FALSE, progress = FALSE)

binti_small <- read_csv(
  binti_path,
  col_select = c(submission_id, respondent_age, cash_amount_kes),
  show_col_types = FALSE,
  progress = FALSE
)

names(binti_small)
#> [1] "submission_id"   "respondent_age"  "cash_amount_kes"

nrow(binti_small) == nrow(binti_full)
#> [1] TRUE
```

`col_select` filters at read time, so the file is still parsed line by line but only the requested columns are kept, producing a 3-column tibble. Row count is unchanged because selecting columns never drops rows.

## Exercise 4 - Skip the preamble (Medium)

```r
library(readr)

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

with_skip <- read_csv(preamble_path, skip = 2, show_col_types = FALSE, progress = FALSE)
with_skip
#> # A tibble: 3 x 3
nrow(with_skip)
#> [1] 3
names(with_skip)
#> [1] "submission_id"   "county"          "household_size"

# Bonus: comment = "#" instead of skip
with_comment <- read_csv(preamble_path, comment = "#", show_col_types = FALSE, progress = FALSE)
names(with_comment)
#> [1] "submission_id"   "county"          "household_size"
identical(names(with_comment), names(with_skip))
#> [1] TRUE
```

`skip = 2` is a fixed position: the first two lines are discarded and the third line becomes the header, leaving 3 data rows. The bonus works because `comment = "#"` tells readr to ignore everything from `#` onward, so the two preamble lines vanish and the header is discovered automatically; `skip` is better when the preamble length is known, `comment` when every preamble line starts with the same marker.

## Exercise 5 - Missing value sentinels (Medium)

```r
library(readr)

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

# 2. Default na strings
default_read <- read_csv(sentinel_path, show_col_types = FALSE, progress = FALSE)
class(default_read$displacement_days)
#> [1] "character"
class(default_read$asset_loss_kes)
#> [1] "double"

# 3. Explicit na strings
fixed_read <- read_csv(
  sentinel_path,
  na = c("", "NA", "-"),
  show_col_types = FALSE,
  progress = FALSE
)
class(fixed_read$displacement_days)
#> [1] "double"
is.na(fixed_read$displacement_days)
#> [1] FALSE  TRUE  TRUE FALSE
is.na(fixed_read$asset_loss_kes)
#> [1] FALSE FALSE  TRUE FALSE
```

The single token `-` poisoned `displacement_days`: under the default `na` strings (`""` and `"NA"`) it cannot parse as a number, so readr demotes the whole column to character. Adding `"-"` to `na` converts it to a proper `NA`, restoring the column to double; the empty field in `asset_loss_kes` is already covered by the default `""` and stays missing in both reads.

## Exercise 6 - Catch a parse problem (Medium)

```r
library(readr)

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

cash_bad <- read_csv(
  bad_path,
  col_types = cols(
    submission_id = col_character(),
    cash_amount_kes = col_double()
  ),
  progress = FALSE
)
#> Warning: One or more parsing issues, call `problems()` on the actual data
#> to identify the problem.

problems(cash_bad)
#> A tibble pointing at row 2, column cash_amount_kes: the parser
#> expected a double and found "not recorded".

is.na(cash_bad$cash_amount_kes)
#> [1] FALSE  TRUE FALSE
```

With an explicit `col_double()`, readr does not fall back to character: it warns, inserts `NA` for the failing value, and records the row and column in the object returned by `problems()`. The failed entry is row 2 of the data (`BR-9402`) in column `cash_amount_kes`, and `is.na()` confirms exactly one missing value in an otherwise numeric column.

## Exercise 7 - Excel and JSON, both directions (Hard)

```r
library(dplyr)
library(readr)
library(readxl)
library(writexl)
library(jsonlite)

# The gapminder data comes from Module 12's setup:
# source(file.path("data", "gapminder", "load_data.R"))

# 1. Two slices
africa_2007 <- gapminder |> filter(year == 2007, continent == "Africa")
europe_2007 <- gapminder |> filter(year == 2007, continent == "Europe")

# 2. One workbook, two named sheets
xlsx_path <- file.path("outputs", "continents-2007_gapminder_2026.xlsx")
write_xlsx(
  list(africa_2007 = africa_2007, europe_2007 = europe_2007),
  xlsx_path
)

# 3. Read one sheet back
europe_back <- read_excel(xlsx_path, sheet = "europe_2007")
identical(names(europe_back), names(europe_2007))
#> [1] TRUE

# 4. JSON round trip in list form
africa_json <- toJSON(africa_2007, dataframe = "rows")
africa_list <- fromJSON(africa_json, simplifyDataFrame = FALSE)
africa_list[[1]]$country
#> [1] "Algeria"
africa_list[[1]]$country == africa_2007$country[1]
#> [1] TRUE
```

`write_xlsx()` turns each element of a named list into a sheet named after that element, so `list(africa_2007 = ..., europe_2007 = ...)` becomes a two-sheet workbook, and the read-back column names match the originals exactly. `simplifyDataFrame = FALSE` keeps the JSON as nested R lists instead of collapsing it into a data frame, which is why the first country's name must be reached with list indexing (`[[1]]$country`), and it still equals `africa_2007$country[1]` because gapminder stores countries alphabetically.

## Where to go next

Tick Module 12 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 13.
