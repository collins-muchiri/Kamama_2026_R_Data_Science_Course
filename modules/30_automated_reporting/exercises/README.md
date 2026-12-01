# Module 30 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(rmarkdown)
library(dplyr)
library(readr)
library(stringr)
library(ggplot2)

binti <- readr::read_csv(file.path(
  "data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"
))
binti <- binti |>
  distinct(submission_id, .keep_all = TRUE) |>
  mutate(cash_amount_kes = as.numeric(str_remove_all(cash_amount_kes, ",")))

binti_counties <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")

report_dir <- file.path("outputs", "reports")
dir.create(report_dir, recursive = TRUE, showWarnings = FALSE)
```

## Exercise 1 - A minimal parameterized note (Easy)

1. Use `writeLines()` to create `outputs/reports/county_note.Rmd`: a YAML header with `title: "County note: `r params$county`"` and a `params:` block giving `county` the default value `"Kilifi"`, followed by one hidden chunk that reads the binti CSV with the relative path `file.path("..", "..", "data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")`, drops duplicate submission ids, stores `households <- nrow(filter(binti, county == params$county))`, and one visible sentence printing `households`.
2. Render it twice with `rmarkdown::render()`: once with the default params and once with `params = list(county = "Turkana")`, giving each render its own `output_file` (include `format(Sys.Date())` in the name).
3. Verify both files with `file.exists()`, then answer in a comment: why did the second render not overwrite the first?

## Exercise 2 - Date-stamped, collision-free names (Easy)

1. Compute `report_date <- format(Sys.Date())` and build `expected_names`, a character vector of `"county_report_<slug>_<date>.html"` for all five counties in `binti_counties` (use `tolower(gsub(" ", "_", county))` for the slug).
2. Print the vector, then verify `any(duplicated(expected_names))` is FALSE and `length(expected_names)` is 5.
3. In a comment: what breaks if you stamp names with a format like `%d-%m-%Y` instead of the ISO default?

## Exercise 3 - A guarded render function (Medium)

1. Write `render_county_report(county, template, dir, date)` that returns the output path invisibly, messages `"Rendering <county> -> <file>"` first, and returns `invisible(NULL)` with an informative message when `rmarkdown::pandoc_available()` is FALSE.
2. Use it to render `county_note.Rmd` from Exercise 1 for Kilifi with a date-stamped file name.
3. Verify with `file.exists()` on the returned path, and state in a comment what the function does differently from the bare `rmarkdown::render()` call in Exercise 1.

## Exercise 4 - A second parameter (Medium)

1. Rebuild the template from Exercise 1 as `county_note_v2.Rmd` with a second parameter: `min_age`, default value `15`. The data chunk must filter `respondent_age >= params$min_age` in addition to the county filter, and the sentence must print both the threshold and the resulting count.
2. Before rendering, compute in the console: `nrow(filter(binti, county == "Kilifi", respondent_age >= 15))` and the same with `>= 40`, and predict which one the `min_age = 40` render will report.
3. Render Kilifi twice (`min_age = 15` and `min_age = 40`, distinct file names), then render once supplying only `min_age = 40` and no county. Which county did the third render use, and why?

## Exercise 5 - Batch render and verify (Medium)

1. Using `render_county_report()` from Exercise 3, loop over `binti_counties` and render every county from `county_note_v2.Rmd` (with its default `min_age`) into `report_dir` with date-stamped names.
2. Build a `verification` data frame with columns `county`, `file` (basename only), `exists` (`file.exists()`), and `size_kb` (`round(file.size(...) / 1024, 1)`), and print it.
3. In a comment: what exactly your loop should do instead when `rmarkdown::pandoc_available()` is FALSE, and how the `exists` column would look in that case.

## Exercise 6 - The full reporting pack (Hard)

1. Write `build_report_pack(counties, template, dir, date)` that renders every county (guarded exactly as in Exercise 3), writes `outputs/reports/report_manifest_<date>.csv` with columns `county`, `file`, `exists`, `size_kb` via `write.csv(..., row.names = FALSE)`, and returns the manifest data frame invisibly.
2. Run it for the five counties, then read the manifest back with `read.csv()` and print it.
3. In comments: three concrete changes you would make to run this pack automatically on the first of every month, connecting each change to something from Module 29 (scripts, purrr, scheduling) or this module (params, names, manifest).

## Setup note for Exercise 6

If `render_county_report()` lives in your `exercises.R` from Exercise 3, keep it there; `build_report_pack()` may call it or inline the same guarded `rmarkdown::render()` call - both are correct as long as the guard exists.
