# Module 09 - Writing functions

**Estimated time:** 5 hours
**Prerequisites:** Module 08 - Loops and iteration: for, while, apply family
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Recognize when repeated code has earned a function, using the rule of three.
2. Describe the anatomy of a function (arguments, body, return value) and inspect one with `formals()` and `body()`.
3. Write functions with sensible defaults and follow the argument order convention: data first, settings next, `...` last.
4. Use `return()` for early exits and structure checks before the happy path.
5. Validate inputs with `stopifnot()` and raise informative errors with `stop()`.
6. Pass options through to inner functions with the ellipsis `...`, and keep functions local and pure.
7. Document functions with roxygen-style `#'` comments, and assemble a small reusable toolkit for the course data.

By Module 08 you could apply the same pipeline to many groups. This module is about noticing that you have now written the same pipeline three times, and turning it into a function with a name, a contract, and a documentation block. Functions are how analysis code stops being a pile of scripts and becomes a toolkit you trust. The companion script is `09_functions.R`, and the end product is a set of small helpers over the binti-rising survey and gapminder that later modules will reuse.

## 1. Why functions: the rule of three

The rule of three is a working agreement with yourself: copying a block once is fine, twice is suspicious, and the third time you are about to paste it, stop and write a function. The payoff is not just fewer lines. A function gives a name to an idea, forces you to state what goes in and what comes out, and means the next bug fix happens in exactly one place. You have already met dozens of functions written by others; this module puts you on the other side of the parentheses.

## 2. Anatomy of a function

Every function has the same shape: `function(arguments) { body }`. The arguments are the names the caller fills in, the body is a sequence of expressions, and the value of the last expression is what the call returns:

```r
# install.packages("tidyverse")  # run once, first time only
library(dplyr)
library(purrr)
library(readr)

standardize <- function(x) {
  (x - mean(x, na.rm = TRUE)) / sd(x, na.rm = TRUE)
}
standardize(c(2, 4, 6))   # -1 0 1
formals(standardize)      # $x
body(standardize)         # the expression inside the braces
```

`standardize()` has one argument and no side effects: calling it changes nothing except the value it hands back. Most of your functions should look like that.

## 3. Defaults and argument order

Arguments can carry defaults, which make the common case effortless and the special case possible:

```r
add_vat <- function(price, rate = 0.16) {
  price * (1 + rate)
}
add_vat(1000)               # 1160
add_vat(1000, rate = 0.08)  # 1080
```

As your functions grow, keep the argument list in a conventional order that readers can rely on: data arguments first, settings and options next, and the catch-all `...` last. A caller should be able to guess where the data goes without reading the signature.

## 4. return() and early returns

A function returns its last expression automatically, so many functions never call `return()` at all. `return()` earns its place for early exits: check the exceptional cases first, leave immediately, and keep the main path flat and readable:

```r
cash_label <- function(amount) {
  if (is.na(amount)) {
    return(NA_character_)
  }
  if (amount <= 0) {
    return("invalid amount")
  }
  if (amount >= 50000) {
    return("large transfer")
  }
  "standard transfer"
}

cash_label(NA)      # NA
cash_label(-5)      # "invalid amount"
cash_label(60000)   # "large transfer"
cash_label(7500)    # "standard transfer"
```

Each guard handles one situation that needs no further computation, and the final line answers for everything that survived the guards.

## 5. Input validation: stopifnot() and stop()

A function that accepts anything will fail somewhere unhelpful. `stopifnot()` asserts conditions the caller must satisfy and stops with a clear message when they fail; `stop()` raises an error with a message you write yourself:

```r
mean_cash <- function(x) {
  stopifnot(is.numeric(x))
  mean(x, na.rm = TRUE)
}
# mean_cash(c("15000", "2500"))
# Error: is.numeric(x) is not TRUE

require_county <- function(county_name, valid_counties) {
  if (!county_name %in% valid_counties) {
    stop(county_name, " is not one of the survey counties", call. = FALSE)
  }
  county_name
}
require_county("Turkana", c("Turkana", "Kilifi"))   # "Turkana"

tryCatch(
  require_county("Nairobi", c("Turkana", "Kilifi")),
  error = \(e) conditionMessage(e)
)
# "Nairobi is not one of the survey counties"
```

The division of labor: `stopifnot()` for mechanical assertions about types and structure, `stop()` for domain rules worth explaining in words. The `call. = FALSE` keeps the message clean of function-call noise.

## 6. The ellipsis: passing ... along

The ellipsis collects arguments you did not name and hands them on to another function. It is how a wrapper stays future-proof: whatever options the inner function accepts, your function accepts too:

```r
format_kes <- function(x, ...) {
  paste0("KES ", format(x, big.mark = ",", ...))
}
format_kes(1250000)                 # "KES 1,250,000"
format_kes(1250000.5, nsmall = 1)   # "KES 1,250,000.5"
```

`format_kes()` knows nothing about `nsmall`; it simply forwards the ellipsis to `format()`. Place `...` last in the signature, per the convention from Section 3.

## 7. Scope and pure functions

Names created inside a function are local: they exist during the call and disappear after, leaving the global environment untouched:

```r
y <- 100
double_y <- function() {
  y <- y * 2   # a local copy; the global y is untouched
  y
}
double_y()   # 200
y            # 100
```

This is a feature to lean into. A pure function reads only its inputs, computes, and returns its outputs, with no side effects such as editing global variables or writing files. Pure functions are predictable: the same input always produces the same output, they are trivial to test, and they can be reused in any later module without surprises.

## 8. Documenting functions with roxygen-style comments

A function without documentation is a puzzle for future you. The roxygen style, lines starting with `#'`, sits directly above the function and records what it does, what each argument is, and what it returns:

```r
#' Convert cash text from a Kobo export into numbers
#'
#' Strips thousands separators (commas), trims whitespace, and
#' turns blank entries into NA.
#'
#' @param x A character vector of KES amounts, such as "15,000".
#' @return A numeric vector the same length as `x`.
#' @examples
#' parse_cash_kes(c("15,000", " 2,500 ", ""))
parse_cash_kes <- function(x) {
  cleaned <- trimws(x)
  cleaned <- gsub(",", "", cleaned, fixed = TRUE)
  cleaned <- if_else(cleaned == "", NA_character_, cleaned)
  as.numeric(cleaned)
}

parse_cash_kes(c("15,000", " 2,500 ", "", NA))   # 15000 2500 NA NA
```

In a script, `#'` lines are comments and R runs the file exactly as before; in a package, the roxygen2 package turns them into formal documentation pages. Writing them now costs seconds and saves minutes for the rest of the course.

## 9. Case study: a reusable toolkit for the course data

The module ends by assembling the toolkit you will carry into every later module. `parse_cash_kes()` gains one guard so it also accepts numbers exactly as readr sometimes delivers them, using the early-return pattern from Section 4:

```r
parse_cash_kes <- function(x) {
  if (is.numeric(x)) {
    return(as.numeric(x))
  }
  cleaned <- trimws(x)
  cleaned <- gsub(",", "", cleaned, fixed = TRUE)
  cleaned <- if_else(cleaned == "", NA_character_, cleaned)
  as.numeric(cleaned)
}
```

`recode_neg_zero()` clamps amounts at zero, because exported survey files occasionally carry a `-0.0`, which is numerically equal to zero but can travel with its minus sign through cleaning steps. The naive version has a trap worth meeting once:

```r
naive_clamp <- function(x) pmax(x, 0, na.rm = TRUE)
naive_clamp(c(15000, -0.0, 2500, NA))   # 15000 0 0 0: the NA became 0
```

Because `na.rm = TRUE` removes missing values before comparing, `pmax()` answers 0 for them. The finished function restores the missing values afterwards:

```r
recode_neg_zero <- function(x) {
  stopifnot(is.numeric(x))
  out <- pmax(x, 0, na.rm = TRUE)
  out[is.na(x)] <- NA_real_
  out
}

recode_neg_zero(c(15000, -0.0, 2500, NA))   # 15000 0 2500 NA
```

`summarize_county()` combines the toolkit with dplyr: validate, filter, summarize, return a one-row tibble:

```r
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
```

Applied to the survey file, one call yields a county profile, and `map()` over the county names (Module 08) yields the whole table:

```r
binti_survey <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

summarize_county(binti_survey, "Turkana")
# a one-row tibble computed from the file

county_summary_table <- binti_survey |>
  pull(county) |>
  unique() |>
  sort() |>
  map(\(nm) summarize_county(binti_survey, nm)) |>
  list_rbind()
county_summary_table
# one row per county in the file, five in total
```

The gapminder helper returns one country's full time series, validated up front and stopping with a helpful message when the country is not on file. Every country in gapminder appears in all 12 survey years, from 1952 to 2007 in steps of five, so a good series has exactly 12 rows:

```r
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
nrow(kenya_series)     # 12

tryCatch(
  country_series(gapminder, "Kenyya"),
  error = \(e) conditionMessage(e)
)
# "No rows in `df` for country: Kenyya"
```

Look at what the four functions share: each validates its inputs, each does exactly one job, each returns early on exceptions, and each is documented. These helpers are deliberately small because they are meant to be reused in later modules, which is the entire return on the investment you just made.

## Key Takeaways

- The rule of three: the third time you copy a block of code, turn it into a function.
- A function is arguments plus a body plus a returned value; the last expression is returned automatically, and `return()` is for early exits.
- Order arguments data first, settings next, `...` last, and give settings useful defaults.
- `stopifnot()` asserts mechanical preconditions; `stop()` raises domain errors with messages a human can act on.
- The ellipsis `...` forwards unnamed options to inner functions, keeping wrappers future-proof.
- Keep functions local and pure: names inside a function do not touch the global environment, and the same input should always give the same output.
- Document with `#'` roxygen-style lines: a one-line title, `@param`, `@return`, and a runnable example.

## Checklist before Module 10

- [ ] I can write a function with a default argument and call it with and without that argument.
- [ ] I have used an early `return()` to handle an exceptional input before the main path.
- [ ] I added `stopifnot()` validation to a function and confirmed it stops on bad input.
- [ ] My `parse_cash_kes()` handles commas, whitespace, blanks, `NA`, and numeric input.
- [ ] I built `summarize_county()` and a five-row county table with `map()` plus `list_rbind()`.
- [ ] My functions have `#'` documentation blocks, and I can explain what makes a function pure.

**Next:** Module 10 - Debugging and error handling, where you learn what to do when the functions you just wrote refuse to behave.

## Free YouTube video and hands-on practice

Open the [free Module 09 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-09-writing-functions). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
