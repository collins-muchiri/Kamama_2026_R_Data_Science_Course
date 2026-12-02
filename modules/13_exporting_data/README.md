# Module 13 - Exporting data

**Estimated time:** 3-4 hours
**Prerequisites:** Module 12 (Importing data: CSV, Excel, JSON)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Write data frames to CSV files with `readr::write_csv()`, controlling how missing values and fields containing commas are written.
2. Save and restore single R objects efficiently with `write_rds()` and `readRDS()`, and explain why RDS is a poor long-term archive format.
3. Describe what `save()` and `load()` do, and when a bundle of objects is preferable to one-object-per-file RDS exports.
4. Build a multi-sheet Excel workbook with `writexl::write_xlsx()` and verify it by reading sheets back with `readxl::read_excel()`.
5. Convert a data frame to JSON and back with `jsonlite::toJSON()` and `fromJSON()`, using `dataframe = "rows"` and `pretty = TRUE`.
6. Save a ggplot2 figure to a file with `ggsave()`, as a preview of Module 18.
7. Apply export hygiene: never overwrite raw data, keep every export in `outputs/`, and follow the repository's file-naming convention.

## 1. Analysis is not finished until it is shared

An analysis that lives only inside your R session ends when you close the laptop. In a Kenyan research or NGO workflow, your outputs have audiences that do not use R at all: a program officer who opens the results in Excel, a partner county team that ingests JSON in a dashboard, a supervisor who wants the cleaned dataset for a follow-up survey. Exporting is therefore not a chore at the end of a project; it is part of the analysis itself.

In this module you will produce four real exports from the course datasets, all of them into the `outputs/` folder:

- a CSV of the Africa-2007 gapminder slice,
- a CSV of Kenya's 12-row gapminder time series,
- a two-sheet Excel workbook summarizing the 2007 gapminder data per continent,
- an RDS file of a minimally cleaned binti household survey table.

The datasets come from Module 12. Load them as before, and make sure the `outputs/` folder exists before anything is written:

```r
library(dplyr)
library(readr)

source(file.path("data", "gapminder", "load_data.R"))
binti <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)

dir.create(file.path("outputs"), showWarnings = FALSE, recursive = TRUE)
```

`dir.create()` with `showWarnings = FALSE` does nothing harmful if `outputs/` already exists, which is exactly what you want in a script that many people will re-run.

## 2. Writing CSVs with write_csv()

`readr::write_csv()` is the counterpart of `read_csv()`. It takes a data frame and a path, and writes a plain-text CSV that any tool can open:

```r
africa_2007 <- gapminder |> filter(year == 2007, continent == "Africa")
kenya <- gapminder |>
  filter(country == "Kenya") |>
  select(country, year, lifeExp, pop, gdpPercap)

nrow(kenya)
#> [1] 12

kenya_path <- file.path("outputs", "kenya-lifeexp_gapminder_2026.csv")
write_csv(kenya, kenya_path)

readLines(kenya_path, n = 1)
#> [1] "country,year,lifeExp,pop,gdpPercap"

kenya_check <- read_csv(kenya_path, show_col_types = FALSE, progress = FALSE)
nrow(kenya_check)
#> [1] 12
```

Kenya appears once per survey year, and the years run 1952 to 2007 in steps of 5, which is 12 rows. Always read back a few lines after writing: the cheapest data-quality check in existence is to look at your own output.

Missing values and quoting are the two details that trip people up. By default `write_csv()` writes missing values as the literal text `NA`, and any field containing the delimiter, a quote, or a newline is wrapped in double quotes:

```r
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

na_demo_path2 <- file.path("outputs", "na-demo-notes-missing_2026.csv")
write_csv(na_demo, na_demo_path2, na = "MISSING")
readLines(na_demo_path2)
#> [1] "county,cash_amount_kes,note"
#> [2] "Kisumu,15000,\"M-Pesa disbursement, confirmed\""
#> [3] ",MISSING,\"cash pending, follow up\""
#> [4] "Homa Bay,8000,MISSING"
```

The `na` argument exists because downstream tools disagree about what a missing value should look like on disk: readr writes the literal `NA`, blanks are common in spreadsheets (`na = ""`), and reporting portals often want an explicit sentinel such as `MISSING`. Pick the representation your reader expects and record the choice in your documentation. The quoting behavior is correct CSV by default: the comma inside a note would otherwise split one field into two when the file is read back.

## 3. RDS files: fast, faithful, R-only

A CSV round trip loses R's type information: dates become text, factors become text, tibble classes disappear. RDS files store a single R object exactly as it lives in memory, and they read back faster than CSV because no parsing is needed:

```r
kenya_rds_path <- file.path("outputs", "kenya-timeseries_gapminder_2026.rds")
write_rds(kenya, kenya_rds_path)

kenya_back <- readRDS(kenya_rds_path)
identical(kenya, kenya_back)
#> [1] TRUE
```

That `identical()` returning `TRUE` is the whole point: an RDS round trip is lossless, including column types and attributes.

The caveat is that RDS is an R-only, and partly version-bound, format. Files written by one R version may not be readable by older R versions, so an RDS file is a poor choice for long-term archiving or for sharing with colleagues who use Python, Excel, or a GIS tool. The course convention is:

- CSV (or Excel or JSON) whenever a non-R audience or long shelf life is involved;
- RDS for fast, faithful intermediate results between your own scripts.

## 4. save() and load(): bundles of objects

`save()` writes one or more named objects into a single `.RData` file, and `load()` restores them under their original names:

```r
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
```

`save()` is convenient when a whole set of objects belongs together, for example the intermediate tables of one analysis stage. Two cautions: `load()` restores objects under their original names, so it can silently overwrite variables you already had; and RStudio can save and reload your whole workspace automatically, which is a habit worth disabling (Tools > Global Options, untick "Restore .RData into workspace at startup"). For single objects, prefer the explicit `write_rds()` / `readRDS()` pair used in Section 5.

## 5. Excel workbooks with writexl

Excel remains the lingua franca of program reporting, so a well-built workbook is a valuable export. The `writexl` package writes a data frame per sheet, with sheet names taken from a named list:

```r
library(writexl)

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

xlsx_path <- file.path("outputs", "continent-summary-2007_gapminder_2026.xlsx")
write_xlsx(
  list(continent_summary = continent_summary_2007, country_details = continent_details_2007),
  xlsx_path
)

library(readxl)
summary_back <- read_excel(xlsx_path, sheet = "continent_summary")
nrow(summary_back)
#> [1] 5
```

The summary sheet has one row per continent, and gapminder has exactly five continents, so reading it back yields 5 rows. Verify both sheets by reading them back rather than trusting the write; a workbook whose second sheet silently failed is a real and embarrassing failure mode.

Note also what we did not do: no binary `.xlsx` file is committed to the repository. The workbook is generated by the script at runtime from the source data, which keeps the repo light and the workflow reproducible.

## 6. JSON with toJSON()

JSON is the exchange format for web dashboards and APIs. `jsonlite::toJSON()` converts a data frame to JSON text; `dataframe = "rows"` writes one JSON object per row, which is the shape most APIs expect, and `pretty = TRUE` adds indentation for human-readable output:

```r
library(jsonlite)

kenya_json <- toJSON(kenya, dataframe = "rows", pretty = TRUE)
json_path <- file.path("outputs", "kenya-timeseries_gapminder_2026.json")
writeLines(kenya_json, json_path)

substr(kenya_json, 1, 120)
#> the first characters of a pretty, row-oriented JSON array

kenya_json_back <- fromJSON(json_path)
dim(kenya_json_back)
#> [1] 12  5
```

The round trip returns a data frame with 12 rows and 5 columns, matching `kenya`. Two differences from CSV are worth noticing: JSON tags every field with its name, so the file is larger, and `fromJSON()` can simplify nested structures, which you already saw in Module 12 with `simplifyDataFrame = FALSE`.

## 7. A first look at ggsave()

Figures are exports too. Once you have a ggplot2 plot object, `ggsave()` writes it to a file, with the format inferred from the file extension:

```r
# library(ggplot2)
# kenya_plot <- ggplot(kenya, aes(x = year, y = lifeExp)) +
#   geom_line(linewidth = 1)
# ggsave(
#   file.path("outputs", "kenya-lifeexp_gapminder_2026.png"),
#   kenya_plot,
#   width = 6,
#   height = 4
# )
```

This block is left commented because plots arrive in Module 18; the pattern to remember is simply that `ggsave()` takes a path in `outputs/` and a plot object, and that `linewidth` (not `size`) controls line thickness.

## 8. Export hygiene: protect the raw, name things well

Three rules keep a multi-week project from becoming a folder of mysteries.

First, never overwrite raw data. The files under `data/` are inputs; your scripts read them and write results elsewhere. If a "cleaned" version of a raw file is ever written back over the original, the evidence for every downstream number is gone. This is why every export in this course goes to `outputs/`.

Second, keep exports in one place. A single `outputs/` folder means you can find last week's result, and one `unlink()` can clean the lot:

```r
list.files(file.path("outputs"))
#> your exported CSV, XLSX, JSON and RDS files
#> # unlink(file.path("outputs"), recursive = TRUE)  # cleans everything - use deliberately
```

Third, follow the naming convention from `data/README.md`: `dataset-name_source_year.csv`, all lowercase, hyphens between words and underscores between the parts. Every export in this module follows it: `kenya-lifeexp_gapminder_2026.csv`, `continent-summary-2007_gapminder_2026.xlsx`, `binti-households-minimal-clean_binti-rising_2026.rds`. The year is the data's year (2026 for the synthetic binti survey), and the source segment says where the data came from. A name like `final_v3_REAL.xlsx` tells a future reader nothing; a convention-compliant name tells them dataset, origin, and vintage before they open the file.

Finally, verify every export by reading it back, as done in every section above. `file.info()` even shows byte sizes if you want a quick existence-and-nonempty check:

```r
file.info(kenya_path)$size
#> a positive number of bytes
```

## Key Takeaways

- `write_csv()` produces plain-text CSV, writes missing values as the literal text `NA` by default (set `na = ""` or `na = "MISSING"` for other readers), and quotes fields containing delimiters automatically.
- `write_rds()` / `readRDS()` round trip a single R object losslessly and load faster than CSV, but RDS is R-specific and partly version-bound, so never use it for long-term archives or non-R audiences.
- `save()` / `load()` bundle several objects into one `.RData` file and restore them by their original names, which is convenient but can silently overwrite variables.
- `writexl::write_xlsx()` builds multi-sheet workbooks from a named list, with sheet names taken from the list names; verify sheets by reading them back.
- `jsonlite::toJSON(..., dataframe = "rows", pretty = TRUE)` writes row-oriented JSON that dashboards expect, and `fromJSON()` restores a data frame.
- Export hygiene: never overwrite raw data, write only into `outputs/`, name files `dataset-name_source_year` in lowercase, and read back every export.

## Checklist before Module 14

- [ ] I can write a CSV with `write_csv()` and explain what the `na` and quoting arguments do.
- [ ] I have exported the Africa-2007 and Kenya CSVs, the two-sheet workbook, and the cleaned-binti RDS by running the module script.
- [ ] I can explain when RDS is the right format and when it is the wrong one.
- [ ] I can name my exports according to the `dataset-name_source_year` convention without looking it up.
- [ ] I have confirmed that my scripts never write into `data/`.

**Next:** Module 14 - Data cleaning: missing values, duplicates, type coercion, where the minimal binti clean-up from this module becomes a systematic workflow.

## Free YouTube video and hands-on practice

Open the [free Module 13 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-13-exporting-data). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
