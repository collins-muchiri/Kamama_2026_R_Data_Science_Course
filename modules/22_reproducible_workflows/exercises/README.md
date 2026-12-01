# Module 22 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(here)
library(rmarkdown)
library(dplyr)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
```

Exercises 1 through 3 also use the report the module script builds; run sections 1 to 3 of `22_workflows.R` once so `outputs/binti_county_summary.Rmd` exists.

## Exercise 1 - Anatomy tour (Easy)

1. Open `outputs/binti_county_summary.Rmd` and name the four YAML keys at the top, saying in one short phrase what each controls.
2. List the chunk names in document order and name the one chunk that overrides the setup chunk's defaults, and with which option.
3. Render the file with `rmarkdown::render()` and confirm the HTML appears in `outputs/` using `file.exists()`.

## Exercise 2 - Chunk options (Easy)

1. In the report, change the plot chunk's options to `fig.width = 6, fig.height = 3.5`, re-render, and note the size change.
2. Add a new chunk named `show-code` with `echo = TRUE` that runs the same county-summary dplyr code as the `county-table` chunk, re-render, and confirm the code now prints in the report.
3. Add a comment answering: what would `eval = FALSE` do to `show-code`, and what would `include = FALSE` do?

## Exercise 3 - Inline code (Medium)

1. Add one sentence to the report that computes two numbers inline: the mean household size with `` `r round(mean(binti$household_size), 1)` `` and the longest recorded lead time with `` `r round(max(binti$lead_time_hours, na.rm = TRUE), 1)` ``.
2. Render the report, then run both expressions in the console and confirm the report and console agree.
3. Add a comment: why would a hand-typed number in that sentence be a reproducibility defect, and when exactly would the defect surface?

## Exercise 4 - Paths with here (Medium)

1. Build `csv_path <- here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")` and `out_path <- here("outputs")`, and check both with `file.exists()`.
2. Confirm that `identical(csv_path, file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))` is TRUE from the project root.
3. Add a comment: which of the two paths stays correct if R is opened from the `outputs/` folder instead, and which project markers `here()` accepts when it resolves the root.

## Exercise 5 - The environment record (Medium)

1. Store `si <- sessionInfo()` and print `si$R.version$version.string` and `length(si$otherPkgs)`.
2. Print `names(si$otherPkgs)` and confirm `rmarkdown` and `here` appear there.
3. Add a comment: what exactly `renv::snapshot()` and `renv::restore()` would add beyond this `sessionInfo()` record, and in what situation the extra machinery is worth it.

## Exercise 6 - A second report from scratch (Hard)

1. Use `writeLines()` to create `outputs/gapminder_2007_report.Rmd` containing: a YAML header with title, author, `date: "`r Sys.Date()`"`, and `output: html_document`; a setup chunk that applies the root-dir trick (`knitr::opts_knit$set(root.dir = normalizePath('..'))`) and sets `echo = FALSE, message = FALSE, warning = FALSE`; a data chunk that sources the gapminder loader and builds `gap_2007`; one sentence of prose whose numbers are inline code reporting the number of countries in 2007 (`nrow(gap_2007)`) and the number of continents (`nrow(dplyr::distinct(gapminder, continent))`); a scatter plot of `lifeExp` against `gdpPercap` with `scale_x_log10()` at `fig.width = 6, fig.height = 4.5`; and a final `sessionInfo()` chunk.
2. Render it behind an `rmarkdown::pandoc_available()` guard and confirm the output with `stopifnot(file.exists(...))`.
3. Add two comments: why every prose number must be inline code, and why this report's setup chunk needs the root-dir trick at all.
