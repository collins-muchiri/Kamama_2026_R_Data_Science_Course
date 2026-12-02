# Module 30 - Automated reporting: parameterized R Markdown

**Estimated time:** 3-6 hours
**Prerequisites:** Module 29 (Automation: scripts, purrr, scheduling)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain what parameterization adds to a report and why the YAML `params:` block is a contract between the template and whatever renders it.
2. Write a self-contained R Markdown template whose chunks read `params$county` and compute every number from the data at render time.
3. Render a template programmatically with `rmarkdown::render(input, params = list(...))` and steer the result with `output_file` and `output_dir`.
4. Build collision-proof, sortable output names from a county slug and `format(Sys.Date())`.
5. Guard batch rendering with `rmarkdown::pandoc_available()` and verify the produced files with `file.exists()` and `file.size()`.
6. Loop over the five Binti Rising counties to produce a complete date-stamped report pack plus a manifest in a single run.
7. Apply a reporting template strategy that separates the one-time template from the repeatable render step.

## 1. Why automate reports

Module 29 automated calculations: scripts that ran themselves, purrr that replaced copy-pasted code, schedules that triggered work while you slept. This module points that machinery at the most visible artifact data work produces: the report itself.

Suppose the Binti Rising program needs a monthly snapshot for each of five counties. The manual workflow copies last month's document, edits the county name in six places, updates the numbers, exports the HTML, and renames the file. Every one of those steps is a chance to label a Turkana report "Kilifi" or to paste a stale number, and none of them scales: a sixth county means doing the whole thing again. The automated workflow keeps one template and one parameter, and lets a loop produce all five reports identically every time.

Automation also improves honesty. When every number in a report is computed at render time from the data, there is no gap between the analysis and the document - the same principle Module 22 applied to whole projects.

## 2. What parameterized R Markdown is

An R Markdown file mixes three things in plain text: a YAML header of metadata, prose written in markdown, and fenced R chunks. Knitting the file runs the chunks in a fresh R session and weaves the results into a finished document, usually HTML. You met the format in Module 22; here we make it a machine-readable function.

A parameterized document declares its knobs in the YAML `params:` block:

````markdown
---
title: "Binti Rising county snapshot: `r params$county`"
date: "`r format(Sys.Date())`"
params:
  county:
    value: "Tana River"
output:
  html_document:
    toc: true
---
````

Read that block as a function signature: the document takes one argument, `county`, with a default value of "Tana River". Three properties matter. First, params are frozen: once the knit starts, `params$county` cannot change, so one knit produces exactly one coherent report. Second, the default value means the template always knits by hand, even with no arguments supplied. Third, the finished HTML contains results only, no R, so whoever receives it cannot accidentally rerun anything.

## 3. Referencing params inside chunk code

Inside chunks, `params` behaves like a read-only list:

```r
# inside a chunk of the template
county_data <- binti |> filter(county == params$county)

nrow(county_data)
#> the number of households for the county this render was given
```

Every number, label, and plot title downstream should derive from `params$county`. If you find yourself typing "Turkana" anywhere in the body of a parameterized template, stop: that is the copy-paste habit the parameter exists to kill.

One consequence of knitting deserves respect: `rmarkdown::render()` runs the chunks in a fresh R session, so your interactive workspace does not travel with the document. A robust template therefore loads its own packages and reads its own data, which is why the template built in this module is self-contained.

## 4. Writing the template with writeLines()

Why build the template from R instead of typing it in RStudio? So that one script can recreate the whole reporting pipeline from nothing - the reproducibility habit from Module 22, applied to the document layer. `writeLines()` writes a character vector to disk, one element per line:

```r
template_lines <- c(
  "---",
  "title: \"Binti Rising county snapshot: `r params$county`\"",
  "params:",
  "  county:",
  "    value: \"Tana River\"",
  "---",
  ""
)

writeLines(template_lines, file.path("outputs", "reports", "county_report.Rmd"))
```

The full template built in the module script adds three chunks: a data chunk that reads and cleans the Binti CSV, a summary chunk that computes the indicator table with `dplyr::summarise()` and prints it with `knitr::kable()`, and a plot chunk with a small `ggplot2` histogram. Two details in the data chunk repay attention:

- The template reads the CSV with a path relative to itself (`file.path("..", "..", "data", ...)`), because render() runs the knitting session with its working directory set to the folder that holds the template, `outputs/reports/`. From there, the project's data folder is two levels up.
- The cleaning mirrors Module 14: duplicate `submission_id` rows are dropped with `distinct()`, and the comma strings in `cash_amount_kes` are stripped with `stringr::str_remove_all()` before any mean is computed.

## 5. Rendering one report by hand

`rmarkdown::render()` is the function the knit button calls. Calling it yourself turns the template into a report with a parameter of your choosing:

```r
template_path <- file.path("outputs", "reports", "county_report.Rmd")
report_dir    <- file.path("outputs", "reports")

if (rmarkdown::pandoc_available()) {
  rmarkdown::render(
    input       = template_path,
    params      = list(county = "Turkana"),
    output_file = paste0("county_report_turkana_", format(Sys.Date()), ".html"),
    output_dir  = report_dir,
    quiet       = TRUE
  )
} else {
  message("Pandoc is not available; see the script for what to install.")
}
```

`params = list(county = "Turkana")` overrides the YAML default for this render only. `output_file` must be a file name, not a path; `output_dir` decides the folder. `quiet = TRUE` keeps the console readable during batch runs. Rendering requires pandoc, the converter that assembles the final document; it ships with RStudio Desktop, and `rmarkdown::pandoc_available()` tells you whether your machine has it - the same guard you first saw in Module 22.

## 6. Date-stamped output names

The file name is part of the report. A name that says what, where, and when can be sorted, searched, and never overwrites its predecessors:

```r
report_date <- format(Sys.Date())
report_date
#> today's date as YYYY-MM-DD, from the system clock

counties <- c("Tana River", "Turkana", "Kilifi", "Samburu", "Garissa")

slugs <- tolower(gsub(" ", "_", counties))
slugs
#> "tana_river" "turkana" "kilifi" "samburu" "garissa"

paste0("county_report_", slugs, "_", report_date, ".html")
#> five unique names such as county_report_turkana_2026-05-11.html
```

Two small habits do the work. `gsub(" ", "_", ...)` plus `tolower()` turns any county name into a safe slug, so the loop never has to special-case "Tana River". And `format(Sys.Date())` puts the date in ISO order (year first), so an alphabetical listing of the folder is automatically a chronological one.

## 7. A reporting template strategy

A template that survives contact with a real program follows a few rules:

1. One template, many renders. The template never changes when the county list changes; the loop does.
2. Self-contained with defaults. The template reads its own data and knits standalone, so a single county can be re-rendered by hand when a reviewer asks.
3. Cleaning lives in one place. The template applies the same `distinct()` and comma-stripping fixes as every other analysis of this data, so reports cannot quietly disagree with dashboards.
4. Date-stamped outputs and a manifest. Every render lands in `outputs/reports/` with a dated name, and the run records what it produced.

Wrapped in a function, the render step becomes one line per report:

```r
render_county_report <- function(county, template_path, report_dir, report_date) {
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
```

## 8. Batch rendering the five counties

Batch rendering is a loop plus a guard. The guard matters: a batch job that crashes halfway through on someone else's laptop is worse than one that refuses to start with a clear message.

```r
if (rmarkdown::pandoc_available()) {
  for (county in counties) {
    message("Rendering: ", county)
    render_county_report(county, template_path, report_dir, report_date)
  }
} else {
  message("Pandoc is not available, so the batch render was skipped.")
  message("Pandoc ships with RStudio Desktop, or install it from pandoc.org.")
}
```

Each iteration passes a different `params$county` into the same template. Nothing else changes between reports, which is exactly the point: the only difference between the Kilifi report and the Samburu report is the parameter.

## 9. Verifying the report pack

A report you have not verified is a rumor. After the loop, ask the file system whether every expected file actually exists and how big it is:

```r
expected <- file.path(
  report_dir,
  paste0("county_report_", slugs, "_", report_date, ".html")
)

verification <- data.frame(
  county  = counties,
  file    = basename(expected),
  exists  = file.exists(expected),
  size_kb = round(file.size(expected) / 1024, 1)
)
print(verification)
#> one row per county; exists is TRUE for every report the batch
#> produced, FALSE for any render that was skipped (computed)
```

A file size near zero would catch a render that produced an empty document; `exists` catches renders that never happened. Write the verification table to a manifest so the run leaves an audit trail:

```r
write.csv(
  verification,
  file.path(report_dir, paste0("report_manifest_", report_date, ".csv")),
  row.names = FALSE
)
```

The manifest is the thing you attach to the email that shares the report pack: it proves what was produced, when, and how large each file is.

## Key Takeaways

- A parameterized Rmd declares its knobs in the YAML `params:` block and reads them as `params$name`; they are frozen for the whole knit.
- `rmarkdown::render(input, params = list(...))` turns one template into a finished report; `output_file` and `output_dir` decide where it lands.
- render() knits in a fresh session, so a robust template loads its own packages and data and knits standalone with its YAML defaults.
- Slug and date file names (`tolower(gsub(" ", "_", county))` and `format(Sys.Date())`) keep a reports folder sortable and overwrite-free.
- Guard batch jobs with `rmarkdown::pandoc_available()`, then verify every expected file with `file.exists()` and `file.size()` and write a manifest.
- One template plus a loop replaces five hand-edited documents and removes the classic failure: a report labeled with one county and computed from another.

## Checklist before Module 31

- [ ] I can read a YAML `params:` block and say what each line does.
- [ ] I wrote (or rebuilt) a template that computes all of its numbers from `params$county` and knits standalone with its defaults.
- [ ] I rendered one report with `rmarkdown::render(params = list(...))` and chose its file name myself.
- [ ] I batch-rendered all five Binti counties in one loop behind a `pandoc_available()` guard.
- [ ] I verified the outputs with `file.exists()` and `file.size()` and wrote a manifest CSV.
- [ ] I ran the exercises and checked my answers against the solutions.

**Next:** Module 31 - Accessing APIs from R, where your automated reports learn to fetch their own data from live APIs instead of local files.

## Free YouTube video and hands-on practice

Open the [free Module 30 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-30-automated-reporting). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
