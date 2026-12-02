# Module 29 - Automation: scripts, purrr, scheduling

**Estimated time:** 3-6 hours
**Prerequisites:** Module 28 (Model interpretability)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain the automation mindset and name the five stages every pipeline script shares: setup, load, process, export, and log.
2. Write scripts that run top-to-bottom in a fresh session from the project root, with every path built through `file.path()`.
3. Log a run with `message()` and `format(Sys.time())` timestamps, wrapped in a reusable `log_line()` helper.
4. Choose the right purrr tool for each repetition: the typed `map()` variants, `imap()` for named iteration, `reduce()` to fold a list into one value, `pmap()` for row-wise iteration over a parameter tibble, and `walk2()` for side effects.
5. Export one CSV per binti county into `outputs/county/` with `walk2()` and `write_csv()`, and compute per-continent gapminder summaries with `split()` plus `map()`.
6. Keep one bad input from sinking a batch job with `safely()`, `possibly()`, and the `safely()` plus `transpose()` pattern.
7. Run a script unattended with `Rscript`, schedule it with cron or Windows Task Scheduler, and keep secrets in `.Renviron` with `Sys.getenv()`.

## 1. The automation mindset

A script is a robot that runs your analysis. You have been writing them since Module 01, but there is a difference between a script that runs while you watch and a script that runs while you sleep. The test is simple: if you have performed the same steps by hand three times - download, clean, summarize, export, send - the fourth attempt belongs in a pipeline that runs without you.

Automation changes the failure modes. A script you watch can ask you questions and get answers; a scheduled script cannot, so it must log what it did, tolerate the failures it can tolerate, write its outputs to predictable places, and exit cleanly. Those four habits - logging, error tolerance, fixed paths, and a fixed working directory - are the substance of this module. The analyses of Modules 27 and 28 are worth rerunning; this module makes rerunning free.

## 2. The anatomy of a pipeline script

Every pipeline in this course follows the same five stages, in the same order. The fixed shape is what makes a script readable six months later and schedulable by a machine today. Two ground rules never move: the working directory is the course project root, the folder that contains `README.md`, and every path is built with `file.path()` so the script works unchanged on Linux, macOS, and Windows.

```r
# The five stages, in order, at the top of every pipeline script:
#
# ---- setup ----
#   libraries, options, and helper functions (log_line(), paths)
# ---- load ----
#   every input read with an explicit file.path() from data/
# ---- process ----
#   the analysis: transforms, models, summaries
# ---- export ----
#   results written under outputs/, never over data/
# ---- log ----
#   message() lines recording what ran, when, and what was made
```

## 3. Logging with message() and timestamps

Logging is the difference between "the job failed last night" and "the job failed at 06:31 on the county export". R offers three output functions, and they are not interchangeable: `print()` returns and displays a value, `cat()` concatenates raw text, and `message()` writes a diagnostic to stderr that appears in the console and in redirected logs without polluting your returned values. Diagnostics belong in `message()`, which is why every log line here goes through it:

```r
# install.packages("tidyverse")  # run once, first time only
library(purrr)    # map, imap, reduce, pmap, walk2, safely
library(dplyr)
library(readr)
library(stringr)
library(tibble)

log_line <- function(...) {
  message("[", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "] ", ...)
}

log_line("Pipeline starting")
#> a bracketed timestamp, then the text (computed)

log_line("Exported", 5, "files to outputs/county")
#> the same shape, with the count folded into the line (computed)

stamp <- format(Sys.time(), "%Y%m%d")
file.path("outputs", paste0("pipeline-run_", stamp, ".log"))
#> outputs/pipeline-run_YYYYMMDD.log with today's date substituted
```

The helper passes `...` straight through, so a log line reads like a sentence and the timestamp arrives free. Timestamped file names serve a second purpose: they make each run's artifacts distinguishable from the previous run's, which matters the moment two runs share a folder.

## 4. map and imap: iteration that knows its names

Module 08 introduced the `map()` family; automation uses it constantly, so we revise it in its natural habitat. `split()` turns a data frame into a named list of pieces, and the typed maps turn that list into vectors with one element per piece. `imap()` is the addition worth learning now: it calls your function with both the element and its name, which is exactly what logging and labeling need.

```r
source(file.path("data", "gapminder", "load_data.R"))

by_continent <- split(gapminder, gapminder$continent)

map_dbl(by_continent, \(df) mean(df$lifeExp))
#> five named means, one per continent (computed)

imap_chr(by_continent, \(df, name) {
  paste0(name, ": ", nrow(df), " rows")
})
#> five labeled strings, each named by its continent (computed)

imap_chr(c("load", "process", "export"),
         \(step, i) paste0(i, ". ", step))
#> "1. load" "2. process" "3. export"
```

For a named list like `by_continent`, the second argument is the name; for an unnamed vector, it is the index, which is why the last example numbers its steps. Whenever you find yourself writing `paste0(name, ...)` inside a loop over names, `imap()` is the tool that was built for it.

## 5. reduce(): many things to one

`map()` produces many things; `reduce()` folds them back into one by applying a two-argument function between consecutive elements. Summing per-group counts and intersecting column sets are the two workhorse patterns:

```r
reduce(map(by_continent, nrow), `+`)
#> 1704: the five continent row counts folded into the full total

reduce(map(by_continent, nrow), `+`) == nrow(gapminder)
#> TRUE: split() partitions the rows, so nothing is lost or
#> double counted

reduce(map(by_continent, names), intersect)
#> the six columns every continent slice shares: country,
#> continent, year, lifeExp, pop and gdpPercap
```

The first line is also a data-integrity check in disguise: if a grouped export ever loses rows, the `reduce()` total stops matching `nrow()`. When you want the intermediate results of the folding rather than only the final one, `accumulate()` is `reduce()`'s sibling and returns every step.

## 6. pmap(): row-wise iteration over a parameter grid

`map2()` walks two vectors in step; `pmap()` generalizes this to walk the rows of a data frame, which makes it the natural engine for parameter grids: one row, one job, with the function's argument names matching the columns.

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

window_means
#> three means: average life expectancy inside each continent's
#> window (computed)
```

The column is deliberately named `cont` rather than `continent`: if the column and the function argument shared the name, `filter(continent == continent)` would compare the column with itself inside dplyr's data masking, silently matching every row. Two connections tie this section together: `walk2(x, y, f)` is `pmap(list(x, y), f)` for two arguments, and `pmap()` scales to as many columns as your job table needs.

## 7. Real batch jobs: per-county exports and per-continent summaries

Time to automate real work. The first job writes one CSV per binti county into `outputs/county/`, using `walk2()` - the side-effect member of the family, chosen because writing files is the goal, not a return value. The compact cleaning below is the same one Module 27 reconstructed from Module 14.

```r
survey_raw <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

survey <- survey_raw |>
  filter(!duplicated(submission_id)) |>          # keep the first upload
  mutate(
    cash_amount_kes = as.numeric(str_remove_all(cash_amount_kes, ",")),
    girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE),
    across(c(early_warning_received, early_action_cash_received,
             school_materials_lost, school_disrupted),
           ~ .x == "yes")
  )

binti_counties <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")

dir.create(file.path("outputs", "county"), showWarnings = FALSE,
           recursive = TRUE)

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

list.files(file.path("outputs", "county"))
#> five CSVs, one per county (computed)
```

The second job is the split-apply-combine shape from Module 08, now producing a summary table worth scheduling: per-continent gapminder statistics, built as a list with `split()` plus `map()`, combined with `list_rbind()`, and exported.

```r
gap_2007 <- gapminder |> filter(year == 2007)

continent_summaries <- split(gap_2007, gap_2007$continent) |>
  map(\(df) {
    summarise(
      df,
      continent    = unique(continent),
      n_countries  = n_distinct(country),
      mean_lifeexp = mean(lifeExp),
      median_gdp   = median(gdpPercap)
    )
  })

continent_summaries
#> a list of five one-row tibbles (computed)

continent_table <- list_rbind(continent_summaries)
continent_table
#> one five-row table, ready to export (computed)

write_csv(continent_table,
          file.path("outputs", "continent-summary-2007_gapminder_2026.csv"))
```

## 8. Failing safely: safely(), possibly(), and transpose()

Batch jobs meet real failure: a missing file, a misnamed export, a locked folder. `safely()` wraps any function so that instead of stopping the run it returns a two-element list, `result` and `error`, with one of them always NULL. Combined with `map()` and `transpose()`, that gives the standard batch pattern: attempt everything, then sort the successes from the failures as data.

```r
all_paths <- c(county_paths,
               file.path("outputs", "county", "not-a-county.csv"))

safe_read <- safely(\(p) read_csv(p, show_col_types = FALSE))

attempts <- map(all_paths, safe_read)
attempts[[1]]
#> list(result = <the county tibble>, error = NULL) (computed)

attempts[[length(all_paths)]]
#> list(result = NULL, error = <the cannot-open-file message>)
#> (computed)

parts <- transpose(attempts)

ok_files  <- discard(parts$result, is.null)
bad_files <- keep(parts$error, \(e) !is.null(e))

length(ok_files)
#> 5: the five county files read back cleanly

length(bad_files)
#> 1: the deliberately broken path

walk(bad_files, \(e) log_line("FAILED:", conditionMessage(e)))
#> one log line carrying the error text (computed)

maybe_read <- possibly(\(p) read_csv(p, show_col_types = FALSE),
                       otherwise = NULL)
maybe_read(file.path("outputs", "county", "not-a-county.csv"))
#> NULL instead of an error: useful when a default is enough
```

`transpose()` is the pivot that makes the pattern work: it turns a list of two-element lists into a two-element list of lists, so all the results sit together and all the errors sit together. Reach for `possibly()` when a sensible default exists and for `safely()` when you need to report what went wrong; a scheduled job should log its failures and finish, not die quietly at the first bad input.

## 9. Scheduling: Rscript, cron, Task Scheduler, and secrets

A pipeline only becomes infrastructure when something other than you starts it. From the terminal, `Rscript` runs a script exactly as written, top to bottom, in a fresh session; the working directory is wherever you launch it from, which is why the project root matters. On Linux and macOS, `cron` starts it on a schedule; on Windows, Task Scheduler does the same job through a point-and-click interface.

```bash
# From the project root (the folder that contains README.md):
Rscript modules/29_automation_and_purrr/29_automation_purrr.R

# Cron, edited with `crontab -e`. This line runs the pipeline at
# 06:30 every Monday and appends everything to a log:
# m  h  dom mon dow  command
30 6  *   *   1    Rscript /home/you/kamama-course/modules/29_automation_and_purrr/29_automation_purrr.R >> /home/you/kamama-course/outputs/cron.log 2>&1
```

Read the cron line field by field: minute, hour, day of month, month, day of week. Two details make the difference between a line that works and one that silently fails. Paths must be absolute, because cron starts in your home folder, not the project. And `>> file 2>&1` redirects standard output and then folds standard error into the same file, so your `message()` log lines survive the run. On Windows, the equivalent steps in Task Scheduler are: open Task Scheduler and choose Create Basic Task; name it and pick a weekly trigger with the day and time; choose "Start a program"; in "Program/script" put the full path to `Rscript.exe` inside your R installation's `bin` folder; in "Add arguments" put the full path to the script; and in "Start in" put the project root folder, because the script resolves `data/` and `outputs/` relative to it. Run it once by hand before trusting the schedule.

The last piece is configuration. A scheduled script must not hardcode machine-specific paths, database passwords, or API tokens. The convention is `.Renviron`: a plain text file in your home folder (or project) that R reads at startup, queried with `Sys.getenv()`.

```r
Sys.getenv("BINTI_DATA_DIR")
#> "" when unset; the stored path when set in .Renviron

data_dir <- Sys.getenv("BINTI_DATA_DIR", unset = "data")
read_csv(file.path(data_dir, "binti-rising",
                   "kobo-household-survey_synthetic_2026.csv"),
         show_col_types = FALSE)
#> the survey, read from the configured location or the default
```

Edit `.Renviron` with `file.edit("~/.Renviron")` or `usethis::edit_r_environ()`, add lines of the form `BINTI_DATA_DIR=/home/you/kamama-course/data`, and restart R so the change takes effect. Keep `.Renviron` out of version control: it is the one file in a project that is allowed to know your secrets, provided your scripts only ever ask for them with `Sys.getenv()`.

## Key Takeaways

- If you have done a task by hand three times, the fourth belongs in a script that runs top-to-bottom in a fresh session from the project root.
- `message()` with `format(Sys.time())` timestamps turns an unattended run into a story you can read afterward in the log.
- purrr has a shape for every repetition: `map()` for values, `imap()` for names, `reduce()` to fold many into one, `pmap()` for rows of a parameter grid, `walk2()` for side effects, and `safely()` plus `transpose()` for failure tolerance.
- Batch outputs belong under `outputs/` with predictable names, and one bad input should be logged as data, not stop the job.
- `Rscript`, cron or Task Scheduler, and `.Renviron` secrets turn a pipeline from something you run into something that runs.

## Checklist before Module 30

- [ ] I wrote a `log_line()` helper with a timestamp and used it inside a real export loop.
- [ ] I can say when to reach for `map()`, `imap()`, `reduce()`, `pmap()`, and `walk2()`, and why `walk2()` suits writing files.
- [ ] I exported one CSV per binti county into `outputs/county/` and a per-continent gapminder summary table.
- [ ] I ran a batch attempt with `safely()` and `transpose()` and watched a deliberately bad input fail without stopping the run.
- [ ] I sketched a cron line or Task Scheduler task for my own pipeline and know why paths are absolute and secrets live in `.Renviron`.

**Next:** Module 30 - Automated reporting: parameterized R Markdown, where the pipeline's outputs become documents that regenerate themselves for every county and every quarter.

## Free YouTube video and hands-on practice

Open the [free Module 29 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-29-automation-and-purrr). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
