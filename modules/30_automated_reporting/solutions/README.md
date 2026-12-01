# Module 30 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1

```r
note_lines <- c(
  "---",
  "title: \"County note: `r params$county`\"",
  "params:",
  "  county:",
  "    value: \"Kilifi\"",
  "output:",
  "  html_document:",
  "    toc: false",
  "---",
  "",
  "```{r setup, include = FALSE}",
  "knitr::opts_chunk$set(echo = FALSE, message = FALSE)",
  "```",
  "",
  "```{r data, include = FALSE}",
  "binti <- readr::read_csv(file.path('..', '..', 'data', 'binti-rising',",
  "                          'kobo-household-survey_synthetic_2026.csv'))",
  "binti <- binti |> dplyr::distinct(submission_id, .keep_all = TRUE)",
  "households <- nrow(dplyr::filter(binti, county == params$county))",
  "```",
  "",
  "Households surveyed in `r params$county`: **`r households`**."
)

note_path <- file.path("outputs", "reports", "county_note.Rmd")
writeLines(note_lines, note_path)

rmarkdown::render(
  input       = note_path,
  output_file = paste0("county_note_default_", format(Sys.Date()), ".html"),
  output_dir  = file.path("outputs", "reports"),
  quiet       = TRUE
)

rmarkdown::render(
  input       = note_path,
  params      = list(county = "Turkana"),
  output_file = paste0("county_note_turkana_", format(Sys.Date()), ".html"),
  output_dir  = file.path("outputs", "reports"),
  quiet       = TRUE
)

file.exists(file.path("outputs", "reports",
                      paste0("county_note_default_", format(Sys.Date()), ".html")))
#> TRUE
file.exists(file.path("outputs", "reports",
                      paste0("county_note_turkana_", format(Sys.Date()), ".html")))
#> TRUE
```

The second render did not overwrite the first because each call supplied a distinct `output_file`; without that, render() would have reused the name derived from the template and clobbered the earlier report. Note also that the template reads its own data, because render() knits in a fresh session.

## Exercise 2

```r
report_date <- format(Sys.Date())

slugs <- tolower(gsub(" ", "_", binti_counties))

expected_names <- paste0("county_report_", slugs, "_", report_date, ".html")
expected_names

any(duplicated(expected_names))   # FALSE
length(expected_names)            # 5
```

With a day-first format such as `%d-%m-%Y`, alphabetical order no longer matches chronological order: `02-01-2026` sorts before `31-12-2025`. The ISO year-first default keeps folders sorted by time, which is the whole point of stamping.

## Exercise 3

```r
render_county_report <- function(county, template, dir, date) {
  if (!rmarkdown::pandoc_available()) {
    message("Pandoc is not available; no report was rendered.")
    return(invisible(NULL))
  }
  slug        <- tolower(gsub(" ", "_", county))
  output_file <- paste0("county_note_", slug, "_", date, ".html")
  message("Rendering ", county, " -> ", output_file)
  rmarkdown::render(
    input       = template,
    params      = list(county = county),
    output_file = output_file,
    output_dir  = dir,
    quiet       = TRUE
  )
  invisible(file.path(dir, output_file))
}

kilifi_path <- render_county_report(
  "Kilifi",
  template = file.path("outputs", "reports", "county_note.Rmd"),
  dir      = file.path("outputs", "reports"),
  date     = format(Sys.Date())
)

file.exists(kilifi_path)   # TRUE when pandoc was available
```

Unlike the bare `render()` call in Exercise 1, the function owns the guard, the slug logic, and the file naming, and it reports its result as a path you can verify - one reusable step instead of a copy-edited call per county.

## Exercise 4

```r
nrow(dplyr::filter(binti, county == "Kilifi", respondent_age >= 15))  # computed
nrow(dplyr::filter(binti, county == "Kilifi", respondent_age >= 40))  # smaller

note_lines_v2 <- c(
  "---",
  "title: \"County note: `r params$county`\"",
  "params:",
  "  county:",
  "    value: \"Kilifi\"",
  "  min_age:",
  "    value: 15",
  "output:",
  "  html_document:",
  "    toc: false",
  "---",
  "",
  "```{r setup, include = FALSE}",
  "knitr::opts_chunk$set(echo = FALSE, message = FALSE)",
  "```",
  "",
  "```{r data, include = FALSE}",
  "binti <- readr::read_csv(file.path('..', '..', 'data', 'binti-rising',",
  "                          'kobo-household-survey_synthetic_2026.csv'))",
  "binti <- binti |> dplyr::distinct(submission_id, .keep_all = TRUE)",
  "sample <- dplyr::filter(binti,",
  "                        county == params$county,",
  "                        respondent_age >= params$min_age)",
  "households <- nrow(sample)",
  "```",
  "",
  "Respondents aged `r params$min_age` and above in `r params$county`: ",
  "**`r households`**."
)

note_v2_path <- file.path("outputs", "reports", "county_note_v2.Rmd")
writeLines(note_lines_v2, note_v2_path)

for (min_age in c(15, 40)) {
  rmarkdown::render(
    input       = note_v2_path,
    params      = list(county = "Kilifi", min_age = min_age),
    output_file = paste0("county_note_kilifi_min", min_age, "_",
                         format(Sys.Date()), ".html"),
    output_dir  = file.path("outputs", "reports"),
    quiet       = TRUE
  )
}

rmarkdown::render(
  input       = note_v2_path,
  params      = list(min_age = 40),
  output_file = paste0("county_note_default_county_min40_",
                       format(Sys.Date()), ".html"),
  output_dir  = file.path("outputs", "reports"),
  quiet       = TRUE
)
```

The third render used Kilifi: parameters you do not supply fall back to their YAML defaults, so `county` stayed `"Kilifi"` while `min_age` took the supplied 40. The 40-plus render reports the smaller count, because every respondent counted at 40 is also counted at 15 but not vice versa.

## Exercise 5

```r
if (rmarkdown::pandoc_available()) {
  for (county in binti_counties) {
    render_county_report(
      county,
      template = file.path("outputs", "reports", "county_note_v2.Rmd"),
      dir      = report_dir,
      date     = format(Sys.Date())
    )
  }
}

expected <- file.path(
  report_dir,
  paste0("county_note_", tolower(gsub(" ", "_", binti_counties)), "_",
         format(Sys.Date()), ".html")
)

verification <- data.frame(
  county  = binti_counties,
  file    = basename(expected),
  exists  = file.exists(expected),
  size_kb = round(file.size(expected) / 1024, 1)
)
print(verification)
#> one row per county; exists is TRUE when pandoc rendered the batch
```

When pandoc is unavailable the loop must skip rendering entirely with an informative message, and every `exists` value would be FALSE - which is exactly the situation the guard and the `exists` column are designed to surface instead of hide.

## Exercise 6

```r
build_report_pack <- function(counties, template, dir, date) {
  if (!rmarkdown::pandoc_available()) {
    message("Pandoc is not available; writing an empty manifest.")
    manifest <- data.frame(
      county  = counties,
      file    = NA_character_,
      exists  = FALSE,
      size_kb = NA_real_
    )
  } else {
    paths <- character(length(counties))
    for (i in seq_along(counties)) {
      slug        <- tolower(gsub(" ", "_", counties[i]))
      output_file <- paste0("county_note_", slug, "_", date, ".html")
      message("Rendering ", counties[i], " -> ", output_file)
      rmarkdown::render(
        input       = template,
        params      = list(county = counties[i]),
        output_file = output_file,
        output_dir  = dir,
        quiet       = TRUE
      )
      paths[i] <- file.path(dir, output_file)
    }
    manifest <- data.frame(
      county  = counties,
      file    = basename(paths),
      exists  = file.exists(paths),
      size_kb = round(file.size(paths) / 1024, 1)
    )
  }
  write.csv(
    manifest,
    file.path(dir, paste0("report_manifest_", date, ".csv")),
    row.names = FALSE
  )
  invisible(manifest)
}

invisible(build_report_pack(
  binti_counties,
  template = file.path("outputs", "reports", "county_note_v2.Rmd"),
  dir      = report_dir,
  date     = format(Sys.Date())
))

read.csv(file.path(report_dir,
                   paste0("report_manifest_", format(Sys.Date()), ".csv")))
```

Three changes make this monthly: schedule a script that sources `build_report_pack()` so it runs unattended (Module 29), derive the `date` argument from `format(Sys.Date())` inside the function so each month stamps its own files, and keep the manifest - or a purrr-walked summary of it - as the artifact the scheduler emails or logs, so a missed county is visible without opening any HTML.

## Where to go next

Tick Module 30 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 31.
