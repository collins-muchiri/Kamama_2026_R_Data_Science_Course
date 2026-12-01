# ============================================================
# Module 11 - Working with files and paths
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("here")  # run once, first time only
library(here)

# ---- 1. Where am I? getwd() and relative paths ------------

# R resolves every relative path against the working directory.
getwd()
#> [1] ".../Kamama_2026_R_Data_Science_Course"  (your own machine's path)

# Everything in this script assumes the working directory is the
# course project root - the folder that contains README.md.
file.exists("README.md")
#> [1] TRUE

# ---- 2. Absolute vs relative paths ------------------------

# Absolute paths start at the top of the file system and name every
# folder on the way:
#   Linux/macOS: /home/ackee/projects/Kamama_2026_R_Data_Science_Course/data
#   Windows:     C:/Users/ackee/projects/Kamama_2026_R_Data_Science_Course/data
# Relative paths start where the working directory is:
#   data/binti-rising/kobo-household-survey_synthetic_2026.csv
#
# Absolute paths break the moment a colleague, a lab computer, or
# future-you has a different folder layout. Relative paths anchored
# at the project root travel with the project.

binti_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
binti_path
#> [1] "data/binti-rising/kobo-household-survey_synthetic_2026.csv"

file.exists(binti_path)
#> [1] TRUE   (with the course data in place)

# ---- 3. The setwd() trap and RStudio Projects -------------

# BROKEN ON PURPOSE - uncomment this line to see the (social) problem:
# setwd("/home/ackee/Desktop/my-stuff/kamama-course")
#
# A shared script that calls setwd() silently assumes a folder
# layout nobody else has. The fix is not a smarter setwd() - it is
# a Project.

# An RStudio Project (.Rproj) binds a folder to R:
#   - double-click the .Rproj (or File > Open Project) and R opens
#     with the working directory set to the project root;
#   - the Environment history and open files travel with the project;
#   - every script in this course assumes you are inside it.
# There is no setproj() in R - the Project IS the setting.

# ---- 4. file.path() and cross-platform paths --------------

# Windows DISPLAYS backslashes, but R accepts forward slashes on
# every platform. file.path() joins pieces with the correct
# separator for the current operating system, so the same script
# runs on Windows, macOS, and Linux.

file.path("outputs", "reports", "2026")
#> [1] "outputs/reports/2026"

paste0("outputs/", "reports", "/", "2026")   # works, but fragile
#> [1] "outputs/reports/2026"

# file.path() wins the moment a piece is missing, empty, or comes
# from a variable - it never produces doubled or lost slashes.

# ---- 5. here::here(): paths anchored to the project root --

# here() walks UP the folder tree looking for the project root
# (an .Rproj file, a .git folder, a .here file, ...), then builds
# paths from there. Scripts keep working even when the working
# directory has drifted into a subfolder.

here()
#> [1] ".../Kamama_2026_R_Data_Science_Course"

file.exists(here("data", "gapminder", "load_data.R"))
#> [1] TRUE

file.exists(here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
#> [1] TRUE

# Rule of thumb: file.path() for building paths, here() for
# anchoring them to the project root.

# ---- 6. Inspecting the file system ------------------------

dir.create("outputs", showWarnings = FALSE)   # silent if it already exists
file.exists("outputs")
#> [1] TRUE

file.info(binti_path)
#> a one-row data frame: size in bytes, isdir, permissions (mode),
#> and modification time (mtime)

list.files("data")
#> the course data folders, e.g. "binti-rising" and "gapminder"

list.files(file.path("data", "gapminder"))
#> the gapminder files, including load_data.R

list.files("outputs", recursive = TRUE)
#> empty for now; the files written below will appear here

# Nested folders in ONE call - recursive = TRUE builds every
# missing level at once:
dir.create(file.path("outputs", "reports", "2026"), recursive = TRUE, showWarnings = FALSE)
file.exists(file.path("outputs", "reports", "2026"))
#> [1] TRUE

# basename()/dirname() dissect a path:
basename(binti_path)
#> [1] "kobo-household-survey_synthetic_2026.csv"

dirname(binti_path)
#> [1] "data/binti-rising"

# ---- 7. Writing and reading text files in outputs/ --------

notes <- c(
  "Binti Rising - field notes",
  "Focus: early-warning alerts and cash transfers before floods",
  "Reminder: raw data lives in data/, exports go in outputs/"
)

notes_path <- file.path("outputs", "field_notes.txt")
writeLines(notes, notes_path)

file.exists(notes_path)
#> [1] TRUE

readLines(notes_path)
#> [1] "Binti Rising - field notes"
#> [2] "Focus: early-warning alerts and cash transfers before floods"
#> [3] "Reminder: raw data lives in data/, exports go in outputs/"

readLines(notes_path, n = 2)   # first two lines only
#> [1] "Binti Rising - field notes"
#> [2] "Focus: early-warning alerts and cash transfers before floods"

# ---- 8. Copying, renaming, cleaning up --------------------

backup_path <- file.path("outputs", "field_notes_backup.txt")
file.copy(notes_path, backup_path)
#> [1] TRUE

file.exists(backup_path)
#> [1] TRUE

draft_path <- file.path("outputs", "summary_draft.txt")
writeLines("Draft summary - rename after review.", draft_path)
final_path <- file.path("outputs", "summary_v1.txt")
file.rename(draft_path, final_path)
#> [1] TRUE

file.exists(draft_path)
#> [1] FALSE   - the rename moved it away

file.exists(final_path)
#> [1] TRUE

# unlink() deletes files or folders. Point it ONLY at paths you
# created yourself under outputs/ - never at course data.
unlink(backup_path)
file.exists(backup_path)
#> [1] FALSE

# The outputs/ folder now holds the surviving artifacts:
list.files("outputs", recursive = TRUE)
#> [1] "field_notes.txt" "summary_v1.txt"

# ---- 9. A note on the repo's .gitignore -------------------

# The course repository ships with a .gitignore: a list of patterns
# git should not track (bulky downloads, throwaway output, editor
# scratch files). Knowing what is ignored tells you which files
# travel with the repo and which must be regenerated by script -
# one more reason every artifact here is reproducible.

if (file.exists(".gitignore")) {
  cat("First lines of .gitignore:\n")
  cat(head(readLines(".gitignore"), 6), sep = "\n")
} else {
  message("No .gitignore here; view the latest one in the GitHub repository.")
}

# Done. Tick Module 11 in PROGRESS.md and move to the exercises.
