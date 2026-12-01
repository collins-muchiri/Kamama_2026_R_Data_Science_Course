# Module 11 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Locate yourself (Easy)

```r
getwd()
#> [1] ".../Kamama_2026_R_Data_Science_Course"   (yours shows your own machine)

binti_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
file.exists(binti_path)
#> [1] TRUE
```

`file.path()` joins pieces with the platform's separator and never produces doubled or lost slashes, while hand-typed `paste0()` breaks the moment a piece changes or a slash is mistyped.

## Exercise 2 - Split paths apart (Easy)

```r
paths <- c(
  "data/binti-rising/kobo-household-survey_synthetic_2026.csv",
  "outputs/reports/2026/summary.txt",
  "README.md"
)

path_frame <- data.frame(
  path = paths,
  folder = dirname(paths),
  name = basename(paths)
)
path_frame
#>                                               path                   folder
#> 1 data/binti-rising/kobo-household-survey_synthetic_2026.csv data/binti-rising
#> 2              outputs/reports/2026/summary.txt outputs/reports/2026
#> 3                                                   README.md                      .
#>                                                       name
#> 1                       kobo-household-survey_synthetic_2026.csv
#> 2                                                  summary.txt
#> 3                                                    README.md
```

`dirname("README.md")` returns `.` - shorthand for the current folder - because a bare file name has no directory part. `basename()` keeps the last component either way.

## Exercise 3 - Build a reporting tree (Medium)

```r
report_dir <- file.path("outputs", "reports", "2026", "kisumu")
dir.create(report_dir, recursive = TRUE, showWarnings = FALSE)

note_path <- file.path(report_dir, "kisumu-note_binti-rising_2026.txt")
writeLines(
  c(
    "Kisumu field note: early-warning drill reviewed with the team",
    "Kisumu field note: cash handover scheduled with the county desk",
    "Kisumu field note: school disruption follow-up planned"
  ),
  note_path
)

readLines(note_path)
file.exists(note_path)
#> [1] TRUE
```

With `recursive = TRUE`, `dir.create()` builds every missing level in one call; without it, the call fails if a parent folder does not exist yet.

## Exercise 4 - Take inventory (Medium)

```r
all_data_files <- list.files("data", recursive = TRUE)
all_data_files
#> every file under data/, in both binti-rising/ and gapminder/

survey_info <- file.info(file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
survey_info$size    # file size in bytes
survey_info$mtime   # last modification time

length(all_data_files)
#> one number per file found under data/
```

`file.info()` returns a one-row data frame per path, so `$size` and `$mtime` are the fields to report. The file count depends on your `data/` folder, so the code computes it rather than assuming it.

## Exercise 5 - Copy, rename, clean up (Medium)

```r
draft <- file.path("outputs", "kisumu_note_draft.txt")
backup <- file.path("outputs", "kisumu_note_backup.txt")
final <- file.path("outputs", "kisumu_note_final.txt")

writeLines("Kisumu note - working copy.", draft)
stopifnot(file.copy(draft, backup))
stopifnot(file.rename(draft, final))

stopifnot(
  file.exists(backup),
  !file.exists(draft),
  file.exists(final)
)

unlink(backup)
stopifnot(!file.exists(backup))
```

`file.copy()` and `file.rename()` return `TRUE` on success, so `stopifnot()` turns each operation into an assertion; `file.rename()` removes the original, which is why the draft must no longer exist afterwards. Cleanup stays inside `outputs/`, the folder this module owns.

## Exercise 6 - Anchor with here (Medium)

```r
library(here)

here()
#> the course project root, e.g. ".../Kamama_2026_R_Data_Science_Course"

here("data", "gapminder", "load_data.R")
here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")

file.exists(here("data", "gapminder", "load_data.R"))
#> [1] TRUE

file.exists(here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
#> [1] TRUE
```

`here()` walks up from the working directory until it finds a project-root signal (an `.Rproj` file, a `.git` folder, or a `.here` file) and builds every path from there, so the same call works even when the working directory has drifted into a subfolder - a plain relative path would break in that situation.

## Exercise 7 - A cleanup function with a guard (Hard)

```r
remove_output <- function(path) {
  stopifnot(
    "only files under outputs/ may be removed" = startsWith(path, "outputs"),
    "path must be a single character string" = is.character(path) && length(path) == 1
  )
  if (!file.exists(path)) {
    message("remove_output: nothing to remove at '", path, "'.")
    return(invisible(FALSE))
  }
  unlink(path)
  invisible(!file.exists(path))
}

scratch <- file.path("outputs", "scratch_note.txt")
writeLines("temporary", scratch)
remove_output(scratch)
file.exists(scratch)
#> [1] FALSE

tryCatch(
  remove_output("data/gapminder/load_data.R"),
  error = function(e) conditionMessage(e)
)
#> [1] "only files under outputs/ may be removed"
```

`remove_output()` applies Module 10's principle of failing fast and loudly: the `stopifnot()` guard refuses anything outside `outputs/` before `unlink()` can do damage, so course data can never be deleted by accident.

## Where to go next

Tick Module 11 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 12.
