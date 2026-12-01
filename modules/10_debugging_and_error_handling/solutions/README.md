# Module 10 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Two kinds of "object not found" (Easy)

```r
household_cash_kes <- c(45000, 62000, 38000)
total_cash <- sum(household_cash_kes)
total_cash
#> [1] 145000

respondent_age_median <- median(c(19, 24, 31))
print(respondent_age_median)
#> [1] 24
```

Both failures were name mismatches: the first object was created as `household_cash_kes` but called as `household_cash`, and the second was created lower-case but printed with capitals. The preventive habit is to type names once and use Tab completion, which never guesses the case.

## Exercise 2 - "Could not find function" (Easy)

```r
# install.packages("readr")  # run once, first time only
library(readr)

binti <- read_csv(file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
class(binti)
#> [1] "tbl_df" "tbl" "data.frame"
```

`read_csv()` exists only inside the readr package; attaching the package with `library()` is what makes the name visible in the search path. `install.packages()` is needed once per machine, `library()` once per session.

## Exercise 3 - Two syntax errors (Medium)

```r
county_frame <- data.frame(
  county = c("Kisumu", "Mombasa"),
  households = c(120, 84)
)
county_frame
#>    county households
#> 1 Kisumu        120
#> 2 Mombasa         84

grade <- 84
if (grade >= 80) {
  band <- "distinction"
} else {
  band <- "pass"
}
band
#> [1] "distinction"
```

The first error was a missing comma between the two `data.frame()` arguments, and the parser reports it at the first token it cannot make sense of (`households`). The second is R's rule that a top-level `if` block is complete once its braces close, so `else` must share a line with the closing brace: `} else {`.

## Exercise 4 - Two call-shaped errors (Medium)

```r
mean(c(45000, 62000, 38000), na.rm = TRUE)
#> [1] 48333.33

cash_text <- "62000"
cash_total <- as.numeric(cash_text) + 38000
cash_total
#> [1] 100000
```

`drop.na = TRUE` is not an argument of `mean()`, so R refused the whole call - always confirm argument names with `args()` or `?mean`. The sum failed because `cash_text` was a character value; converting once at the boundary with `as.numeric()` keeps the arithmetic numeric from then on.

## Exercise 5 - Two shape mismatches (Medium)

```r
county_frame <- data.frame(
  county = c("Kisumu", "Mombasa", "Nakuru"),
  households = c(120, 84, 65),
  alerts_issued = c(3, 7, 2)
)

county_frame$alerts_issued <- c(10, 20, 15)
county_frame
#>    county households alerts_issued
#> 1 Kisumu        120            10
#> 2 Mombasa         84            20
#> 3  Nakuru         65            15

county_frame[, "alerts_issued"]
```

The replacement needed one value per row: three numbers for three counties, or a deliberate `NA` where the value is unknown. For the selection, indexing column 4 failed because the frame has three columns; selecting by name (`county_frame[, "alerts_issued"]`) is both correct and self-documenting.

## Exercise 6 - A loader that cannot crash (Hard)

```r
# install.packages("readr")  # run once, first time only
library(readr)

load_survey <- function(path) {
  tryCatch(
    {
      stopifnot(
        "path must be a single character string" = is.character(path) && length(path) == 1,
        "no file exists at this path" = file.exists(path)
      )
      read_csv(path, show_col_types = FALSE, progress = FALSE)
    },
    error = function(e) {
      message("load_survey: could not read '", path, "'.")
      message("load_survey: reason - ", conditionMessage(e))
      NULL
    }
  )
}

binti <- load_survey(file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
#> a tibble (no message printed)

binti_missing <- load_survey(file.path("data", "binti-rising", "not-here.csv"))
#> load_survey: could not read 'data/binti-rising/not-here.csv'.
#> load_survey: reason - no file exists at this path

is.null(binti_missing)
#> [1] TRUE
```

The original path failed because R resolves it against the working directory, and the file lives one level down inside `data/binti-rising/`; `file.path()` states that location explicitly. The `stopifnot()` guard fails fast with a clear reason, and the `tryCatch()` converts anything unexpected into a `NULL` plus a message, so the caller can decide what to do instead of the script dying - the defensive pattern this course uses for all data loading.

## Where to go next

Tick Module 10 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 11.
