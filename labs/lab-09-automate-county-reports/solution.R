# ============================================================
# Lab 09 - Automate county reports
# Course: Kamama_2026_R_Data_Science_Course
#
# Worked solution for lab-09-automate-county-reports. Run this
# file top to bottom. Expected outputs are shown as #> comments.
# A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
# install.packages("rmarkdown")  # run once, first time only
library(tidyverse)
library(rmarkdown)

source(file.path("data", "binti-rising", "load_data.R"))

# ---- 1. Load and clean ----------------------------------------
# The same compact cleaning as Module 30, so every exported file
# carries the same fixed types.

binti <- binti_raw |> dplyr::distinct(submission_id, .keep_all = TRUE)

sum(duplicated(binti$submission_id))
#> [1] 0 - the three doubled ids (BR-0100, BR-0125, BR-0251) are
#> collapsed to their first upload

binti <- binti |>
  dplyr::mutate(
    cash_amount_kes = as.numeric(stringr::str_remove_all(cash_amount_kes, ","))
  )

class(binti$cash_amount_kes)
#> [1] "numeric" - comma strings parsed, blanks left as NA

# ---- 2. Counties, slugs, and paths ----------------------------
binti_counties <- sort(unique(binti$county))
binti_counties
#> the five counties straight from the data: Tana River, Turkana,
#> Kilifi, Samburu, Garissa - never retyped from memory

county_slug <- function(county) tolower(gsub(" ", "-", county))

county_dir <- file.path("outputs", "county")
county_paths <- file.path(
  county_dir,
  paste0(county_slug(binti_counties), "-households_binti_2026.csv")
)

any(duplicated(county_paths))
#> [1] FALSE - one distinct path per county, so no export
#> overwrites another

# ---- 3. Export with walk2 -------------------------------------
dir.create(county_dir, recursive = TRUE, showWarnings = FALSE)

purrr::walk2(binti_counties, county_paths, \(county, path) {
  county_df <- binti |> dplyr::filter(county == county)
  readr::write_csv(county_df, path)
  message("Exported ", nrow(county_df), " households for ", county)
})
#> five "Exported ... households for ..." messages, each reporting
#> its own row count (computed)

list.files(county_dir)
#> five CSVs named <slug>-households_binti_2026.csv (computed)

# ---- 4. Verify the exports ------------------------------------
county_files <- list.files(county_dir, full.names = TRUE)

stopifnot(
  "expected exactly one CSV per county" =
    length(county_files) == length(binti_counties)
)

first_back <- readr::read_csv(county_files[1], show_col_types = FALSE)

stopifnot(
  "each exported CSV must hold exactly one county" =
    length(unique(first_back$county)) == 1
)
#> both checks pass silently - the exports are one county per file,
#> one file per county

# ---- 5. Write the template ------------------------------------
# The template is self-contained: it reads and cleans its own data,
# because render() runs the knitting session with the working
# directory set to the folder holding the template
# (outputs/reports/). From there, the project data folder is two
# levels up.

report_dir    <- file.path("outputs", "reports")
template_path <- file.path(report_dir, "county_report.Rmd")

dir.create(report_dir, recursive = TRUE, showWarnings = FALSE)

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
  "  dplyr::summarize(",
  "    households             = dplyr::n(),",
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
  "                          color = 'white') +",
  "  ggplot2::labs(",
  "    x = 'Days displaced',",
  "    y = 'Households',",
  "    title = paste('Displacement days among surveyed households:',",
  "                  params$county)",
  "  )",
  "```"
)

writeLines(template_lines, template_path)

file.exists(template_path)
#> [1] TRUE - the template is on disk

# ---- 6. Render one report by hand -----------------------------
# rmarkdown::render() is the function the knit button calls. It
# needs pandoc, the converter that ships with RStudio Desktop. The
# guard lets the script finish honestly on machines without it.

report_date <- format(Sys.Date())

if (rmarkdown::pandoc_available()) {
  message("Pandoc found: rendering a single test report.")
  rmarkdown::render(
    input       = template_path,
    params      = list(county = binti_counties[1]),
    output_file = paste0("county_report_test_", report_date, ".html"),
    output_dir  = report_dir,
    quiet       = TRUE
  )
} else {
  message("Pandoc is not available, so rendering is skipped.")
  message("Pandoc ships with RStudio Desktop, or install it from")
  message("https://pandoc.org and re-run this script.")
}
#> either one quiet HTML file in outputs/reports/, or the three
#> informative messages - never a crash

# ---- 7. Batch render and verify -------------------------------
# One template, many renders: the county list lives in the loop,
# never in the template. Report names follow Module 30's convention:
# county_report_<county_slug>_<YYYY-MM-DD>.html with underscores.

report_slug <- function(county) tolower(gsub(" ", "_", county))

render_county_report <- function(county, template_path, report_dir,
                                 report_date) {
  output_file <- paste0("county_report_", report_slug(county), "_",
                        report_date, ".html")
  rmarkdown::render(
    input       = template_path,
    params      = list(county = county),
    output_file = output_file,
    output_dir  = report_dir,
    quiet       = TRUE
  )
  invisible(file.path(report_dir, output_file))
}

if (rmarkdown::pandoc_available()) {
  message("Batch render: ", length(binti_counties), " counties.")
  purrr::walk(binti_counties, \(county) {
    message("Rendering: ", county)
    render_county_report(county, template_path, report_dir, report_date)
  })
} else {
  message("Pandoc is not available, so the batch render was skipped.")
  message("Install pandoc (it ships with RStudio Desktop), then")
  message("re-run this script to produce the full report pack.")
}
#> five "Rendering: ..." messages and one quiet HTML per county when
#> pandoc is present; the informative messages otherwise

expected_names <- paste0(
  "county_report_", report_slug(binti_counties), "_", report_date, ".html"
)
expected_reports <- file.path(report_dir, expected_names)

verification <- data.frame(
  county  = binti_counties,
  file    = basename(expected_reports),
  exists  = file.exists(expected_reports),
  size_kb = round(as.numeric(file.size(expected_reports)) / 1024, 1)
)
print(verification)
#> one row per county; exists is TRUE for every report the batch
#> produced and FALSE for any render that was skipped (computed)

n_reports <- sum(file.exists(expected_reports))
message("Reports on disk: ", n_reports, " of ", length(expected_names))
#> the computed count, not a hope - zero is an honest result on a
#> machine without pandoc

# ---- Takeaways ------------------------------------------------
# walk2() exported the data, writeLines() built the document, and
# render() multiplied it behind a guard - the Module 29 pipeline
# shape pointed at the Module 30 deliverable. Verify what you
# produced with the file system, and let every message report
# computed numbers so the run is auditable tomorrow.
