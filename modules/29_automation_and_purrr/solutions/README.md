# Module 29 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1

```r
log_stage <- function(stage, ...) {
  log_line(paste0(toupper(stage), ":"), ...)
}

log_stage("setup", "libraries and helpers attached")
#> [<timestamp>] SETUP: libraries and helpers attached

log_stage("load", "gapminder and the binti survey read")
log_stage("export", "county CSVs written")

run_stamp <- format(Sys.time(), "%Y%m%d")
file.path("outputs", paste0("pipeline-run_", run_stamp, ".log"))
#> outputs/pipeline-run_YYYYMMDD.log with today's date substituted
```

Delegating to `log_line()` keeps the timestamp in exactly one place, and the `toupper(stage)` prefix turns the log into a scannable story with one keyword per stage. The `...` passes every detail through untouched.

## Exercise 2

```r
by_continent <- split(gapminder, gapminder$continent)

map_dbl(by_continent, \(df) mean(df$lifeExp))
#> five named doubles, one per continent (computed)

map_int(by_continent, \(df) n_distinct(df$country))
#> five named integers (computed)

map_lgl(by_continent, \(df) any(is.na(df$lifeExp)))
#> five FALSE values: gapminder carries no missing lifeExp values
```

The three calls return a double vector, an integer vector, and a logical vector respectively. The typed variants are safer than a plain `map()` because they fail loudly the moment a function returns the wrong type; a plain `map()` would silently hand back a list and let the error surface three steps later.

## Exercise 3

```r
binti_counties <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")

county_slug <- function(county) tolower(gsub(" ", "-", county))

county_paths <- map_chr(binti_counties, \(county) {
  file.path("outputs", "county",
            paste0(county_slug(county), "-households_binti_2026.csv"))
})
county_paths
#> five paths, one per county (computed)

manifest <- imap_chr(binti_counties, \(county, i) {
  paste0(i, ". ", county, ": ",
         county_slug(county), "-households_binti_2026.csv")
})
manifest
#> "1. Tana River: tana-river-households_binti_2026.csv", and the
#> same pattern for the other four counties
```

`map_chr()` can only see the element, so numbering the manifest would need a counter kept by hand. `imap()` supplies the position (or name) as the second argument, which is precisely the bookkeeping a manifest needs.

## Exercise 4

```r
reduce(map(by_continent, nrow), `+`) == nrow(gapminder)
#> TRUE

reduce(map(by_continent, names), intersect)
#> "country" "continent" "year" "lifeExp" "pop" "gdpPercap"

reduce(map(split(survey, survey$county), nrow), `+`) == nrow(survey)
#> TRUE
```

`split()` partitions the rows with no overlap and no gap, so the folded counts must sum to the full total, and `intersect()` over the slices' names returns the six columns every slice carries. If one county's export ever lost rows, the folded total would fall short of `nrow(survey)`, the comparison would turn FALSE, and the integrity check would catch the mistake before anyone shipped the files.

## Exercise 5

```r
window_tasks <- tibble(
  cont  = c("Africa", "Europe", "Oceania"),
  start = c(1952, 1972, 1992),
  end   = c(1977, 1997, 2007)
)

window_means <- pmap_dbl(window_tasks, \(cont, start, end) {
  gapminder |>
    filter(continent == cont, year >= start, year <= end) |>
    pull(lifeExp) |>
    mean()
})

window_tasks |>
  mutate(window_mean = window_means)
#> the task tibble with window_mean attached, one row per job
#> (computed)
```

`pmap()` matches the function's arguments to the tibble's columns and calls it once per row, so the parameters travel with the job and the results land beside them. The column is named `cont` because a column and an argument sharing the name `continent` would make `filter(continent == continent)` compare the column with itself inside dplyr's data masking, matching every row and giving all three windows the same all-countries mean.

## Exercise 6

```r
dir.create(file.path("outputs", "county"), showWarnings = FALSE,
           recursive = TRUE)

binti_counties <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")
county_slug <- function(county) tolower(gsub(" ", "-", county))

county_paths <- file.path(
  "outputs", "county",
  paste0(county_slug(binti_counties), "-households_binti_2026.csv")
)

walk2(binti_counties, county_paths, \(county, path) {
  county_df <- survey |> filter(county == county)
  write_csv(county_df, path)
  log_line("Exported", nrow(county_df), "households for", county)
})
#> five timestamped log lines, one per county file (computed)

all_paths <- c(county_paths,
               file.path("outputs", "county", "not-a-county.csv"))

safe_read <- safely(\(p) read_csv(p, show_col_types = FALSE))
attempts <- map(all_paths, safe_read)
parts <- transpose(attempts)

ok_files  <- discard(parts$result, is.null)
bad_files <- keep(parts$error, \(e) !is.null(e))

length(ok_files)
#> 5: the five county files read back cleanly

length(bad_files)
#> 1: the deliberately broken path

status_tbl <- tibble(
  path   = all_paths,
  status = if_else(map_lgl(parts$error, \(e) !is.null(e)), "failed", "ok"),
  n_rows = map_int(parts$result, \(df) if (is.null(df)) NA_integer_ else nrow(df))
)
status_tbl
#> six rows; the fake path shows "failed" with n_rows NA (computed)

walk(bad_files, \(e) log_line("FAILED:", conditionMessage(e)))
#> one log line carrying the cannot-open-file text (computed)
```

The export loop and the verification loop are deliberately separate: `walk2()` writes, `safely()` plus `transpose()` reads back and sorts successes from failures as data. The status tibble is the artifact a scheduled job would leave behind, and the failure log is what you would grep the morning after.

```r
# Cron line for Mondays at 06:30 (edit with `crontab -e`):
#   # m  h  dom mon dow  command
#   30 6  *   *   1    Rscript /home/you/kamama-course/modules/29_automation_and_purrr/29_automation_purrr.R >> /home/you/kamama-course/outputs/cron.log 2>&1
#
# The two details that make cron lines fail silently:
# relative paths, because cron starts in your home folder rather
# than the project, and swallowed output, because without
# ">> log 2>&1" the errors vanish with the run.
```

Absolute paths keep the job anchored no matter where cron starts, and the redirect turns an invisible failure into a log you can read.

## Where to go next

Tick Module 29 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 30.
