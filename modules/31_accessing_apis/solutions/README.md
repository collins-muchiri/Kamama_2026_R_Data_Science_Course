# Module 31 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1

```r
le_request <- request(le_url) |>
  req_url_query(format = "json", per_page = 300) |>
  req_user_agent(ua)

le_request
#> <httr2_request> GET https://api.worldbank.org/v2/country/KEN/indicator/SP.DYN.LE00.IN?format=json&per_page=300
```

The method is GET: parameters ride in the URL. `format = "json"` selects the response format and `per_page = 300` sets how many records arrive per slice. Printing the request is local work - it shows a blueprint, and nothing is sent until `req_perform()` runs.

## Exercise 2

```r
if (file.exists(le_cache)) {
  raw_text <- paste(readLines(le_cache), collapse = "\n")
  parsed   <- jsonlite::fromJSON(raw_text, simplifyVector = TRUE)

  length(parsed)      # 2
  str(parsed[[1]])    # the metadata block: page, pages, per_page, total
  names(parsed[[2]])  # the record columns, including date and value
} else {
  message("No cached response yet; run the lesson script while online.")
}
```

Element 1 is metadata and element 2 is the records. The response list is unnamed, so `names(parsed)` is NULL and position - `[[1]]`, `[[2]]` - is the only safe way in; inspecting with `str()` before writing extraction code is the lesson's discipline.

## Exercise 3

```r
pop_resp <- tryCatch(
  request(pop_url) |>
    req_url_query(format = "json", per_page = 300) |>
    req_user_agent(ua) |>
    req_perform(),
  error = function(e) {
    message("Could not reach the World Bank API: ", conditionMessage(e))
    NULL
  }
)

kenya_pop <- NULL
if (!is.null(pop_resp)) {
  write(resp_body_string(pop_resp), pop_cache)
  parsed_pop <- resp_body_json(pop_resp, simplifyVector = TRUE)
  kenya_pop <- tibble(
    year       = as.integer(parsed_pop[[2]]$date),
    population = as.numeric(parsed_pop[[2]]$value)
  ) |>
    arrange(year) |>
    filter(!is.na(population))

  head(kenya_pop, 3)
  nrow(kenya_pop)   # one row per year with a recorded value (computed)
}
```

The shape is identical to the lesson's life expectancy call - same API, different indicator code - which is the point: once you can read one World Bank response, you can read them all.

## Exercise 4

```r
if (!is.null(kenya_pop)) {
  ggplot(kenya_pop, aes(x = year, y = population)) +
    geom_line(linewidth = 1, colour = "darkgreen") +
    labs(
      x = "Year",
      y = "Population",
      title = "Kenya: total population",
      subtitle = "Source: World Bank API v2, indicator SP.POP.TOTL"
    )

  ggsave(file.path("outputs", "kenya_population_trend.png"),
         width = 7, height = 4, dpi = 150)
}
```

JSON ships dates as text and missing values as null (NA in R), so the tibble needed `as.integer()` and `as.numeric()` before ggplot2 could treat year as a number and population as a continuous axis.

## Exercise 5

```r
page_resp <- tryCatch(
  request(pop_url) |>
    req_url_query(format = "json", per_page = 20, page = 2) |>
    req_user_agent(ua) |>
    req_perform(),
  error = function(e) {
    message("Offline: skipping the pagination demonstration.")
    NULL
  }
)

if (!is.null(page_resp)) {
  page_json <- resp_body_json(page_resp, simplifyVector = TRUE)

  str(page_json[[1]])
  #> the metadata block: page = 2, plus pages and total (computed)
  nrow(page_json[[2]])
  #> 20 records: exactly one slice (computed)

  meta <- page_json[[1]]
  pages_needed <- ceiling(meta$total / meta$per_page)
  pages_needed
}
```

A loop over `seq_len(meta$pages)`, incrementing the `page` query parameter each time and stacking the parsed record frames, would fetch every slice. `per_page = 300` needed no loop in Exercise 3 because it exceeds the total number of yearly records, so the whole series fit in one slice - the metadata's `pages` value confirms it.

## Exercise 6

```r
fetch_indicator <- function(indicator_code, country_iso3, per_page = 300) {
  url <- paste0(
    "https://api.worldbank.org/v2/country/",
    country_iso3,
    "/indicator/",
    indicator_code
  )
  resp <- tryCatch(
    request(url) |>
      req_url_query(format = "json", per_page = per_page) |>
      req_user_agent(ua) |>
      req_perform(),
    error = function(e) {
      message("Could not reach the World Bank API: ", conditionMessage(e))
      NULL
    }
  )
  if (is.null(resp)) {
    return(NULL)
  }
  parsed <- resp_body_json(resp, simplifyVector = TRUE)
  tibble(
    year  = as.integer(parsed[[2]]$date),
    value = as.numeric(parsed[[2]]$value)
  ) |>
    arrange(year) |>
    filter(!is.na(value))
}

le_tbl  <- fetch_indicator("SP.DYN.LE00.IN", "KEN")
pop_tbl <- fetch_indicator("SP.POP.TOTL",    "KEN")

if (!is.null(le_tbl) && !is.null(pop_tbl)) {
  combined <- le_tbl |>
    inner_join(pop_tbl, by = "year",
               suffix = c("_life_expectancy", "_population")) |>
    pivot_longer(
      cols      = c(value_life_expectancy, value_population),
      names_to  = "indicator",
      values_to = "measurement"
    )

  ggplot(combined, aes(x = year, y = measurement)) +
    geom_line(linewidth = 1, colour = "steelblue") +
    facet_wrap(~ indicator, scales = "free_y") +
    labs(
      x = "Year",
      y = NULL,
      title = "Kenya: life expectancy and total population",
      subtitle = "Source: World Bank API v2"
    )
}
```

If the API required a key, the request would grow one header line - `req_headers("X-Api-Key" = my_key)` - where `my_key <- Sys.getenv("MY_API_KEY")` is read from `.Renviron`; the function must never print or return the key, because anything printed can end up in a console log, a report, or a commit.

## Where to go next

Tick Module 31 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 32.
