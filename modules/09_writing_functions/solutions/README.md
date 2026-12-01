# Module 09 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Pricing helpers

```r
add_vat <- function(price, rate = 0.16) {
  price * (1 + rate)
}
add_vat(1000)               # 1160
add_vat(1000, rate = 0.08)  # 1080

delivery_total <- function(price, delivery_fee = 250) {
  price + delivery_fee
}
delivery_total(1000)              # 1250
delivery_total(1000, 0)           # 1000
```

The defaults make the common call short while keeping the special case one argument away. Data (`price`) comes first; settings (`rate`, `delivery_fee`) follow.

## Exercise 2 - Fix the broken function

```r
double_if_big(150)   # 300
double_if_big(50)    # NULL: the if has no else branch, so nothing
                     # is returned and the console prints nothing

double_if_big <- function(x) {
  if (x > 100) {
    x * 2
  } else {
    x
  }
}

double_if_big <- function(x) {
  if (x <= 100) {
    return(x)
  }
  x * 2
}
double_if_big(150)   # 300
double_if_big(50)    # 50
```

An `if` without `else` still returns a value; it just returns `NULL` when the condition fails. The early-return version handles the common small case first and leaves the main path last, which scales better as checks accumulate.

## Exercise 3 - parse_cash_kes from scratch

```r
cash_text <- c("15,000", " 2,500 ", "", NA, "48,750")

step1 <- trimws(cash_text)                       # "15,000" "2,500" "" NA "48,750"
step2 <- gsub(",", "", step1, fixed = TRUE)      # "15000" "2500" "" NA "48750"
step3 <- if_else(step2 == "", NA_character_, step2)
step4 <- as.numeric(step3)                       # 15000 2500 NA NA 48750

#' Convert cash text from a Kobo export into numbers
#'
#' Strips thousands separators (commas), trims whitespace, and
#' turns blank entries into NA.
#'
#' @param x A character vector of KES amounts, or a numeric vector.
#' @return A numeric vector the same length as `x`.
#' @examples
#' parse_cash_kes(c("15,000", " 2,500 ", ""))
parse_cash_kes <- function(x) {
  stopifnot(is.character(x) || is.numeric(x))
  if (is.numeric(x)) {
    return(as.numeric(x))
  }
  cleaned <- trimws(x)
  cleaned <- gsub(",", "", cleaned, fixed = TRUE)
  cleaned <- if_else(cleaned == "", NA_character_, cleaned)
  as.numeric(cleaned)
}

parse_cash_kes(cash_text)   # 15000 2500 NA NA 48750
```

Building the pipeline one step at a time shows exactly which step removes commas and which converts blanks. The `stopifnot()` line documents the accepted types, and the early return keeps numeric input (as sometimes delivered by readr) working unchanged.

## Exercise 4 - recode_neg_zero, twice

```r
naive_clamp <- function(x) pmax(x, 0, na.rm = TRUE)
naive_clamp(c(15000, -0.0, 2500, NA))   # 15000 0 0 0: the NA was lost

recode_neg_zero <- function(x) {
  stopifnot(is.numeric(x))
  out <- pmax(x, 0, na.rm = TRUE)
  out[is.na(x)] <- NA_real_
  out
}
recode_neg_zero(c(15000, -0.0, 2500, NA))   # 15000 0 2500 NA

# recode_neg_zero("15000")
# Error: is.numeric(x) is not TRUE
```

`na.rm = TRUE` removes missing values before `pmax()` compares, so they come back as 0. Restoring them with the `is.na()` index keeps "unknown" distinct from "zero", which matters enormously in cash data. The `stopifnot()` call rejects text before any arithmetic can produce a confusing result.

## Exercise 5 - summarize_county

```r
binti_survey <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

summarize_county <- function(df, county_name) {
  stopifnot(
    is.data.frame(df),
    "county" %in% names(df),
    is.character(county_name)
  )
  county_rows <- df |> filter(county == county_name)
  tibble::tibble(
    county = county_name,
    n_households = nrow(county_rows),
    mean_household_size = mean(county_rows$household_size, na.rm = TRUE),
    total_cash_kes = sum(parse_cash_kes(county_rows$cash_amount_kes), na.rm = TRUE)
  )
}

summarize_county(binti_survey, "Kilifi")
# a one-row tibble computed from the file

county_summary_table <- binti_survey |>
  pull(county) |>
  unique() |>
  sort() |>
  map(\(nm) summarize_county(binti_survey, nm)) |>
  list_rbind()
nrow(county_summary_table)   # equals the number of distinct counties in the file
county_summary_table
```

The function validates, filters, and summarizes in that order, and reuses `parse_cash_kes()` rather than re-deriving the cleaning. Mapping it over the county names and binding the one-row results is exactly the split-apply-combine pattern from Module 08.

## Exercise 6 - country_series with guard rails

```r
source(file.path("data", "gapminder", "load_data.R"))

country_series <- function(df, country_name) {
  stopifnot(
    is.data.frame(df),
    all(c("country", "year", "lifeExp") %in% names(df)),
    is.character(country_name)
  )
  series <- df |>
    filter(country == country_name) |>
    arrange(year)
  if (nrow(series) == 0) {
    stop("No rows in `df` for country: ", country_name, call. = FALSE)
  }
  series
}

kenya_series <- country_series(gapminder, "Kenya")
nrow(kenya_series)              # 12
range(kenya_series$year)        # 1952 2007

tryCatch(
  country_series(gapminder, "Kenyya"),
  error = \(e) conditionMessage(e)
)
# "No rows in `df` for country: Kenyya"
```

Every gapminder country appears in all 12 survey years from 1952 to 2007, so 12 rows is the expected shape and a misspelled name is the caller's bug, reported with a message that names the offending input. `stopifnot()` covers the structural checks; `stop()` explains the domain failure in words.

## Exercise 7 - Assemble the toolkit

```r
#' Add a cleaned cash column to the binti survey
#'
#' Parses the raw cash column with parse_cash_kes() and clamps
#' the result at zero with recode_neg_zero(), preserving NAs.
#'
#' @param df A data frame with a `cash_amount_kes` column.
#' @return The data frame with an added numeric `cash_clean` column.
#' @examples
#' clean_binti_cash(binti_survey)
clean_binti_cash <- function(df) {
  stopifnot(
    is.data.frame(df),
    "cash_amount_kes" %in% names(df)
  )
  df |>
    mutate(cash_clean = recode_neg_zero(parse_cash_kes(cash_amount_kes)))
}

binti_clean <- clean_binti_cash(binti_survey)

binti_clean |>
  group_by(county) |>
  summarize(total_clean_cash_kes = sum(cash_clean, na.rm = TRUE))
# one row per county in the file, totals computed from the data

# parse_cash_kes() is the keeper: it turns the messiest column in
# the export into a trustworthy numeric one, and Module 10's
# error-handling work will lean on exactly that kind of function.
```

The pipeline composes the two helpers instead of re-implementing them, which is the point of a toolkit: each piece is tested once and trusted everywhere. The summary shows why the `NA` preservation from Exercise 4 matters; sums that silently include invented zeros would be wrong in ways no table would reveal.

## Where to go next

Tick Module 09 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 10.
