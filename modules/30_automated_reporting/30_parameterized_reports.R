# ============================================================
# Module 30 - Automated reporting
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("rmarkdown")   # run once, first time only
library(rmarkdown)
# install.packages("dplyr")       # run once, first time only
library(dplyr)
# install.packages("readr")       # run once, first time only
library(readr)
# install.packages("stringr")     # run once, first time only
library(stringr)
# install.packages("ggplot2")     # run once, first time only
library(ggplot2)

# ---- 1. Why automate reports --------------------------------

# Module 29 automated calculations: scripts, purrr, schedules.
# This module points that machinery at the report itself.
#
# The manual way to produce a monthly snapshot per county is to
# copy last month's document and edit it. Every edit is a chance
# to label a Turkana report "Kilifi" or to paste a stale number.
# The automated way keeps ONE template and ONE parameter, and a
# loop renders every county identically, every time.
#
# The plan for this script:
# 1. Read and clean the Binti Rising household survey.
# 2. Write a self-contained county-report template into
#    outputs/reports/ with writeLines().
# 3. Render one report by hand to check the pipeline.
# 4. Batch-render all five counties behind a pandoc guard.
# 5. Verify the outputs and write a manifest.

# ---- 2. Paths, dates, and data ------------------------------

report_dir    <- file.path("outputs", "reports")
template_path <- file.path(report_dir, "county_report.Rmd")
report_date   <- format(Sys.Date())
report_date
#> today's date as YYYY-MM-DD, from the system clock

dir.create(report_dir, recursive = TRUE, showWarnings = FALSE)

binti <- readr::read_csv(file.path("data", "binti-rising",
                                   "kobo-household-survey_synthetic_2026.csv"))
#> 15 columns arrive: submission_id ... school_disrupted; three
#> submission ids are duplicated (BR-0100, BR-0125, BR-0251) and
#> cash_amount_kes arrives as character because of comma strings

binti <- binti |>
  distinct(submission_id, .keep_all = TRUE) |>
  mutate(cash_amount_kes = as.numeric(str_remove_all(cash_amount_kes, ",")))

sum(duplicated(binti$submission_id))   # 0: duplicates removed
class(binti$cash_amount_kes)           # "numeric"

sort(unique(binti$county))
#> "Garissa" "Kilifi" "Samburu" "Tana River" "Turkana"
#> exactly the five counties the batch loop will render

# ---- 3. What parameterized R Markdown is --------------------

# An R Markdown file mixes a YAML header, markdown prose, and R
# chunks. Knitting runs the chunks in a FRESH R session and weaves
# the results into a finished HTML document.
#
# A parameterized document declares its knobs in the YAML header:
#
#   ---
#   title: "Binti Rising county snapshot: `r params$county`"
#   params:
#     county:
#       value: "Tana River"
#   ---
#
# Three properties matter:
# - params are frozen for the whole knit: one knit, one county.
# - the default value means the template always knits by hand.
# - the finished HTML holds results only, no R.

# ---- 4. Writing the county template with writeLines() -------

# The template is self-contained: it reads and cleans its own
# data, because render() runs the knitting session with its
# working directory set to the folder holding the template
# (outputs/reports/). From there, the project data folder is two
# levels up.

template_lines <- c(
  "---",
  "title: \"Binti Rising county snapshot: `r params$county`\"",
  "date: \"`r format(Sys.Date())`\"",
  "params:",
  "  county:",
  "    value: \"Tana River\"",
  "output:",
  "  html_document:",
  "    toc: true",
  "---",
  "",
  "This report was generated automatically from the Binti Rising",
  "household survey for the county named in the `county` parameter.",
  "",
  "```{r setup, include = FALSE}",
  "knitr::opts_chunk$set(echo = FALSE, message = FALSE,",
  "                      fig.width = 7, fig.height = 4)",
  "```",
  "",
  "```{r data, include = FALSE}",
  "# Rendering runs with the working directory set to this file's",
  "# folder, so the project data folder is two levels up.",
  "binti <- readr::read_csv(file.path('..', '..', 'data', 'binti-rising',",
  "                          'kobo-household-survey_synthetic_2026.csv'))",
  "binti <- binti |>",
  "  dplyr::distinct(submission_id, .keep_all = TRUE) |>",
  "  dplyr::mutate(cash_amount_kes = as.numeric(",
  "    stringr::str_remove_all(cash_amount_kes, ',')))",
  "county_data <- binti |> dplyr::filter(county == params$county)",
  "```",
  "",
  "## Households surveyed",
  "",
  "The cleaned survey contains **`r nrow(county_data)`** households",
  "for `r params$county`.",
  "",
  "## Key indicators",
  "",
  "```{r summary}",
  "summary_table <- county_data |>",
  "  dplyr::summarise(",
  "    households             = n(),",
  "    mean_household_size    = round(mean(household_size, na.rm = TRUE), 1),",
  "    mean_girls_enrolled    = round(mean(girls_enrolled, na.rm = TRUE), 1),",
  "    early_warning_share    = round(mean(early_warning_received == 'yes',",
  "                                        na.rm = TRUE), 2),",
  "    mean_lead_time_hours   = round(mean(lead_time_hours, na.rm = TRUE), 1),",
  "    cash_received_share    = round(mean(early_action_cash_received == 'yes',",
  "                                        na.rm = TRUE), 2),",
  "    mean_cash_kes          = round(mean(cash_amount_kes, na.rm = TRUE), 0),",
  "    mean_displacement_days = round(mean(displacement_days, na.rm = TRUE), 1)",
  "  )",
  "knitr::kable(t(summary_table), col.names = 'Value')",
  "```",
  "",
  "## Displacement days",
  "",
  "```{r displacement_plot}",
  "ggplot2::ggplot(county_data, ggplot2::aes(x = displacement_days)) +",
  "  ggplot2::geom_histogram(binwidth = 1, fill = 'steelblue',",
  "                          colour = 'white') +",
  "  ggplot2::labs(",
  "    x = 'Days displaced',",
  "    y = 'Households',",
  "    title = paste('Displacement days among surveyed households:',",
  "                  params$county)",
  "  )",
  "```"
)

writeLines(template_lines, template_path)

file.exists(template_path)   # TRUE

cat(head(readLines(template_path), 10), sep = "\n")
#> the YAML header of the template, exactly as written above

# ---- 5. Rendering one report by hand ------------------------

# rmarkdown::render() is the function the knit button calls.
# It knits the template in a fresh session with the params you
# pass, and writes an HTML file. Rendering needs pandoc, the
# converter that ships with RStudio Desktop.

if (rmarkdown::pandoc_available()) {
  message("Pandoc found: rendering a single Turkana report.")
  rmarkdown::render(
    input       = template_path,
    params      = list(county = "Turkana"),
    output_file = paste0("county_report_turkana_", report_date, ".html"),
    output_dir  = report_dir,
    quiet       = TRUE
  )
} else {
  message("Pandoc is not available, so rendering is skipped.")
  message("Pandoc ships with RStudio Desktop, or install it from")
  message("https://pandoc.org and re-run this script.")
}

file.exists(file.path(report_dir,
                      paste0("county_report_turkana_", report_date, ".html")))
#> TRUE when pandoc rendered the report, FALSE when it was skipped

# ---- 6. Date-stamped output names ---------------------------

# The file name is part of the report. A slug plus an ISO date
# makes every name unique, sortable, and self-describing.

binti_counties <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")

county_slugs <- tolower(gsub(" ", "_", binti_counties))
county_slugs
#> "tana_river" "turkana" "kilifi" "samburu" "garissa"

expected_names <- paste0("county_report_", county_slugs, "_",
                         report_date, ".html")
expected_names
#> five names, each of the form
#> county_report_<county_slug>_<YYYY-MM-DD>.html

any(duplicated(expected_names))
#> FALSE: every name is unique, so no render overwrites another.
#> ISO dates (year first) sort alphabetically into chronological
#> order, which is why format(Sys.Date()) is used for stamping.

# ---- 7. A reporting template strategy -----------------------

# The strategy, in four rules:
# - one template, many renders: the county list lives in the
#   loop, never in the template;
# - self-contained template with YAML defaults: any single county
#   can be re-rendered by hand;
# - cleaning in exactly one place: the same distinct() and
#   comma-stripping fixes as every other analysis of this data;
# - date-stamped outputs plus a manifest of what was produced.

render_county_report <- function(county, template_path, report_dir,
                                 report_date) {
  slug        <- tolower(gsub(" ", "_", county))
  output_file <- paste0("county_report_", slug, "_", report_date, ".html")
  rmarkdown::render(
    input       = template_path,
    params      = list(county = county),
    output_file = output_file,
    output_dir  = report_dir,
    quiet       = TRUE
  )
  invisible(file.path(report_dir, output_file))
}

# ---- 8. Batch rendering the five counties -------------------

if (rmarkdown::pandoc_available()) {
  message("Batch render: ", length(binti_counties), " counties.")
  for (county in binti_counties) {
    message("Rendering: ", county)
    render_county_report(county, template_path, report_dir, report_date)
  }
} else {
  message("Pandoc is not available, so the batch render was skipped.")
  message("Install pandoc (it ships with RStudio Desktop), then")
  message("re-run this script to produce the full report pack.")
}
#> five "Rendering: ..." messages, and one quiet HTML file per
#> county in outputs/reports/ (RStudio may preview the last one)

# ---- 9. Verifying the report pack ---------------------------

# A report you have not verified is a rumor. Ask the file system
# whether every expected file exists and how big it is.

expected_reports <- file.path(report_dir, expected_names)

verification <- data.frame(
  county  = binti_counties,
  file    = basename(expected_reports),
  exists  = file.exists(expected_reports),
  size_kb = round(file.size(expected_reports) / 1024, 1)
)
print(verification)
#> one row per county; exists is TRUE for every report the batch
#> produced and FALSE for any render that was skipped (computed)

manifest_path <- file.path(report_dir,
                           paste0("report_manifest_", report_date, ".csv"))
write.csv(verification, manifest_path, row.names = FALSE)
message("Manifest written to: ", manifest_path)
#> the audit trail: what the run produced, when, and how large

# Done. Tick Module 30 in PROGRESS.md and move to the exercises.
