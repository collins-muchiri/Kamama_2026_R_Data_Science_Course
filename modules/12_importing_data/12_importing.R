# ============================================================
# Module 12 - Importing data: CSV, Excel, JSON
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
# install.packages("readxl")     # run once, first time only
# install.packages("writexl")    # run once, first time only
# install.packages("jsonlite")   # run once, first time only
library(readr)
library(dplyr)
library(readxl)
library(writexl)
library(jsonlite)

dir.create("outputs", showWarnings = FALSE)

# ---- 1. The course datasets, and peeking before you load --

# The course keeps raw data in data/. Scripts read from it; nothing
# in this module ever writes into data/.

# gapminder arrives through the course's own loader:
source(file.path("data", "gapminder", "load_data.R"))

dim(gapminder)
#> [1] 1704    6

names(gapminder)
#> [1] "country"   "continent" "year"      "lifeExp"   "pop"       "gdpPercap"

# The binti household survey is a plain CSV:
binti_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")

# PEEK before you load: a few raw lines, no parsing at all, so you
# see exactly what the parser will see.
readLines(binti_path, n = 3)
#> line 1 is the header: submission_id,submission_date,county,...
#> lines 2-3 are the first data rows, printed exactly as stored

# ---- 2. Base read.csv versus readr::read_csv --------------

binti_base <- read.csv(binti_path)
class(binti_base)
#> [1] "data.frame"

binti_guess <- read_csv(binti_path, show_col_types = FALSE, progress = FALSE)
class(binti_guess)
#> [1] "tbl_df" "tbl" "data.frame"

# Differences that matter:
#  - read_csv() returns a tibble: compact printing, and
#    binti_guess[, 1] stays a tibble instead of collapsing to a
#    vector by accident.
#  - read_csv() reports the column types it guessed; hide the
#    report with show_col_types = FALSE.
#  - readr shows a progress bar for slow, large reads; silence it
#    with progress = FALSE.
#  - read.csv() is fine in a pinch, but readr's explicit, consistent
#    behavior is the better habit for real pipelines.

# See exactly what readr guessed (it inspects the first rows):
spec(binti_guess)
#> cols(
#>   submission_id = col_character(),
#>   ...           (one entry per column)
#> )

# ---- 3. Type guessing and explicit col_types --------------

# Guessing is convenient and occasionally wrong: IDs like "0012"
# become numbers, "yes"/"no" stays text, dates stay text. For the
# columns you care about, state the type yourself.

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

# ---- 4. col_select, skip, and read_delim ------------------

# Load only the columns you need:
binti_small <- read_csv(
  binti_path,
  col_select = c(submission_id, county, cash_amount_kes),
  show_col_types = FALSE,
  progress = FALSE
)
names(binti_small)
#> [1] "submission_id"   "county"          "cash_amount_kes"

# Some files carry preamble lines before the real header. Build a
# small example in outputs/ and skip past them:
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

# Other delimiters: read_delim() with delim = "|", "\t", ";", and
# read_tsv() for tab-separated files.

# ---- 5. Missing values and na strings ---------------------

# Files mark missing values in different ways: empty cells, "NA",
# "n/a", "-". readr's defaults are "" and "NA"; tell it about your
# file's sentinels or one stray token poisons a whole column.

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

# ---- 6. Diagnosing parse problems with problems() ---------

# When a value cannot be parsed, readr does not crash: it records
# the failure in a problems tibble, warns you, and the value
# becomes NA.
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

# ---- 7. Excel with readxl, via a temporary writexl export -

# Real projects receive .xlsx files. readxl reads them directly -
# no Excel installation required. To practice without committing a
# binary file to the repository, we EXPORT a slice of gapminder to
# a temporary xlsx with writexl, then read it back. The script
# regenerates the file on every run, so nothing binary needs to be
# committed.

gapminder_2007 <- gapminder |> filter(year == 2007)

xlsx_path <- file.path("outputs", "gapminder-2007_temp.xlsx")
write_xlsx(gapminder_2007, xlsx_path)

gap_2007_back <- read_excel(xlsx_path)

class(gap_2007_back)
#> [1] "tbl_df" "tbl" "data.frame"   (readxl also returns a tibble)

nrow(gap_2007_back) == nrow(gapminder_2007)
#> [1] TRUE

# Useful read_excel() arguments:
#   sheet = 1 (or a sheet name), range = "A1:E10",
#   n_max = 5, col_types = c("text", "numeric", ...)
gap_2007_head <- read_excel(xlsx_path, sheet = 1, n_max = 5)
nrow(gap_2007_head)
#> [1] 5

# ---- 8. JSON with jsonlite --------------------------------

# JSON (JavaScript Object Notation) is the lingua franca of web
# APIs: nested objects, arrays, scalars. jsonlite converts between
# JSON text and R objects, and "simplification" decides how far
# the JSON is coerced on the way in.

kenya <- gapminder |> filter(country == "Kenya")
nrow(kenya)
#> [1] 12   (1952-2007 in steps of 5)

kenya_json <- toJSON(kenya, dataframe = "rows", pretty = TRUE)
class(kenya_json)
#> [1] "json"      "character"

substr(kenya_json, 1, 130)
#> the opening of the JSON text: an array, one object per row,
#> each scalar wrapped in [ ] (toJSON's default)

kenya_back <- fromJSON(kenya_json)
class(kenya_back)
#> [1] "data.frame"   (default simplification rebuilt a data frame)

identical(dim(kenya_back), dim(kenya))
#> [1] TRUE

# Turn simplification OFF and the same JSON becomes nested lists -
# the raw structure, useful for seeing exactly what arrived:
kenya_list <- fromJSON(kenya_json, simplifyDataFrame = FALSE)
class(kenya_list)
#> [1] "list"

names(kenya_list[[1]])
#> [1] "country"   "continent" "year"      "lifeExp"   "pop"       "gdpPercap"

kenya_list[[1]]$year
#> [1] 1952

# ---- 9. The binti survey with one explicit load -----------

# End with the load you would actually keep in a pipeline: explicit
# types, explicit na strings, then a health check. The remaining
# numeric columns are covered by .default.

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

message("Rows: ", nrow(binti), " | Columns: ", ncol(binti))
class(binti$submission_date)
#> [1] "Date"

# Done. Tick Module 12 in PROGRESS.md and move to the exercises.
