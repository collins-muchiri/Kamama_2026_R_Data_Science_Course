# ============================================================
# Module 31 - Accessing APIs
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("httr2")     # run once, first time only
library(httr2)
# install.packages("jsonlite")  # run once, first time only
library(jsonlite)
# install.packages("dplyr")     # run once, first time only
library(dplyr)
# install.packages("tibble")    # run once, first time only
library(tibble)
# install.packages("ggplot2")   # run once, first time only
library(ggplot2)

# ---- 1. What an API is --------------------------------------

# An API (application programming interface) is a URL that answers
# questions. Every conversation has the same four parts:
#
# - REQUEST:  you ask a server for something at an address called
#             an endpoint, often with query parameters such as
#             ?format=json&per_page=300
# - RESPONSE: the server answers with a status code (2xx = fine,
#             4xx = your request was faulty, 5xx = it stumbled)
#             plus a body carrying the answer
# - JSON:     the body is usually JSON - nested objects and arrays
#             that R reads into lists and data frames
# - RULES:    rate limits cap how often you may ask; some APIs
#             need a key; politeness means identifying yourself
#             and caching what you already fetched
#
# This module's real example needs no key at all: the World Bank
# indicator endpoint for life expectancy at birth (total years)
# in Kenya, the same series you projected in Module 26.

dir.create("outputs", recursive = TRUE, showWarnings = FALSE)

# ---- 2. Building the request --------------------------------

le_url     <- "https://api.worldbank.org/v2/country/KEN/indicator/SP.DYN.LE00.IN"
ua_string  <- "Kamama 2026 R course - teaching example"
cache_path <- file.path("outputs", "kenya_life_expectancy_raw.json")

le_request <- request(le_url) |>
  req_url_query(format = "json", per_page = 300) |>
  req_user_agent(ua_string)

le_request
#> <httr2_request> GET https://api.worldbank.org/v2/country/KEN/indicator/SP.DYN.LE00.IN?format=json&per_page=300

# Reading the pipeline: request() stores the endpoint;
# req_url_query() appends ?format=json&per_page=300 (JSON instead
# of XML, and a page size that comfortably exceeds the number of
# yearly records this indicator holds, so one request is enough -
# check the total in the metadata block later); req_user_agent()
# tells the server who is asking, which is the polite thing to do
# on any public API.
#
# IMPORTANT: building a request touches no network. Only
# req_perform() actually talks to the server.

# ---- 3. Performing the request (guarded by tryCatch) --------

# req_perform() is the only step that needs the internet, so it
# is the one step wrapped in tryCatch(): an offline run prints a
# clear message and the script continues instead of crashing.

le_resp <- tryCatch(
  req_perform(le_request),
  error = function(e) {
    message("Could not reach the World Bank API.")
    message("Reason: ", conditionMessage(e))
    message("Continuing with the cached copy if one exists,")
    message("otherwise with a clearly-labelled synthetic stand-in.")
    NULL
  }
)
#> online: a response object (print(le_resp) shows the status)
#> offline: the four messages above, then the script carries on

raw_json <- NULL
if (!is.null(le_resp)) {
  raw_json <- resp_body_string(le_resp)
  write(raw_json, cache_path)
  message("Raw JSON saved to ", cache_path)
}
#> the exact bytes the server sent, now on disk for offline reuse

# write() writes one element per line; the raw JSON is a single
# string, so the cache file holds one long line. That is fine for
# caching: jsonlite reads it back verbatim.

# ---- 4. Inspecting the JSON structure -----------------------

# Never hardcode the shape of an unfamiliar response. Inspect it
# with str() and names() first, then write extraction code
# against what you actually saw.

parsed <- NULL
if (!is.null(raw_json)) {
  parsed <- resp_body_json(le_resp, simplifyVector = TRUE)
} else if (file.exists(cache_path)) {
  message("Offline, but a cached copy exists; reusing it.")
  raw_json <- paste(readLines(cache_path), collapse = "\n")
  parsed <- jsonlite::fromJSON(raw_json, simplifyVector = TRUE)
}

if (is.null(parsed)) {
  message("No cached copy either: building a synthetic stand-in.")
  message("The values below are NOT real data. They exist only so")
  message("the rest of the pipeline can run end to end offline.")
  parsed <- list(
    list(page = 1, pages = 1, per_page = 300, total = 5),
    data.frame(
      date  = as.character(2021:2025),
      value = round(seq(60, 62, length.out = 5), 1)
    )
  )
}

length(parsed)   # 2: an unnamed list, so we work by position
names(parsed)    # NULL: unnamed, hence [[1]] and [[2]] below

str(parsed[[1]])
#> element 1 is the metadata block: page, pages, per_page, total

names(parsed[[2]])
#> element 2 holds the records; look for date and value among the
#> column names (the World Bank also ships country and indicator
#> labels alongside each record)

wb_meta <- parsed[[1]]
wb_data <- parsed[[2]]

wb_meta$total
#> how many yearly records the API has for this indicator
#> (computed by the API; compare it against per_page)

# ---- 5. From JSON to a tibble and a plot --------------------

# JSON ships dates as text and missing values as null (which
# becomes NA), so conversions come before any plot.

wb_kenya <- tibble(
  year            = as.integer(wb_data$date),
  life_expectancy = as.numeric(wb_data$value)
) |>
  arrange(year)

sum(is.na(wb_kenya$life_expectancy))
#> the number of years with no recorded value (computed)

wb_kenya <- wb_kenya |> filter(!is.na(life_expectancy))

head(wb_kenya, 3)
#> the earliest years with a recorded value (computed)

nrow(wb_kenya)
#> one row per year the API returned a value for (computed)

# data_is_real is FALSE only when we parsed the synthetic stand-in;
# the plot below runs either way, but only real data gets saved.
data_is_real <- !is.null(le_resp) || file.exists(cache_path)

ggplot(wb_kenya, aes(x = year, y = life_expectancy)) +
  geom_line(linewidth = 1, colour = "steelblue") +
  labs(
    x = "Year",
    y = "Life expectancy at birth (years)",
    title = "Kenya: life expectancy at birth",
    subtitle = "Source: World Bank API v2, indicator SP.DYN.LE00.IN"
  )
#> an upward trend line - or, on the synthetic stand-in, a short
#> clearly-artificial series instead

if (data_is_real) {
  ggsave(file.path("outputs", "kenya_life_expectancy_trend.png"),
         width = 7, height = 4, dpi = 150)
  message("Trend plot saved to outputs/.")
} else {
  message("Plot not saved: it would contain synthetic demo data.")
}

# ---- 6. A deliberate error and req_error() ------------------

# httr2 turns any non-2xx status into an error automatically, so
# a broken request fails loudly instead of handing you a confusing
# body. req_error() customizes that: with a `body` function it
# attaches the API's own error message to the error you see.

bad_request <- request(
  "https://api.worldbank.org/v2/country/KEN/indicator/NOT.A.REAL.CODE"
) |>
  req_url_query(format = "json") |>
  req_user_agent(ua_string) |>
  req_error(body = function(resp) resp_body_string(resp))

if (!is.null(le_resp)) {
  tryCatch(
    req_perform(bad_request),
    error = function(e) {
      message("The server answered with an error status, and httr2")
      message("raised it before our code could touch the body:")
      message(conditionMessage(e))
    }
  )
  #> when the server answers with an error status, httr2 raises
  #> an error whose message now includes the API's explanation
} else {
  message("Offline: skipping the deliberate-error demonstration.")
}

# ---- 7. Polite usage and pagination -------------------------

# Three habits mark a polite API client:
# - identify yourself (req_user_agent(), already done)
# - throttle: req_throttle() caps requests per period so you do
#   not hammer a free public service
# - retry: req_retry() backs off and retries transient failures
#
# Pagination: when one response would be too large, the API hands
# out slices. per_page sets the slice size and page selects which
# slice; the metadata block tells you how many slices exist.

page_request <- request(le_url) |>
  req_url_query(format = "json", per_page = 20, page = 2) |>
  req_user_agent(ua_string)

if (!is.null(le_resp)) {
  page_resp <- tryCatch(req_perform(page_request), error = function(e) NULL)
  if (!is.null(page_resp)) {
    page_json <- resp_body_json(page_resp, simplifyVector = TRUE)
    str(page_json[[1]])
    #> the metadata block: page = 2, plus pages and total (computed)
    nrow(page_json[[2]])
    #> 20 records: exactly one slice (computed)
    #
    # A full download is ceiling(total / per_page) requests, one
    # per value of page from 1 to pages - a natural purrr loop,
    # and with per_page = 300 this indicator needs only one.
  }
} else {
  message("Offline: skipping the pagination demonstration.")
}

# ---- 8. GET vs POST -----------------------------------------

# GET asks FOR data: parameters ride in the URL, responses can be
# cached, and every public data API in this course speaks GET.
# POST sends a body TO the server - larger payloads, or actions
# with side effects. httr2 builds both the same way:

post_request <- request("https://httpbin.org/post") |>
  req_method("POST") |>
  req_body_json(list(county = "Turkana", month = format(Sys.Date())))

post_request
#> a POST request carrying a JSON body - built, not performed

# ---- 9. API keys via Sys.getenv() and .Renviron -------------

# The World Bank needs no key. Many APIs do, and a key is a
# secret: it must never appear in a script or a commit.
#
# The pattern:
# 1. Open .Renviron in the project root (usethis::edit_r_environ()).
# 2. Add one line per key, e.g.  MY_API_KEY=the-real-key
# 3. Restart R, then read the key WITHOUT printing it anywhere:

my_key <- Sys.getenv("MY_API_KEY", unset = "")
nzchar(my_key)
#> FALSE until you add the key to .Renviron

Sys.getenv("WORLD_BANK_KEY", unset = "(not needed for the World Bank)")
#> "(not needed for the World Bank)"

# Module 33 turns "never commit .Renviron" into a .gitignore rule.

# Done. Tick Module 31 in PROGRESS.md and move to the exercises.
