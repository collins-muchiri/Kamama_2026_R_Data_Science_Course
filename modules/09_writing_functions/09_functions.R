# ============================================================
# Module 09 - Writing functions
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(dplyr)
library(purrr)
library(readr)

# Both course datasets are loaded once; the functions in this
# module wrap them and are reused in later modules.
source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Why functions: the rule of three ---------------------
# Copy a block of code once, fine. Twice, suspicious. The third
# time you are about to paste it, stop and write a function.

# ---- 2. Anatomy of a function --------------------------------
standardize <- function(x) {
  (x - mean(x, na.rm = TRUE)) / sd(x, na.rm = TRUE)
}
standardize(c(2, 4, 6))   # -1 0 1
formals(standardize)      # $x
body(standardize)         # the expression inside the braces

# ---- 3. Defaults and argument order --------------------------
add_vat <- function(price, rate = 0.16) {
  price * (1 + rate)
}
add_vat(1000)               # 1160
add_vat(1000, rate = 0.08)  # 1080

# Convention: data arguments first, settings next, ... last.

# ---- 4. return() and early returns ---------------------------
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

# ---- 5. Input validation: stopifnot() and stop() -------------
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

# ---- 6. The ellipsis: passing ... along ----------------------
format_kes <- function(x, ...) {
  paste0("KES ", format(x, big.mark = ",", ...))
}
format_kes(1250000)                 # "KES 1,250,000"
format_kes(1250000.5, nsmall = 1)   # "KES 1,250,000.5"

# ---- 7. Scope and pure functions -----------------------------
y <- 100
double_y <- function() {
  y <- y * 2   # a local copy; the global y is untouched
  y
}
double_y()   # 200
y            # 100

# A pure function reads only its inputs and returns only its
# outputs, with no side effects. Pure functions are easy to test
# and safe to reuse in any later module.

# ---- 8. Documenting with roxygen-style comments --------------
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

# ---- 9. Case study: a reusable toolkit -----------------------
# parse_cash_kes(), hardened to accept numbers as they sometimes
# arrive from readr (early-return pattern from section 4):
parse_cash_kes <- function(x) {
  if (is.numeric(x)) {
    return(as.numeric(x))
  }
  cleaned <- trimws(x)
  cleaned <- gsub(",", "", cleaned, fixed = TRUE)
  cleaned <- if_else(cleaned == "", NA_character_, cleaned)
  as.numeric(cleaned)
}

# recode_neg_zero(): clamp amounts at zero, preserving NAs.
# The naive pmax(x, 0, na.rm = TRUE) alone also turns NA into 0,
# because na.rm removes missing values before comparing, so the
# finished function restores them afterwards.
naive_clamp <- function(x) pmax(x, 0, na.rm = TRUE)
naive_clamp(c(15000, -0.0, 2500, NA))   # 15000 0 0 0: the NA became 0

recode_neg_zero <- function(x) {
  stopifnot(is.numeric(x))
  out <- pmax(x, 0, na.rm = TRUE)
  out[is.na(x)] <- NA_real_
  out
}
recode_neg_zero(c(15000, -0.0, 2500, NA))   # 15000 0 2500 NA

# summarize_county(): validate, filter, summarize, return a
# one-row tibble.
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

# country_series(): one country's full time series, validated.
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
nrow(kenya_series)     # 12: one row per survey year, 1952 to 2007
head(kenya_series, 3)  # first three rows of the series

tryCatch(
  country_series(gapminder, "Kenyya"),
  error = \(e) conditionMessage(e)
)
# "No rows in `df` for country: Kenyya"

# These four functions validate their inputs, do exactly one job
# each, and return early on exceptions. Later modules reuse them,
# which is the whole point of functions over copy-pasted code.

# Done. Tick Module 09 in PROGRESS.md and move to the exercises.
