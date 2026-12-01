# ============================================================
# Module 13 - Exporting data
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# ---- 1. Setup and data --------------------------------------------
# Packages beyond base R: install once, then load every session.
# install.packages("tidyverse")  # run once, first time only (provides dplyr and readr)
# install.packages(c("writexl", "readxl", "jsonlite"))  # run once, first time only

library(dplyr)
library(readr)
library(readxl)
library(writexl)
library(jsonlite)

# The two course datasets, loaded exactly as in Module 12.
source(file.path("data", "gapminder", "load_data.R"))
gapminder
#> 1704 rows x 6 columns: country, continent, year, lifeExp, pop, gdpPercap

binti <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)
binti
#> a tibble with the 15 survey columns, submission_id through school_disrupted

# Every export in this module goes to outputs/. Creating the folder
# defensively means the script is safe to re-run on a fresh clone.
dir.create(file.path("outputs"), showWarnings = FALSE, recursive = TRUE)

# ---- 2. write_csv(): Kenya's 12-row time series --------------------
kenya <- gapminder |>
  filter(country == "Kenya") |>
  select(country, year, lifeExp, pop, gdpPercap)

nrow(kenya)
#> [1] 12   (one row per survey year: 1952, 1957, ..., 2007)

kenya_path <- file.path("outputs", "kenya-lifeexp_gapminder_2026.csv")
write_csv(kenya, kenya_path)

# Verify the export by reading it back.
readLines(kenya_path, n = 1)
#> [1] "country,year,lifeExp,pop,gdpPercap"

kenya_check <- read_csv(kenya_path, show_col_types = FALSE, progress = FALSE)
nrow(kenya_check)
#> [1] 12

stopifnot(
  identical(names(kenya_check), names(kenya)),
  nrow(kenya_check) == 12
)

# ---- 3. write_csv(): Africa 2007, NA values and quoting ------------
africa_2007 <- gapminder |>
  filter(year == 2007, continent == "Africa")

africa_path <- file.path("outputs", "africa-2007_gapminder_2026.csv")
write_csv(africa_2007, africa_path)

africa_check <- read_csv(africa_path, show_col_types = FALSE, progress = FALSE)
nrow(africa_check) == nrow(africa_2007)
#> [1] TRUE   (the CSV round trip preserves every row)

# Missing values: write_csv() writes NA as the literal text "NA" by
# default. Fields containing a comma are wrapped in quotes automatically.
na_demo <- data.frame(
  county = c("Kisumu", NA, "Homa Bay"),
  cash_amount_kes = c(15000, NA, 8000),
  note = c("M-Pesa disbursement, confirmed", "cash pending, follow up", NA)
)

na_demo_path <- file.path("outputs", "na-demo_notes_2026.csv")
write_csv(na_demo, na_demo_path)
readLines(na_demo_path)
#> [1] "county,cash_amount_kes,note"
#> [2] "Kisumu,15000,\"M-Pesa disbursement, confirmed\""
#> [3] ",NA,\"cash pending, follow up\""
#> [4] "Homa Bay,8000,NA"

# Some downstream tools need blanks or an explicit sentinel instead.
na_demo_path2 <- file.path("outputs", "na-demo-notes-missing_2026.csv")
write_csv(na_demo, na_demo_path2, na = "MISSING")
readLines(na_demo_path2)
#> [1] "county,cash_amount_kes,note"
#> [2] "Kisumu,15000,\"M-Pesa disbursement, confirmed\""
#> [3] ",MISSING,\"cash pending, follow up\""
#> [4] "Homa Bay,8000,MISSING"

# ---- 4. write_rds() / readRDS(): the lossless format ---------------
# Minimally clean the binti table before archiving it as RDS:
#   1. parse submission_date (read_csv kept it as text),
#   2. drop duplicated submission_ids, keeping the first occurrence.
# Full cleaning is the job of Module 14.
binti_min_clean <- binti |>
  mutate(submission_date = as.Date(submission_date)) |>
  distinct(submission_id, .keep_all = TRUE)

sum(duplicated(binti$submission_id))
#> [1] 3   (the duplicated rows for BR-0100, BR-0125 and BR-0251)

anyDuplicated(binti_min_clean$submission_id)
#> [1] 0   (no submission_id appears twice any more)

stopifnot(
  nrow(binti_min_clean) == nrow(binti) - sum(duplicated(binti$submission_id)),
  inherits(binti_min_clean$submission_date, "Date")
)

binti_rds_path <- file.path("outputs", "binti-households-minimal-clean_binti-rising_2026.rds")
write_rds(binti_min_clean, binti_rds_path)

# An RDS round trip is lossless, including the Date column.
binti_back <- readRDS(binti_rds_path)
identical(binti_min_clean, binti_back)
#> [1] TRUE

# RDS caveat: an R-only, partly version-bound format. Perfect for
# fast hand-off between your own scripts, wrong for archives and
# for colleagues who work in Excel, Python or a GIS.

# ---- 5. save() and load(): bundles of objects ----------------------
bundle_path <- file.path("outputs", "session-bundle_gapminder_2026.RData")
save(africa_2007, kenya, file = bundle_path)

rm(africa_2007, kenya)
exists("kenya")
#> [1] FALSE

load(bundle_path)
exists("kenya")
#> [1] TRUE

all.equal(africa_2007, gapminder |> filter(year == 2007, continent == "Africa"))
#> [1] TRUE

# load() restores objects under their original names, so it can
# silently overwrite variables you already had. For single objects,
# prefer the explicit write_rds() / readRDS() pair used above.

# ---- 6. Excel: a two-sheet workbook --------------------------------
continent_summary_2007 <- gapminder |>
  filter(year == 2007) |>
  group_by(continent) |>
  summarize(
    n_countries = n(),
    median_life_exp = median(lifeExp),
    median_gdp_percap = median(gdpPercap)
  )

continent_details_2007 <- gapminder |>
  filter(year == 2007) |>
  select(continent, country, lifeExp, pop, gdpPercap)

# A named list produces one sheet per element, named after it.
xlsx_path <- file.path("outputs", "continent-summary-2007_gapminder_2026.xlsx")
write_xlsx(
  list(
    continent_summary = continent_summary_2007,
    country_details = continent_details_2007
  ),
  xlsx_path
)

summary_back <- read_excel(xlsx_path, sheet = "continent_summary")
nrow(summary_back)
#> [1] 5   (one summary row per continent)

details_back <- read_excel(xlsx_path, sheet = "country_details")
stopifnot(
  identical(names(summary_back), names(continent_summary_2007)),
  identical(names(details_back), names(continent_details_2007)),
  nrow(details_back) == nrow(continent_details_2007)
)

# Note what was NOT done: no binary .xlsx is committed to the repo.
# The workbook is generated at runtime from the source data, which
# keeps the repository light and the workflow reproducible.

# ---- 7. JSON: toJSON() round trip -----------------------------------
kenya_json <- toJSON(kenya, dataframe = "rows", pretty = TRUE)
json_path <- file.path("outputs", "kenya-timeseries_gapminder_2026.json")
writeLines(kenya_json, json_path)

# dataframe = "rows" writes one JSON object per row, the shape that
# dashboards and APIs expect; pretty = TRUE adds indentation.
substr(kenya_json, 1, 60)
#> the opening of a pretty, row-oriented JSON array

kenya_json_back <- fromJSON(json_path)
dim(kenya_json_back)
#> [1] 12  5   (the same shape as `kenya`)

stopifnot(
  identical(dim(kenya_json_back), c(12L, 5L)),
  identical(names(kenya_json_back), names(kenya))
)

# ---- 8. A preview of ggsave() ---------------------------------------
# Figures are exports too. Once ggplot2 arrives in Module 18, the
# pattern for saving one is:
#
# library(ggplot2)
# kenya_plot <- ggplot(kenya, aes(x = year, y = lifeExp)) +
#   geom_line(linewidth = 1)
# ggsave(
#   file.path("outputs", "kenya-lifeexp_gapminder_2026.png"),
#   kenya_plot,
#   width = 6,
#   height = 4
# )

# ---- 9. Export hygiene: verify, and never touch raw data ------------
list.files(file.path("outputs"))
#> the CSV, XLSX, JSON, RDS and RData files written by this script

file.info(kenya_path)$size
#> a positive number of bytes (the exact value depends on the data)

# Three habits to keep for every project:
#   1. Never overwrite raw data. Files under data/ are inputs; all
#      outputs go to outputs/.
#   2. Name exports by the convention in data/README.md:
#      dataset-name_source_year.csv, lowercase, hyphens between words
#      and underscores between the parts - as every file above does.
#   3. Verify every export by reading it back, as done in each
#      section above.
# unlink(file.path("outputs"), recursive = TRUE)  # cleans everything - use deliberately

# Done. Tick Module 13 in PROGRESS.md and move to the exercises.
