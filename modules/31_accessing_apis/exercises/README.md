# Module 31 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(httr2)
library(jsonlite)
library(dplyr)
library(tibble)
library(ggplot2)
library(tidyr)

le_url     <- "https://api.worldbank.org/v2/country/KEN/indicator/SP.DYN.LE00.IN"
pop_url    <- "https://api.worldbank.org/v2/country/KEN/indicator/SP.POP.TOTL"
ua         <- "Kamama 2026 R course - teaching exercise"
le_cache   <- file.path("outputs", "kenya_life_expectancy_raw.json")
pop_cache  <- file.path("outputs", "kenya_population_raw.json")

dir.create("outputs", recursive = TRUE, showWarnings = FALSE)
```

Exercises 3 to 5 perform real network requests; every one of them is written to degrade gracefully when offline, exactly as the lesson teaches.

## Exercise 1 - Build, print, do not send (Easy)

1. Build the World Bank request for `SP.DYN.LE00.IN`, country `KEN`, with `req_url_query(format = "json", per_page = 300)` and the polite user agent from the setup block. Print the request object.
2. Answer in comments: which HTTP method will be used, what each query parameter does, and why printing the request touched no network.

## Exercise 2 - Offline-safe cache inspection (Easy)

1. Write an `if`/`else` that, when `le_cache` exists, reads it, parses it with `jsonlite::fromJSON(raw_text, simplifyVector = TRUE)`, and prints `length(parsed)`, `str(parsed[[1]])`, and `names(parsed[[2]])`; when the cache is missing, prints an informative message instead.
2. Answer in comments: which element holds the metadata and which holds the records, and why the code uses `[[1]]` and `[[2]]` rather than `$names`.

## Exercise 3 - Fetch the population indicator (Medium)

1. Build and perform (inside `tryCatch()`) the request for `pop_url` from the setup block, with `per_page = 300` and the polite user agent.
2. On success: save the raw JSON to `pop_cache` with `write()`, then build `kenya_pop`, a tibble with columns `year = as.integer(...$date)` and `population = as.numeric(...$value)` from the records element, arranged by year, with NA values dropped; print `head(kenya_pop, 3)` and `nrow(kenya_pop)`.
3. On failure: print a clear message and set `kenya_pop <- NULL`, so the next exercise can react.

## Exercise 4 - Plot the population trend (Medium)

1. If `kenya_pop` is not NULL, draw `ggplot(kenya_pop, aes(year, population)) + geom_line(linewidth = 1, colour = "darkgreen")` with axis labels, a title, and a source subtitle.
2. Save it with `ggsave(file.path("outputs", "kenya_population_trend.png"), width = 7, height = 4, dpi = 150)`, but only when the data is real (not NULL).
3. Answer in comments: why the `as.integer()` and `as.numeric()` conversions were needed before plotting.

## Exercise 5 - Pagination arithmetic (Medium)

1. Build the request for `pop_url` with `req_url_query(format = "json", per_page = 20, page = 2)` and the polite user agent, and perform it inside `tryCatch()`.
2. When it succeeds, print `str(parsed[[1]])` on the metadata element and `nrow(parsed[[2]])` on the records element.
3. Compute `pages_needed <- ceiling(total / per_page)` from the metadata and print it. Answer in comments: what a loop over `seq_len(pages)` would do, and why `per_page = 300` needed no loop in Exercise 3.

## Exercise 6 - A reusable fetch_indicator() (Hard)

1. Write `fetch_indicator(indicator_code, country_iso3, per_page = 300)`: it builds the full World Bank request (`.../v2/country/<country_iso3>/indicator/<indicator_code>`) with `paste0()`, adds the polite user agent, performs with `tryCatch()`, and on success returns a tibble with `year` and `value` columns (arranged, NA rows dropped); on failure it prints a clear message and returns NULL.
2. Run it for `SP.DYN.LE00.IN` and `SP.POP.TOTL`, both for Kenya, storing the results as `le_tbl` and `pop_tbl`.
3. If both are non-NULL, `inner_join()` them by `year`, pivot to long form with `tidyr::pivot_longer()` on the two value columns, and plot one facet per indicator with `facet_wrap(~ indicator, scales = "free_y")` and `geom_line(linewidth = 1)`.
4. In a comment: where `Sys.getenv()` would slot into `fetch_indicator()` if this API required a key, and why the key must never be printed inside the function.
