# Module 11 - Working with files and paths

**Estimated time:** 3 hours
**Prerequisites:** Module 10 (Debugging and error handling)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain what the working directory is and why every relative path depends on it.
2. Distinguish absolute from relative paths and argue why shared scripts should avoid both `setwd()` and absolute paths.
3. Use RStudio Projects (`.Rproj`) so a folder, its scripts, and its data open as one unit.
4. Build cross-platform paths with `file.path()` and anchor them to the project root with `here::here()`.
5. Inspect the file system with `file.exists()`, `file.info()`, `list.files()`, and `dir.create(recursive = TRUE)`.
6. Dissect paths with `basename()` and `dirname()`.
7. Read, write, copy, rename, and delete text files safely inside an `outputs/` folder, and explain what the repository's `.gitignore` does.

## 1. Where am I? getwd() and relative paths

R resolves every relative path against the **working directory** - the folder R assumes you are standing in. When you ask for `data/binti-rising/kobo-household-survey_synthetic_2026.csv`, R silently prepends the working directory. If that assumption is wrong, you get the Module 10 classic: `cannot open the connection`.

```r
getwd()
#> [1] ".../Kamama_2026_R_Data_Science_Course"   (yours shows your own machine)

file.exists("README.md")
#> [1] TRUE   (the working directory is the course project root)
```

Everything in this course assumes the working directory is the project root - the folder that contains `README.md`. That assumption is worth checking once at the start of every session, with `getwd()` or a quick `file.exists()`.

## 2. Absolute versus relative paths

An **absolute** path starts at the top of the file system and names every folder on the way:

- Linux/macOS: `/home/ackee/projects/Kamama_2026_R_Data_Science_Course/data`
- Windows: `C:/Users/ackee/projects/Kamama_2026_R_Data_Science_Course/data`

A **relative** path starts where the working directory is: `data/binti-rising/kobo-household-survey_synthetic_2026.csv`. Absolute paths break the moment a colleague, a lab computer, or future-you has a different folder layout. Relative paths anchored at the project root travel with the project.

```r
binti_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
binti_path
#> [1] "data/binti-rising/kobo-household-survey_synthetic_2026.csv"

file.exists(binti_path)
#> [1] TRUE   (with the course data in place)
```

## 3. The setwd() trap and RStudio Projects

A script that calls `setwd()` quietly assumes a folder layout that nobody else has. It runs on one machine, in one folder, and fails everywhere else - the definition of a script you cannot share.

```r
# BROKEN ON PURPOSE - uncomment this line to see the (social) problem:
# setwd("/home/ackee/Desktop/my-stuff/kamama-course")
```

The fix is not a smarter `setwd()`; it is a **Project**. An RStudio Project (a `.Rproj` file) binds a folder to R: double-click the file (or File > Open Project) and R opens with the working directory set to the project root and a clean environment. There is no `setproj()` function in R - the Project *is* the setting. Every script in this course assumes you are inside the course Project.

## 4. file.path() and cross-platform paths

Windows displays backslashes, but R accepts forward slashes on every platform. `file.path()` joins pieces with the correct separator for the current operating system, so the same script runs on Windows, macOS, and Linux.

```r
file.path("outputs", "reports", "2026")
#> [1] "outputs/reports/2026"
```

Hand-assembled paths with `paste0()` are fragile: one missing slash or one doubled slash and the connection fails. Make `file.path()` your default for every path you build from parts.

## 5. here::here(): anchored paths

`here()` walks up the folder tree looking for a project-root signal (an `.Rproj` file, a `.git` folder, a `.here` file), then builds paths from there. Scripts keep working even when the working directory has drifted into a subfolder - a common failure when knitting or sourcing.

```r
# install.packages("here")  # run once, first time only
library(here)

here()
#> [1] ".../Kamama_2026_R_Data_Science_Course"

file.exists(here("data", "gapminder", "load_data.R"))
#> [1] TRUE

file.exists(here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
#> [1] TRUE
```

Rule of thumb: `file.path()` for building paths, `here()` for anchoring them to the project root.

## 6. Inspecting the file system

Four functions cover everyday checks: `file.exists()` asks whether a path exists; `file.info()` returns size, permissions, and timestamps; `list.files()` lists a folder's contents; `dir.create()` makes new folders, and with `recursive = TRUE` it builds every missing level at once.

```r
dir.create("outputs", showWarnings = FALSE)   # silent if it already exists
file.exists("outputs")
#> [1] TRUE

file.info(binti_path)
#> a one-row data frame: size in bytes, isdir, mode, mtime, ...

list.files("data")
#> the course data folders, e.g. "binti-rising" and "gapminder"

dir.create(file.path("outputs", "reports", "2026"), recursive = TRUE, showWarnings = FALSE)
file.exists(file.path("outputs", "reports", "2026"))
#> [1] TRUE
```

Two small helpers dissect a path: `basename()` keeps the last piece, `dirname()` keeps everything before it.

```r
basename(binti_path)
#> [1] "kobo-household-survey_synthetic_2026.csv"

dirname(binti_path)
#> [1] "data/binti-rising"
```

## 7. Writing and reading text files

`writeLines()` writes a character vector to a file, one element per line, and `readLines()` reads it back, optionally limited with `n =`. This module writes only inside `outputs/`, a folder scripts may freely create and refill.

```r
notes <- c(
  "Binti Rising - field notes",
  "Focus: early-warning alerts and cash transfers before floods",
  "Reminder: raw data lives in data/, exports go in outputs/"
)

notes_path <- file.path("outputs", "field_notes.txt")
writeLines(notes, notes_path)

readLines(notes_path)
#> [1] "Binti Rising - field notes"
#> [2] "Focus: early-warning alerts and cash transfers before floods"
#> [3] "Reminder: raw data lives in data/, exports go in outputs/"

readLines(notes_path, n = 2)   # first two lines only
#> [1] "Binti Rising - field notes"
#> [2] "Focus: early-warning alerts and cash transfers before floods"
```

## 8. Copying, renaming, cleaning up

`file.copy()` duplicates a file, `file.rename()` moves it, and both return `TRUE` on success - combine them with `stopifnot()` from Module 10 to turn file operations into assertions. `unlink()` deletes files or folders; point it only at paths you created yourself under `outputs/`.

```r
backup_path <- file.path("outputs", "field_notes_backup.txt")
file.copy(notes_path, backup_path)
#> [1] TRUE

draft_path <- file.path("outputs", "summary_draft.txt")
writeLines("Draft summary - rename after review.", draft_path)
final_path <- file.path("outputs", "summary_v1.txt")
file.rename(draft_path, final_path)
#> [1] TRUE

file.exists(draft_path)    # the rename moved it away
#> [1] FALSE
file.exists(final_path)
#> [1] TRUE

unlink(backup_path)        # cleanup of our own artifact
file.exists(backup_path)
#> [1] FALSE
```

## 9. A note on the repo's .gitignore

The course repository ships with a `.gitignore`: a list of patterns git should not track - bulky downloads, throwaway output, editor scratch files. Knowing what is ignored tells you which files travel with the repo and which must be regenerated by script, which is one more reason every artifact in this course is reproducible.

```r
if (file.exists(".gitignore")) {
  cat(head(readLines(".gitignore"), 6), sep = "\n")
} else {
  message("No .gitignore here; view the latest one in the GitHub repository.")
}
#> the first few patterns of the repository's .gitignore
```

## Key Takeaways

- Everything is relative to the working directory, so know where you are with `getwd()`.
- `setwd()` and absolute paths make scripts machine-specific; RStudio Projects and `here::here()` make them portable.
- `file.path()` builds correct paths on every operating system; hand-assembled `paste0()` paths are fragile.
- `file.exists()`, `file.info()`, `list.files()`, and `dir.create(recursive = TRUE)` cover everyday file-system checks.
- Write, copy, rename, and delete only inside an `outputs/` folder you created, and let the `.gitignore` tell you what travels with the repo.

## Checklist before Module 12

- [ ] I can explain why `setwd()` is banned from shared scripts.
- [ ] I am working inside the course RStudio Project (the `.Rproj` file), not a loose script.
- [ ] I build every path with `file.path()` and anchor the important ones with `here::here()`.
- [ ] I can create, list, copy, rename, and delete files under `outputs/` without touching `data/`.
- [ ] I have read the repository's `.gitignore` and can say which course files git does not track.

**Next:** Module 12 - Importing data: CSV, Excel, JSON, where the carefully built paths finally load real datasets.

## Free YouTube video and hands-on practice

Open the [free Module 11 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-11-files-and-paths). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
