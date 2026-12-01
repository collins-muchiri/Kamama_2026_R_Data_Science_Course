# ============================================================
# Lab 09 - Automate county reports
# Course: Kamama_2026_R_Data_Science_Course
#
# Replace every # TODO below with working code, then run the
# file top to bottom (Ctrl+Enter line by line, or select all
# and click Run). A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
# install.packages("rmarkdown")  # run once, first time only
library(tidyverse)
library(rmarkdown)

source(file.path("data", "binti-rising", "load_data.R"))
# binti_raw is now in your session: the raw export, values untouched.

# ---- 1. Load and clean ----------------------------------------

# TODO 1a: collapse the doubled submission ids with
#          dplyr::distinct(submission_id, .keep_all = TRUE) and
#          prove it with sum(duplicated(...))

# TODO 1b: strip the commas from cash_amount_kes with
#          stringr::str_remove_all() and coerce with as.numeric();
#          confirm the class is numeric

# ---- 2. Counties, slugs, and paths ----------------------------

# TODO 2a: build the county vector from the data with
#          sort(unique(county)) - never retype it from memory

# TODO 2b: turn each county into a slug with
#          tolower(gsub(" ", "-", county)), then build one output
#          path per county under outputs/county/ named
#          <slug>-households_binti_2026.csv; check
#          any(duplicated(paths)) is FALSE

# ---- 3. Export with walk2 -------------------------------------

# TODO 3a: dir.create() the county folder (recursive = TRUE,
#          showWarnings = FALSE)

# TODO 3b: purrr::walk2() over counties and paths: filter the rows
#          for that county, readr::write_csv() them, and message()
#          the county name and its row count (computed)

# ---- 4. Verify the exports ------------------------------------

# TODO 4a: list.files() the folder and check the count with a named
#          stopifnot() against the number of counties

# TODO 4b: read one export back and check it holds exactly one
#          distinct county

# ---- 5. Write the template ------------------------------------

# TODO 5a: build the template lines: a YAML header with
#          params: county (and a default value), a setup chunk, a
#          data chunk that reads the CSV relative to the template
#          folder (render() runs with the working directory set to
#          the template's own folder), applies the same two
#          cleaning fixes, and filters to params$county

# TODO 5b: add a summary chunk printing a computed summary table
#          with knitr::kable(), and a plot chunk with a small
#          ggplot histogram of displacement days

# TODO 5c: writeLines() the template to
#          outputs/reports/county_report.Rmd (dir.create first),
#          then confirm file.exists() is TRUE

# ---- 6. Render one report by hand -----------------------------

# TODO 6a: behind if (rmarkdown::pandoc_available()), render the
#          template once with params = list(county = ...), a
#          date-stamped output_file, output_dir, and quiet = TRUE

# TODO 6b: in the else branch, print two message() lines: pandoc is
#          missing, and where to get it

# ---- 7. Batch render and verify -------------------------------

# TODO 7a: render one report per county through the same guard,
#          with an underscore slug and the date in each
#          county_report_<slug>_<date>.html name (Module 30's
#          convention)

# TODO 7b: build a verification data frame with county, file name,
#          file.exists(), and size in KB, and print it

# TODO 7c: finish with a message() reporting how many reports are
#          on disk, computed from file.exists()
