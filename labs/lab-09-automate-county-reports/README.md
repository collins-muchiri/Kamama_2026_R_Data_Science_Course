# Lab 09 - Automate county reports

Supports Module 29 (automation: scripts, purrr, scheduling) and Module 30
(automated reporting). Estimated time: 75-90 minutes.

## The story

Every county data officer in the Binti Rising programme needs the same
two artifacts: their county's rows as a CSV for the spreadsheet, and a
one-page HTML snapshot for the county meeting. Doing this by hand for
five counties is ten separate chances to paste Turkana numbers into a
Kilifi page. Module 29 automated the calculations and Module 30 automated
the document; this lab chains the two. `purrr::walk2()` exports one CSV
per county, `writeLines()` builds ONE parameterized R Markdown template,
and `rmarkdown::render()` produces one report per county - with every
render step guarded so the script still finishes, with an honest message,
on a machine that lacks pandoc.

## What you will practice

- `purrr::walk2()` over counties and file paths, exporting one CSV per
  county into `outputs/county/`
- Slugged, date-stamped output names that never overwrite each other
- `writeLines()` to build a parameterized R Markdown template into
  `outputs/reports/`
- A YAML header with `params: county` and chunks that filter the survey
  rows to that county
- A computed summary table with `knitr::kable()` plus a small `ggplot`
  inside the template
- `rmarkdown::render(params = list(county = ...))` behind an
  `rmarkdown::pandoc_available()` guard
- Verifying that every expected output exists before declaring success

## The data

Load the raw export with `source(file.path("data", "binti-rising",
"load_data.R"))`, which calls `readr::read_csv()` and puts `binti_raw`
in your session. Clean compactly, exactly as Module 30 does: collapse
the three doubled submission ids (BR-0100, BR-0125, BR-0251) with
`dplyr::distinct(submission_id, .keep_all = TRUE)` and strip the comma
thousands separators from `cash_amount_kes`, so every exported file
carries the same fixed types. The five counties - Tana River, Turkana,
Kilifi, Samburu, and Garissa - should come from the data with
`sort(unique(binti$county))` rather than being retyped from memory. The
template must be self-contained: `render()` knits in a fresh session
whose working directory is the template's own folder, so the template
reads the CSV with a path relative to itself.

## Tasks

1. **Load and clean.** Source the loader, apply the two compact fixes
   above, and verify both with `sum(duplicated(...))` and
   `class(cash_amount_kes)`.
2. **Counties, slugs, and paths.** Build the county vector from the
   data, turn each name into a slug with `tolower(gsub(" ", "-", ...))`
   (Module 29's convention), and construct one output path per county
   under `outputs/county/`. Check `any(duplicated(paths))` is FALSE.
3. **Export with walk2.** `dir.create()` the output folder, then
   `purrr::walk2()` over counties and paths: filter the rows for that
   county, `readr::write_csv()` them, and log each export with
   `message()` including the county and its row count (computed, never
   hardcoded).
4. **Verify the exports.** `list.files()` the folder, confirm the count
   equals the number of counties with a named `stopifnot()`, and read
   one file back to confirm it holds exactly one county's rows.
5. **Write the template.** Build the template lines and
   `writeLines()` them to `outputs/reports/county_report.Rmd`. The YAML
   header declares `params: county` with a default value; the chunks
   read the CSV relative to the template folder, apply the same two
   cleaning fixes, filter to `params$county`, print a computed summary
   table with `knitr::kable()`, and draw a small `ggplot` histogram of
   displacement days. Confirm the file exists.
6. **Render one report by hand.** Behind
   `if (rmarkdown::pandoc_available())`, render the template once with
   `params = list(county = ...)`, a date-stamped `output_file`, and
   `quiet = TRUE`. In the `else` branch, print two `message()` lines
   explaining that pandoc is missing and where to get it.
7. **Batch render and verify.** Render one report per county through
   the same guard, then build a verification data frame with county,
   file name, `file.exists()`, and size in KB, and print it. Finish
   with a `message()` reporting how many reports are on disk.

## Hints

- Module 29's `walk2()` section exports these same county CSVs; Module
  30 builds this same template and renders it the same way. Keep both
  scripts open beside the lab.
- `rmarkdown::render()` knits in a fresh session with the working
  directory set to the folder holding the template - from
  `outputs/reports/`, the project data folder is two levels up.
- Report file names follow Module 30's convention:
  `county_report_<county_slug>_<YYYY-MM-DD>.html` with underscores in
  the slug. ISO dates sort alphabetically into chronological order,
  which is why `format(Sys.Date())` stamps the names.
- `pandoc` ships with RStudio Desktop; the guard exists so the script
  degrades gracefully on machines that do not have it.

## Starter and solution

Work through the numbered `# TODO` markers in `starter.R` top to bottom.
Open `solution.R` only after you have attempted the step, and compare
with the `#>` comments, which show the expected shape of the printed
output.

## Expected output

All checks below are structural - verify each one with code, and never
trust a memorized number.

- `outputs/county/` holds exactly one CSV per county:
  `length(list.files(file.path("outputs", "county")))` equals
  `length(binti_counties)`, each export message reports its own row
  count, and the file read back contains exactly one distinct county.
- `outputs/reports/county_report.Rmd` exists:
  `file.exists(template_path)` prints TRUE.
- When pandoc is available, the verification table prints
  `exists = TRUE` for every county and every report name matches
  `county_report_<slug>_<date>.html`.
- When pandoc is unavailable, the script prints the informative
  messages instead, and the same table honestly reports `exists = FALSE`
  - an expected outcome of this lab, not a failure.
- The final message reports the number of reports on disk as a computed
  count.

## Self-check questions

1. Why is one template plus a loop safer than five hand-copied
   documents?
2. Why must the template read the CSV with a path relative to its own
   folder instead of the project root?
3. What does `params$county` mean inside a chunk, and where does its
   value come from during `render()`?
4. Why guard the batch render with `rmarkdown::pandoc_available()`
   instead of letting `render()` fail on its own?
