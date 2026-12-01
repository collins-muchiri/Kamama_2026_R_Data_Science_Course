# ============================================================
# Module 29 - Automation: scripts, purrr, scheduling
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(purrr)    # map, imap, reduce, pmap, walk2, safely
library(dplyr)
library(readr)
library(stringr)
library(tibble)

# ---- 1. The automation mindset ------------------------------

# A script is a robot that runs your analysis. The test: if you
# have performed the same steps by hand three times - download,
# clean, summarize, export, send - the fourth attempt belongs in
# a pipeline that runs without you.
#
# Automation changes the failure modes. A scheduled script
# cannot ask you questions, so it must:
# - log what it did (message() plus timestamps, section 3)
# - tolerate the failures it can (safely(), section 8)
# - write outputs to predictable places (outputs/, section 7)
# - start from a fixed working directory (the project root)

# ---- 2. The anatomy of a pipeline script --------------------

# Every pipeline in this course follows the same five stages,
# in the same order:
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
#
# Two ground rules never move: the working directory is the
# course project root (the folder that contains README.md), and
# every path is built with file.path() so the script works
# unchanged on Linux, macOS, and Windows.

# ---- 3. Logging with message() and timestamps ---------------

# print() displays a value, cat() writes raw text, and message()
# writes a diagnostic to stderr that shows up in the console and
# in redirected logs without polluting returned values.
# Diagnostics belong in message().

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

# ---- 4. map and imap: iteration that knows its names --------

source(file.path("data", "gapminder", "load_data.R"))

by_continent <- split(gapminder, gapminder$continent)

map_dbl(by_continent, \(df) mean(df$lifeExp))
#> five named means, one per continent (computed)

# imap() calls the function with BOTH the element and its name:
# names for a named list, integer positions for an unnamed vector.
imap_chr(by_continent, \(df, name) {
  paste0(name, ": ", nrow(df), " rows")
})
#> five labeled strings, each named by its continent (computed)

imap_chr(c("load", "process", "export"),
         \(step, i) paste0(i, ". ", step))
#> "1. load" "2. process" "3. export"

# ---- 5. reduce(): many things to one ------------------------

# reduce() folds a list into one value by applying a
# two-argument function between consecutive elements.

reduce(map(by_continent, nrow), `+`)
#> 1704: the five continent row counts folded into the full total

reduce(map(by_continent, nrow), `+`) == nrow(gapminder)
#> TRUE: split() partitions the rows, so nothing is lost or
#> double counted

reduce(map(by_continent, names), intersect)
#> the six columns every continent slice shares: country,
#> continent, year, lifeExp, pop and gdpPercap

# accumulate() is reduce()'s sibling: same folding, but it
# returns every intermediate step instead of only the last.

# ---- 6. pmap(): row-wise iteration over a parameter grid ----

# pmap() walks the rows of a data frame: one row, one job, with
# the function's argument names matching the columns.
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

# The column is named cont, NOT continent: if the column and the
# argument shared the name, filter(continent == continent) would
# compare the column with itself inside dplyr's data masking and
# silently match every row.
#
# Connections: walk2(x, y, f) is pmap(list(x, y), f) for two
# arguments, and pmap() scales to as many columns as the job
# table needs.

# ---- 7. Real batch jobs: per-county exports and summaries ---

# Job 1: one CSV per binti county into outputs/county/, with
# walk2() - the side-effect member of the family, chosen because
# writing files is the goal, not a return value. The compact
# cleaning below is the one Module 27 reconstructed from
# Module 14.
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

# Job 2: per-continent gapminder summaries with split() + map(),
# combined with list_rbind() and exported. The split-apply-
# combine shape from Module 08, now producing a table worth
# scheduling.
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
#> the summary table saved under outputs/

# ---- 8. Failing safely: safely(), possibly(), transpose() ----

# Batch jobs meet real failure. safely() wraps any function so
# that instead of stopping the run it returns list(result = ...,
# error = ...), with one of the two always NULL.

all_paths <- c(county_paths,
               file.path("outputs", "county", "not-a-county.csv"))

safe_read <- safely(\(p) read_csv(p, show_col_types = FALSE))

attempts <- map(all_paths, safe_read)
attempts[[1]]
#> list(result = <the county tibble>, error = NULL) (computed)

attempts[[length(all_paths)]]
#> list(result = NULL, error = <the cannot-open-file message>)
#> (computed)

# transpose() pivots a list of two-element lists into a
# two-element list of lists: all the results together, all the
# errors together.
parts <- transpose(attempts)

ok_files  <- discard(parts$result, is.null)
bad_files <- keep(parts$error, \(e) !is.null(e))

length(ok_files)
#> 5: the five county files read back cleanly

length(bad_files)
#> 1: the deliberately broken path

walk(bad_files, \(e) log_line("FAILED:", conditionMessage(e)))
#> one log line carrying the error text (computed)

# possibly() is the lighter alternative: substitute a default
# instead of catching the error as data.
maybe_read <- possibly(\(p) read_csv(p, show_col_types = FALSE),
                       otherwise = NULL)
maybe_read(file.path("outputs", "county", "not-a-county.csv"))
#> NULL instead of an error: useful when a default is enough

# A scheduled job should log its failures and finish, not die
# quietly at the first bad input.

# ---- 9. Scheduling: Rscript, cron, Task Scheduler, secrets --

# From the terminal, Rscript runs a script exactly as written,
# top to bottom, in a fresh session; the working directory is
# wherever you launch it from, which is why the project root
# matters.
#
#   Rscript modules/29_automation_and_purrr/29_automation_purrr.R
#
# On Linux/macOS, cron starts it on a schedule. Two details make
# the difference between a line that works and one that silently
# fails: absolute paths (cron starts in your home folder), and
# ">> file 2>&1" so stdout and stderr both reach the log.
#
#   # m  h  dom mon dow  command
#   30 6  *   *   1    Rscript /home/you/kamama-course/modules/29_automation_and_purrr/29_automation_purrr.R >> /home/you/kamama-course/outputs/cron.log 2>&1
#
# On Windows, Task Scheduler: Create Basic Task, pick a weekly
# trigger, choose "Start a program", put the full path to
# Rscript.exe (in your R installation's bin folder) under
# Program/script, the full path to this script under Add
# arguments, and the project root under "Start in" - the script
# resolves data/ and outputs/ relative to it. Run once by hand
# before trusting the schedule.

# Configuration lives in .Renviron, never in the script:
# machine-specific paths, database passwords, and API tokens go
# there (file.edit("~/.Renviron")), R reads it at startup, and
# .Renviron stays out of version control.
Sys.getenv("BINTI_DATA_DIR")
#> "" when unset; the stored path when set in .Renviron

data_dir <- Sys.getenv("BINTI_DATA_DIR", unset = "data")
read_csv(file.path(data_dir, "binti-rising",
                   "kobo-household-survey_synthetic_2026.csv"),
         show_col_types = FALSE)
#> the survey, read from the configured location or the default

# Done. Tick Module 29 in PROGRESS.md and move to the exercises.
