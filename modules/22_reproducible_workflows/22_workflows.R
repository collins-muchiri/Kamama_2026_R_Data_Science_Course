# ============================================================
# Module 22 - Reproducible workflows: R Markdown, projects, here
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("here")       # run once, first time only
library(here)
# install.packages("rmarkdown")  # run once, first time only
library(rmarkdown)
# install.packages("dplyr")      # installed in earlier modules
library(dplyr)

# ---- 1. Setup: packages and data ----------------------------

source(file.path("data", "gapminder", "load_data.R"))

nrow(gapminder)    # 1704 rows: country-year records, 1952-2007
ncol(gapminder)    # 6 columns: country, continent, year, lifeExp, pop, gdpPercap

binti <- readr::read_csv(file.path(
  "data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"
))
names(binti)
#> submission_id, submission_date, county, respondent_age, respondent_gender,
#> household_size, girls_enrolled, early_warning_received, lead_time_hours,
#> early_action_cash_received, cash_amount_kes, displacement_days,
#> asset_loss_kes, school_materials_lost, school_disrupted

# The analysis our report will wrap: submissions and mean household
# size by county, computed fresh every run.
binti |>
  group_by(county) |>
  summarise(
    submissions         = n(),
    mean_household_size = mean(household_size),
    .groups = "drop"
  )

# ---- 2. Paths that survive: file.path() and here::here() ----

# file.path() joins pieces with the right separator for your OS, but
# the path it builds is anchored to the CURRENT working directory.
# Open R from a different folder and every relative path breaks.
file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")

# here::here() anchors paths at the PROJECT ROOT instead. It walks
# upward from the current directory until it finds a project marker
# (.Rproj file, .here, .git, DESCRIPTION, ...), so the path is right
# no matter where R was launched. The course project root carries
# such a marker (Module 11), so here() always lands at the root.
here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")

file.exists(here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
#> [1] TRUE

identical(
  here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
#> [1] TRUE while the working directory is the project root; the two
#> disagree the moment R starts elsewhere, and here() stays right

# ---- 3. Build the report: R Markdown anatomy ----------------

# A report is a plain-text .Rmd file with three ingredients:
#   1. A YAML header (between two --- lines): title, author, date,
#      and the output format.
#   2. Markdown prose, where inline code like `r nrow(binti)` is
#      computed at knit time instead of typed by hand.
#   3. Fenced ```{r} chunks that run when the document is knit.
#
# We build the whole file with writeLines() so this script is
# self-contained; in day-to-day work you would create it with
# File > New File > R Markdown in RStudio.

rmd_lines <- c(
  "---",
  'title: "Binti Rising: county summary report"',
  'author: "Kamama 2026 R Data Science Course"',
  'date: "`r Sys.Date()`"',
  "output: html_document",
  "---",
  "",
  "```{r setup, include = FALSE}",
  "# Knit starts in the folder that holds this .Rmd (outputs/). Point",
  "# the knit root one level up, at the project root containing data/,",
  "# so every path below works no matter where the file is rendered.",
  "knitr::opts_knit$set(root.dir = normalizePath('..'))",
  "",
  "# Document-wide chunk defaults: hide code and package chatter,",
  "# show results. Individual chunks can override any of these.",
  "knitr::opts_chunk$set(echo = FALSE, message = FALSE, warning = FALSE)",
  "library(dplyr)",
  "library(ggplot2)",
  "```",
  "",
  "```{r read-data, include = FALSE}",
  "binti <- readr::read_csv(file.path(",
  "  'data', 'binti-rising', 'kobo-household-survey_synthetic_2026.csv'",
  "))",
  "```",
  "",
  "This report summarizes the synthetic Binti Rising household survey",
  "by county. Every number in the prose is computed from the CSV at",
  "knit time; nothing is typed by hand, so re-knitting always",
  "refreshes the report.",
  "",
  "The export contains **`r nrow(binti)` household submissions** across",
  "**`r nrow(dplyr::distinct(binti, county))` counties**.",
  "",
  "```{r county-table}",
  "county_summary <- binti |>",
  "  group_by(county) |>",
  "  summarise(",
  "    submissions         = n(),",
  "    mean_household_size = mean(household_size),",
  "    mean_lead_time_hrs  = mean(lead_time_hours, na.rm = TRUE),",
  "    .groups = 'drop'",
  "  )",
  "",
  "knitr::kable(county_summary, digits = 2,",
  "  caption = 'Household submissions and averages by county.')",
  "```",
  "",
  "```{r lead-time-plot, fig.width = 7, fig.height = 4}",
  "ggplot(binti, aes(x = county, y = lead_time_hours)) +",
  "  geom_boxplot(fill = 'grey85') +",
  "  labs(",
  "    title = 'Early-warning lead time by county',",
  "    x     = 'County',",
  "    y     = 'Lead time (hours)'",
  "  ) +",
  "  theme_bw()",
  "```",
  "",
  "## Notes",
  "",
  "- Blank cells stay NA. The lead-time average uses na.rm = TRUE",
  "  because the form asked that question only of warned households",
  "  (the skip-logic rule from Module 14).",
  "- The lead-time plot chunk overrides the document defaults with",
  "  fig.width = 7 and fig.height = 4 (inches); echo, message, and",
  "  warning stay FALSE because the setup chunk set them.",
  "",
  "```{r session-info}",
  "sessionInfo()",
  "```"
)

dir.create("outputs", showWarnings = FALSE)
writeLines(rmd_lines, file.path("outputs", "binti_county_summary.Rmd"))

head(readLines(file.path("outputs", "binti_county_summary.Rmd")), 6)
#> the YAML header: title, author, date (as inline code), and output

# ---- 4. Render the report ------------------------------------

# Rendering = knit every chunk, weave the results into the prose,
# and hand the finished markdown to Pandoc, the converter bundled
# with RStudio. Check for Pandoc first so the script degrades
# gracefully on machines without it.
if (rmarkdown::pandoc_available()) {
  report_path <- rmarkdown::render(
    input = file.path("outputs", "binti_county_summary.Rmd"),
    quiet = TRUE
  )
  #> knit runs the setup chunk first, then every chunk in document
  #> order, in a fresh session rooted at outputs/

  message("Report rendered to: ", report_path)
  #> outputs/binti_county_summary.html (the name follows the .Rmd)

  stopifnot("the HTML report exists in outputs/" = file.exists(report_path))
  message("Output file check passed.")
} else {
  message(
    "Pandoc is not available, so the report was not rendered in this ",
    "session. The .Rmd source is saved in outputs/. Install RStudio ",
    "(which bundles Pandoc) or rmarkdown's Pandoc distribution, then ",
    "re-run this section: the render will produce ",
    "outputs/binti_county_summary.html."
  )
}

# ---- 5. sessionInfo() discipline, and a word on renv ---------

# Reproducible means reproducible ON A RECORDED ENVIRONMENT. Print
# sessionInfo() at the end of every analysis (the report's last chunk
# does exactly that) and paste it into help requests and handovers.
si <- sessionInfo()
si$R.version$version.string   # your R version string; the patch number
                              # varies by machine, which is exactly the point
names(si$otherPkgs)           # the packages loaded in this session

# When a project outgrows the sessionInfo() footnote, renv pins the
# exact package versions in a lockfile so a colleague - or future
# you - can rebuild the same library from scratch.
# install.packages("renv")   # run once, first time only
# renv::init()               # start tracking the project's library
# renv::snapshot()           # record current versions in renv.lock
# renv::restore()            # rebuild that library from renv.lock

# Done. Tick Module 22 in PROGRESS.md and move to the exercises.
