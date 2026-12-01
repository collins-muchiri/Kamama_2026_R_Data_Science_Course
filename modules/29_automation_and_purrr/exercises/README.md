# Module 29 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(purrr)    # map, imap, reduce, pmap, walk2, safely
library(dplyr)
library(readr)
library(stringr)
library(tibble)

source(file.path("data", "gapminder", "load_data.R"))

log_line <- function(...) {
  message("[", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "] ", ...)
}

survey_raw <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

survey <- survey_raw |>
  filter(!duplicated(submission_id)) |>
  mutate(
    cash_amount_kes = as.numeric(str_remove_all(cash_amount_kes, ",")),
    girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE),
    across(c(early_warning_received, early_action_cash_received,
             school_materials_lost, school_disrupted),
           ~ .x == "yes")
  )
```

## Exercise 1 - A stage-aware logger (Easy)

1. Extend the lesson's helper: write `log_stage <- function(stage, ...) ` that calls `log_line()` but prefixes the stage name in capital letters, so `log_stage("load", "gapminder read")` produces a line shaped like `[<timestamp>] LOAD: gapminder read`.
2. Call it three times, once each for the setup, load, and export stages, with a short detail message of your own.
3. Build the path of today's log file, `outputs/pipeline-run_YYYYMMDD.log` with the date from `format(Sys.time(), "%Y%m%d")`, and print it.

## Exercise 2 - The map family, warmed up (Easy)

1. Build `by_continent <- split(gapminder, gapminder$continent)`.
2. Produce three vectors with the typed maps: `map_dbl()` for each continent's mean `lifeExp`, `map_int()` for each continent's number of distinct countries, and `map_lgl()` for whether each continent has any missing `lifeExp`.
3. In a comment, say what type each of the three calls returns and why the typed variant is safer than a plain `map()` here.

## Exercise 3 - imap builds the manifest (Medium)

1. Define `binti_counties <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")`.
2. Build the five export paths with `map_chr()`, each of the form `outputs/county/<slug>-households_binti_2026.csv` where `<slug>` is the county name lowercased with spaces replaced by hyphens.
3. Use `imap_chr()` over `binti_counties` to build a manifest: one string per county of the form `"N. County: <slug>-households_binti_2026.csv"`, with N the position.
4. Print the manifest and add a comment on what `imap()` contributed that `map_chr()` could not.

## Exercise 4 - reduce as an integrity check (Medium)

1. Verify the gapminder split: show that `reduce(map(by_continent, nrow), \`+\)` equals `nrow(gapminder)` and returns `TRUE` when compared.
2. Verify the columns: use `reduce(map(by_continent, names), intersect)` and confirm the six shared column names.
3. Run the same row-count check on the survey, splitting `survey` by `county` instead of continent.
4. In a comment, describe a concrete mistake in a batch export that this check would catch, and what would happen to the total if one county's file lost rows.

## Exercise 5 - pmap over a parameter grid (Medium)

1. Build a task tibble `window_tasks` with columns `cont`, `start`, and `end` holding three jobs: Africa 1952-1977, Europe 1972-1997, Oceania 1992-2007.
2. Run `pmap_dbl()` over the grid to compute each window's mean `lifeExp`, naming the function arguments exactly like the columns.
3. Attach the results to the task tibble as a new column `window_mean` so each row shows its parameters beside its result.
4. In a comment, explain why the column is named `cont` and not `continent`, and what would happen to `filter(continent == continent)` if they shared a name.

## Exercise 6 - A tolerant batch export, then a schedule (Hard)

1. Create `outputs/county/` with `dir.create()` (harmless if it exists) and export one CSV per county with `walk2()`, logging each file with `log_line("Exported", nrow(county_df), "households for", county)` inside the loop.
2. Build `all_paths`: the five export paths plus one deliberately broken path, `file.path("outputs", "county", "not-a-county.csv")`.
3. Read them all back with a `safely()`-wrapped `read_csv()` and `map()`, then `transpose()` the attempts; use `discard()` and `keep()` to separate `ok_files` from `bad_files`, and print `length()` for each (expect 5 and 1, by construction).
4. Build a status tibble with columns `path`, `status` (`"ok"` or `"failed"`), and `n_rows` (`NA` for the failed attempt), and log each failure with `log_line("FAILED:", conditionMessage(e))` inside a `walk()`.
5. Close the exercise with a comment containing the cron line you would use to run this export every Monday at 06:30, with the five fields labeled in a comment above it, and a second comment naming the two details that make cron lines fail silently.
