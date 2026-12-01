# Module 09 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Pricing helpers (Easy)

1. Write `add_vat(price, rate = 0.16)` that returns `price * (1 + rate)`, and call it with and without the `rate` argument.
2. Write `delivery_total(price, delivery_fee = 250)` that returns their sum, and call it both ways.
3. In a comment, state the argument order convention from the lesson (data first, settings next, `...` last).

## Exercise 2 - Fix the broken function (Easy)

```r
double_if_big <- function(x) {
  if (x > 100) {
    x * 2
  }
}
```

1. Call `double_if_big(150)` and `double_if_big(50)`, and explain in a comment what the second call returns and why nothing prints.
2. Fix the function so both calls return a number.
3. Rewrite it using an early `return()` instead of `else`.

## Exercise 3 - parse_cash_kes from scratch (Medium)

Start from this starter vector from the survey export:

```r
cash_text <- c("15,000", " 2,500 ", "", NA, "48,750")
```

1. Clean it step by step at the console: `trimws()`, then `gsub(",", "", x, fixed = TRUE)`, then `dplyr::if_else(x == "", NA_character_, x)`, then `as.numeric()`.
2. Wrap the four steps into `parse_cash_kes(x)` and confirm it returns `15000 2500 NA NA 48750` on the starter vector.
3. Add `stopifnot(is.character(x) || is.numeric(x))` and an early `return()` for numeric input.
4. Give the function a roxygen block with `@param` and `@return`.

## Exercise 4 - recode_neg_zero, twice (Medium)

1. Write `naive_clamp <- function(x) pmax(x, 0, na.rm = TRUE)` and run it on `c(15000, -0.0, 2500, NA)`. Note what happened to the `NA`.
2. Write `recode_neg_zero(x)` that uses `pmax(x, 0, na.rm = TRUE)` but restores missing values afterwards, and confirm the `NA` survives.
3. Add `stopifnot(is.numeric(x))` and test it on `c("15000")`, reading the error.

## Exercise 5 - summarize_county (Medium)

1. Load the survey: `readr::read_csv(file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))`.
2. Write `summarize_county(df, county_name)` as in the lesson, with `stopifnot()` validation and `parse_cash_kes()` from Exercise 3 inside.
3. Run it on `"Kilifi"` and print the one-row tibble.
4. Use `map()` over the unique county names plus `list_rbind()` to build the full county table, and confirm it has one row per county in the file.

## Exercise 6 - country_series with guard rails (Medium)

1. Load gapminder: `source(file.path("data", "gapminder", "load_data.R"))`.
2. Write `country_series(df, country_name)` with `stopifnot()` for the data frame, the needed columns, and the name type, plus a `stop()` when no rows match.
3. Run it for `"Kenya"`, confirm `nrow()` is 12, and confirm `range(year)` is `1952` to `2007`.
4. Wrap a misspelled call, `country_series(gapminder, "Kenyya")`, in `tryCatch()` and print the error message.

## Exercise 7 - Assemble the toolkit (Hard)

1. Write `clean_binti_cash(df)`: validate with `stopifnot()` that `cash_amount_kes` is a column, then return the data frame with a new `cash_clean` column built from `recode_neg_zero(parse_cash_kes(cash_amount_kes))`.
2. Run it on the survey, then summarize `sum(cash_clean, na.rm = TRUE)` by `county` with `group_by()` and `summarize()`.
3. Document `clean_binti_cash()` with a roxygen block (`@param`, `@return`, `@examples`).
4. In comments, name the one function from this module you would most want to keep for Module 10 and say why.
