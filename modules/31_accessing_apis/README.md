# Module 31 - Accessing APIs from R

**Estimated time:** 3-6 hours
**Prerequisites:** Module 30 (Automated reporting: parameterized R Markdown)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain what an API is and walk through a request/response cycle: endpoints, query parameters, status codes, JSON, rate limits, and authentication.
2. Assemble httr2 requests with `request()`, `req_url_query()`, and `req_user_agent()`, and perform them with `req_perform()`.
3. Inspect an unfamiliar JSON response with `str()` and `names()` instead of hardcoding its structure.
4. Reshape the World Bank life expectancy response into a tidy tibble and plot the trend with ggplot2.
5. Protect network calls with `tryCatch()` and `httr2::req_error()` so an offline run prints a clear message and falls back to cached data instead of crashing.
6. Paginate with `per_page` and `page`, and read the metadata block to know how many requests a full download needs.
7. Handle API keys correctly with `Sys.getenv()` and a project `.Renviron` file, and never paste a key into a script or a commit.

## 1. What an API is

An API (application programming interface) is a URL that answers questions. Every conversation with one has the same four parts:

1. Request. You ask a server for something at an address called an endpoint, often with query parameters that refine the ask: `?format=json&per_page=300`.
2. Response. The server answers with a status code - 200 means fine, 4xx means your request was faulty, 5xx means the server stumbled - plus a body carrying the answer.
3. JSON. The body is usually JSON, a nested structure of named lists that R can read directly into lists and data frames.
4. Rules. Rate limits cap how often you may ask; some APIs require a key; politeness means identifying yourself and caching answers you already have.

This module's running example is an API that needs no key at all: the World Bank's indicator endpoint for life expectancy at birth in Kenya, `https://api.worldbank.org/v2/country/KEN/indicator/SP.DYN.LE00.IN`. It is the same series you projected in Module 26, fetched live instead of loaded from disk - exactly the skill an automated report from Module 30 needs when its data lives on a server rather than in the project folder.

## 2. JSON, the language of API responses

JSON stores data as nested objects and arrays. Two shapes cover most of what you will meet. An array of objects becomes a data frame; a named object becomes a list:

```
// a toy response: an array of objects
[
  {"date": "2021", "value": 61.1},
  {"date": "2022", "value": 61.5}
]
```

httr2 reads JSON for you. `resp_body_json(resp, simplifyVector = TRUE)` turns arrays of objects into data frames and nested objects into lists, using jsonlite under the hood. Without `simplifyVector = TRUE` you get deeply nested lists that are harder to reshape, so the simplified form is the default choice for tabular APIs like the World Bank's.

## 3. The httr2 workflow

The httr2 pipeline has four stages, and only the third touches the network:

```r
le_request <- request("https://api.worldbank.org/v2/country/KEN/indicator/SP.DYN.LE00.IN") |>
  req_url_query(format = "json", per_page = 300) |>
  req_user_agent("Kamama 2026 R course - teaching example")

le_request
#> <httr2_request> GET https://api.worldbank.org/v2/country/KEN/indicator/SP.DYN.LE00.IN?format=json&per_page=300
```

Read the pipeline line by line. `request()` stores the endpoint. `req_url_query()` appends the query string: `format = "json"` asks for JSON instead of XML, and `per_page = 300` comfortably exceeds the number of yearly records this indicator holds, so everything arrives in one request (the metadata block in section 5 lets you check). `req_user_agent()` tells the server who is asking - the polite thing to do on any public API, and one line you should keep in every request you build.

Printing the request proves a point: building a request is local work, a blueprint. Nothing is sent until `req_perform()` runs.

## 4. Perform and cache: the only network step

`req_perform()` is the one step that needs the internet, so it is the one step you wrap in `tryCatch()`:

```r
le_resp <- tryCatch(
  req_perform(le_request),
  error = function(e) {
    message("Could not reach the World Bank API: ", conditionMessage(e))
    NULL
  }
)

if (!is.null(le_resp)) {
  write(resp_body_string(le_resp),
        file.path("outputs", "kenya_life_expectancy_raw.json"))
}
#> online: the raw JSON is saved to outputs/ for offline reuse
#> offline: one clear message, no crash, and the script carries on
```

`resp_body_string()` gives the exact bytes the server sent, and base R's `write()` stores them one string per line - the JSON arrives as a single long line, which is fine for caching. The offline branch matters as much as the online one: a script that fetches data should degrade gracefully, print a clear message, and keep running on a cached copy or a clearly-labelled stand-in.

## 5. Inspecting an unfamiliar response

Never hardcode the shape of a response you have not inspected. The World Bank's answer is an unnamed list of two elements, and `str()` and `names()` are how you learn that:

```r
parsed <- resp_body_json(le_resp, simplifyVector = TRUE)

length(parsed)   # 2: an unnamed list, so we work by position
names(parsed)    # NULL: unnamed, hence [[1]] and [[2]] below

str(parsed[[1]])
#> element 1 is the metadata block: page, pages, per_page, total

names(parsed[[2]])
#> element 2 holds the records; date and value are what we need,
#> alongside the country and indicator labels each row carries
```

Element 1 is pagination metadata: which slice this is, how many slices exist, and the total number of records. Element 2 is the data: one record per year, with `date` and `value` among its columns. The discipline is always the same: `str()` first, then write extraction code against what you actually saw, not against what you assume.

## 6. From JSON to a tibble and a plot

JSON ships dates as text and missing values as `null` (which becomes NA), so conversions and a drop of incomplete rows come before any plot:

```r
wb_kenya <- tibble(
  year            = as.integer(parsed[[2]]$date),
  life_expectancy = as.numeric(parsed[[2]]$value)
) |>
  arrange(year) |>
  filter(!is.na(life_expectancy))

head(wb_kenya, 3)
#> the earliest years with a recorded value (computed)

ggplot(wb_kenya, aes(x = year, y = life_expectancy)) +
  geom_line(linewidth = 1, colour = "steelblue") +
  labs(x = "Year", y = "Life expectancy at birth (years)",
       title = "Kenya: life expectancy at birth",
       subtitle = "Source: World Bank API v2, indicator SP.DYN.LE00.IN")
```

Three small conversions, three reasons: `as.integer()` because JSON dates are text, `as.numeric()` because values can be null, and `arrange(year)` because APIs rarely promise order. From here the tibble is ordinary tidy data - the reshaping skills of Module 15 apply unchanged.

## 7. Errors, offline runs, and cached data

httr2 raises an error the moment a response carries a non-2xx status, so a broken request fails loudly instead of handing you a confusing body. `req_error()` customizes that behaviour; giving it a `body` function attaches the API's own error message to the error you see:

```r
bad_request <- request("https://api.worldbank.org/v2/country/KEN/indicator/NOT.A.REAL.CODE") |>
  req_url_query(format = "json") |>
  req_user_agent("Kamama 2026 R course - teaching example") |>
  req_error(body = function(resp) resp_body_string(resp))

tryCatch(
  req_perform(bad_request),
  error = function(e) message("httr2 raised: ", conditionMessage(e))
)
#> the error message now carries the API's own explanation
```

For resilience, the module script layers three fallbacks around the same pipeline: if the network call succeeds, cache the raw JSON with `write()`; if it fails but the cache exists, parse the cache with `jsonlite::fromJSON()`; if there is no cache either, build a small clearly-labelled synthetic stand-in so the reshape-and-plot steps still run end to end. The stand-in is never presented as real data - the message says so out loud.

## 8. Polite usage and pagination

Three habits mark a polite client. Identify yourself with `req_user_agent()`. Throttle with `req_throttle()` so you never hammer a free public service. Retry transient failures with `req_retry()`, which backs off and tries again instead of giving up.

Pagination is the fourth habit: when one response would be too large, the API hands out slices, and `per_page` sets the slice size while `page` selects which slice you get:

```r
page_request <- request("https://api.worldbank.org/v2/country/KEN/indicator/SP.DYN.LE00.IN") |>
  req_url_query(format = "json", per_page = 20, page = 2) |>
  req_user_agent("Kamama 2026 R course - teaching example")
```

The metadata block from section 5 tells you how much is left: `page`, `pages`, and `total`. A full download is `ceiling(total / per_page)` requests, one per value of `page` from 1 to `pages` - a natural purrr loop, and with `per_page = 300` for this indicator the answer is a single request, which is why the lesson can skip the loop.

## 9. GET vs POST, and API keys in .Renviron

GET asks for data: parameters ride in the URL, responses can be cached, and every public data API in this course speaks GET. POST sends a body to the server - larger payloads, or actions with side effects. httr2 builds both the same way (`request() |> req_method("POST") |> req_body_json(...)`), so you will recognize the pattern when you meet it.

Authentication is the last piece of vocabulary. The World Bank needs no key; many APIs do, and a key is a secret that must never appear in a script or a commit. The pattern is always the same:

```
# .Renviron  (project root, never committed)
MY_API_KEY=the-real-key-goes-here
```

```r
my_key <- Sys.getenv("MY_API_KEY", unset = "")
nzchar(my_key)
#> FALSE until you add the key to .Renviron and restart R
```

`usethis::edit_r_environ()` opens the file for you. Module 33 turns "never commit `.Renviron`" into a hard rule with a `.gitignore` line to enforce it.

## Key Takeaways

- An API is a URL that answers questions: endpoint plus query parameters in, status code plus JSON out, rate limits and authentication rules around it.
- The httr2 pipeline is `request() |> req_url_query() |> req_perform() |> resp_body_json(simplifyVector = TRUE)`; only `req_perform()` touches the network.
- Inspect unfamiliar responses with `str()` and `names()` first: the World Bank answer is an unnamed list of two, metadata then records with `date` and `value`.
- Wrap `req_perform()` in `tryCatch()` and cache raw JSON with `write()`, so an offline run falls back to cached data or a clearly-labelled stand-in instead of crashing.
- Be a polite client: `req_user_agent()`, `req_throttle()`, `req_retry()`, and read `page`, `pages`, and `total` to paginate deliberately.
- Keys live in `.Renviron`, are read with `Sys.getenv()`, and are never pasted into scripts or committed to version control.

## Checklist before Module 32

- [ ] I can name the four parts of an API conversation and what the 2xx/4xx/5xx status families mean.
- [ ] I built the World Bank life expectancy request with httr2 and performed it successfully (or know exactly why it was skipped offline).
- [ ] I inspected the response with `str()` and `names()` and reshaped it into a tidy tibble with a year column.
- [ ] I plotted the trend with ggplot2 and saved the raw JSON to `outputs/` for offline reuse.
- [ ] I can explain what `req_error()` adds and how the offline fallback chain (network, cache, stand-in) works.
- [ ] I ran the exercises and checked my answers against the solutions.

**Next:** Module 32 - Databases and SQL from R, where data that outgrows memory moves into a real database that you query with SQL.

## Free YouTube video and hands-on practice

Open the [free Module 31 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-31-accessing-apis). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
