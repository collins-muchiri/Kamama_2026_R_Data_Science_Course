# Module 22 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(here)
library(rmarkdown)
library(dplyr)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
```

## Exercise 1 - Anatomy tour

```r
# Render the report the module script built:
report_path <- rmarkdown::render(
  input = file.path("outputs", "binti_county_summary.Rmd"),
  quiet = TRUE
)
report_path
#> "outputs/binti_county_summary.html"

file.exists(report_path)
#> [1] TRUE
```

The four YAML keys: `title` is the report headline, `author` the byline, `date` the dated stamp (computed by inline `r Sys.Date()`, so it refreshes on every render), and `output` the format Pandoc produces. The chunks in order are `setup` (`include = FALSE`, sets document-wide defaults), `read-data` (`include = FALSE`, loads the CSV), `county-table` (no overrides), `lead-time-plot` (overrides `fig.width` and `fig.height`), and `session-info` (no overrides). `render()` returns the output path, which `file.exists()` confirms.

## Exercise 2 - Chunk options

```r
# In outputs/binti_county_summary.Rmd:
#   - the plot chunk header becomes:
#     ```{r lead-time-plot, fig.width = 6, fig.height = 3.5}
#   - a new chunk is added:
#     ```{r show-code, echo = TRUE}
#     county_summary <- binti |>
#       group_by(county) |>
#       summarise(
#         submissions         = n(),
#         mean_household_size = mean(household_size),
#         .groups = "drop"
#       )
#     ```
# then re-render:
rmarkdown::render(
  input = file.path("outputs", "binti_county_summary.Rmd"),
  quiet = TRUE
)
```

With `echo = TRUE` the `show-code` chunk prints its code above its (empty) result in the report. `eval = FALSE` would display the code but never run it, so `county_summary` would not be created. `include = FALSE` would run the chunk and create `county_summary` but hide both the code and any output from the report.

## Exercise 3 - Inline code

```r
# Added to the report's prose:
# The mean household size across the export is
# `r round(mean(binti$household_size), 1)` people, and the longest
# recorded early-warning lead time is
# `r round(max(binti$lead_time_hours, na.rm = TRUE), 1)` hours.

binti <- readr::read_csv(here(
  "data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"
))
round(mean(binti$household_size), 1)
round(max(binti$lead_time_hours, na.rm = TRUE), 1)
```

The console values match the rendered sentence, which is the point: inline code runs the identical expression at knit time, so prose and data cannot drift apart. A hand-typed number becomes a defect the next time the CSV changes and someone re-knits - the report silently reports yesterday's figure with today's date.

## Exercise 4 - Paths with here

```r
csv_path <- here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
out_path <- here("outputs")

file.exists(csv_path)   # [1] TRUE
file.exists(out_path)   # [1] TRUE

identical(
  csv_path,
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
#> [1] TRUE from the project root
```

`here::here()` stays correct when R is opened from `outputs/`, because it anchors at the project root found by walking upward; `file.path()` only describes the route from wherever the working directory happens to be. When resolving the root, `here()` accepts markers including an `.Rproj` file, a `.here` file, a `.git` folder, and a DESCRIPTION file.

## Exercise 5 - The environment record

```r
si <- sessionInfo()

si$R.version$version.string   # your R version, e.g. "R version 4.3.x"
                              # (the exact patch number varies by machine)
length(si$otherPkgs)          # the number of loaded packages
names(si$otherPkgs)           # their names; "rmarkdown" and "here" appear
                              # because this exercise loaded them
```

`sessionInfo()` is a passive record: it names the R version and loaded packages but records no versions for packages attached only as dependencies and guarantees nothing about rebuildability. `renv::snapshot()` writes the exact versions of every package in the project library into `renv.lock`, and `renv::restore()` rebuilds precisely that library on another machine; the machinery earns its keep once a project has collaborators, a deployment, or a long shelf life.

## Exercise 6 - A second report from scratch

```r
rmd_lines <- c(
  "---",
  'title: "Gapminder 2007: a one-page report"',
  'author: "Kamama 2026 R Data Science Course"',
  'date: "`r Sys.Date()`"',
  "output: html_document",
  "---",
  "",
  "```{r setup, include = FALSE}",
  "knitr::opts_knit$set(root.dir = normalizePath('..'))",
  "knitr::opts_chunk$set(echo = FALSE, message = FALSE, warning = FALSE)",
  "library(dplyr)",
  "library(ggplot2)",
  "```",
  "",
  "```{r data, include = FALSE}",
  "source(file.path('data', 'gapminder', 'load_data.R'))",
  "gap_2007 <- gapminder |> filter(year == 2007)",
  "```",
  "",
  "The 2007 cross-section covers **`r nrow(gap_2007)` countries** on",
  "**`r nrow(dplyr::distinct(gapminder, continent))` continents**.",
  "",
  "```{r scatter, fig.width = 6, fig.height = 4.5}",
  "ggplot(gap_2007, aes(gdpPercap, lifeExp)) +",
  "  geom_point(alpha = 0.6) +",
  "  scale_x_log10() +",
  "  labs(x = 'GDP per capita (log10 scale)', y = 'Life expectancy') +",
  "  theme_bw()",
  "```",
  "",
  "```{r session-info}",
  "sessionInfo()",
  "```"
)

writeLines(rmd_lines, file.path("outputs", "gapminder_2007_report.Rmd"))

if (rmarkdown::pandoc_available()) {
  report_path <- rmarkdown::render(
    input = file.path("outputs", "gapminder_2007_report.Rmd"),
    quiet = TRUE
  )
  stopifnot("the gapminder report exists" = file.exists(report_path))
  message("Rendered: ", report_path)
} else {
  message("Pandoc unavailable; the .Rmd waits in outputs/ for a re-run.")
}
```

Every prose number is inline code so a data refresh changes the sentence automatically instead of silently going stale. The setup chunk needs the root-dir trick because `render()` knits in a fresh session rooted at the `.Rmd`'s own folder (`outputs/`), while the data lives one level up at the project root - the module script needed no such trick because it ran from the project root already.

## Where to go next

Tick Module 22 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 23.
