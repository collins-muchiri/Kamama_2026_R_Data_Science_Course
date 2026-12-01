# ============================================================
# Module 37 - Capstone project: portfolio write-up and publishing
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
#
# No randomness is used in this file, so no set.seed() is needed
# here - but audit_project() below CHECKS for one in every file
# that samples or splits.
# ============================================================

# install.packages("dplyr")  # run once, first time only
library(dplyr)

# ---- 1. Setup ------------------------------------------------

dir.create("outputs", showWarnings = FALSE)

# ---- 2. Why a hygiene pass -----------------------------------

# Publishing hands your code to strangers and to future-you. Three
# defects survive almost every review:
#   - absolute paths (C:/, /Users/, /home/): the code breaks the
#     moment it leaves the machine it was written on;
#   - setwd(): the fingerprint of a script that only runs from one
#     folder, in one order, ever;
#   - an unseeded sample() or initial_split(): results no one -
#     including the author - can reproduce.
# audit_project() scans for all three and prints a pass-or-review
# checklist, so the fix list is explicit before the push.

# ---- 3. audit_project(): scan .R and .Rmd files ---------------

audit_one_file <- function(f) {
  lines <- readLines(f, warn = FALSE)
  needs_seed <- any(grepl("sample\\(|initial_split\\(", lines))
  has_seed   <- any(grepl("set\\.seed\\(", lines))
  tibble::tibble(
    file           = f,
    n_lines        = length(lines),
    absolute_paths = any(grepl("C:/|/Users/|/home/", lines)),
    setwd_found    = any(grepl("setwd\\(", lines)),
    seed_ok        = !needs_seed || has_seed
  )
}

audit_project <- function(project_dir = ".", exclude = character()) {
  r_files <- list.files(
    project_dir,
    pattern     = "\\.R$|\\.Rmd$",
    recursive   = TRUE,
    ignore.case = TRUE,
    full.names  = TRUE
  )
  r_files <- r_files[!basename(r_files) %in% exclude]
  if (length(r_files) == 0) {
    return(tibble::tibble(
      file = character(), n_lines = integer(),
      absolute_paths = logical(), setwd_found = logical(),
      seed_ok = logical()
    ))
  }
  dplyr::bind_rows(lapply(r_files, audit_one_file))
}

# Notes on the checks:
#   - they are text heuristics and read comments as readily as code;
#     the final check is always a human read;
#   - seed_ok is TRUE when the file uses no randomness at all, or
#     when a set.seed() appears somewhere in the file;
#   - the absolute-path pattern covers the forward-slash spellings
#     C:/, /Users/, and /home/.

# ---- 4. Run it on the course root (live demonstration) --------

# The exclusion is deliberate: audit_one_file() reads files as plain
# text, so without it the audit would flag its own grepl() pattern
# strings inside this script - a reminder that every automated check
# needs a human read.
this_script <- "37_capstone_publishing.R"

audit_results <- audit_project(".", exclude = this_script)

nrow(audit_results)
#> computed: the number of .R and .Rmd files found under the course
#> root (one per module folder, plus any exercises.R you created)

head(audit_results, 10)
#> the first ten scanned files with their three check columns

# ---- 5. Read the checklist verdict ---------------------------

flag_counts <- c(
  sum(audit_results$absolute_paths),
  sum(audit_results$setwd_found),
  sum(!audit_results$seed_ok)
)

audit_checklist <- tibble::tibble(
  check = c(
    "No absolute paths in .R/.Rmd files",
    "No setwd() calls in .R/.Rmd files",
    "set.seed() present wherever sample()/initial_split() is used"
  ),
  files_flagged = flag_counts,
  status = ifelse(flag_counts == 0, "PASS", "REVIEW")
)

audit_checklist
#> three rows, PASS or REVIEW per check, computed live from the
#> course's own files - a REVIEW row means read the flagged file
#> before dismissing it

audit_results |>
  filter(absolute_paths | setwd_found | !seed_ok)
#> one row per flagged file (zero rows when every file passes);
#> teaching examples often contain these patterns on purpose

# For YOUR capstone, run the same audit on your project folder and
# drive every row to PASS before publishing:
#   audit_project("path/to/your-capstone")

# ---- 6. sessionInfo(): the environment record ----------------

R.version.string
#> the R version string on your machine (yours will differ) -
#> record it in the report's reproducibility section

writeLines(
  capture.output(sessionInfo()),
  file.path("outputs", "sessionInfo.txt")
)
# -> outputs/sessionInfo.txt: the full R version, locale, and
#    attached-packages record for the report's appendix

file.exists(file.path("outputs", "sessionInfo.txt"))
#> TRUE

# ---- 7. The capstone README skeleton -------------------------

# Six fixed sections; Answer here: prompts mark what to fill in
# when you copy the template into your own repository.
template_lines <- c(
  "# Project title",
  "Answer here: a descriptive title, not final-project.",
  "",
  "## Question",
  "Answer here: the SMART data question, in one sentence.",
  "",
  "## Data",
  "Answer here: what the data is, source URL, license, download",
  "Answer here: date, and size - the record from data/README.md.",
  "",
  "## Method",
  "Answer here: the pipeline in order (import, clean, EDA, model,",
  "Answer here: evaluate, export) with script and folder names.",
  "",
  "## Findings",
  "Answer here: lead with the answer, then the evidence with its",
  "Answer here: units, then the caveat.",
  "",
  "## Reproducibility",
  "Answer here: packages needed, the seed value, and how to re-run",
  "Answer here: everything; attach or quote outputs/sessionInfo.txt.",
  "",
  "## Contact",
  "Answer here: name, GitHub handle, email."
)

writeLines(template_lines, file.path("outputs", "capstone_README_template.md"))

file.exists(file.path("outputs", "capstone_README_template.md"))
#> TRUE: copy this into your capstone repository and fill every
#> Answer here: line

# ---- 8. Publishing checklist ---------------------------------

# Run these steps in YOUR capstone repository, not in the course
# repository (Module 33 walks through the git mechanics):
#   1. Create the repository: github.com/new with a descriptive
#      name, or usethis::use_github() from inside the project.
#   2. Push everything: scripts, README, LICENSE, data
#      documentation, and outputs.
#   3. About (gear icon): add a one-sentence description and topics
#      such as r, data-science, capstone.
#   4. Confirm LICENSE (MIT, via usethis::use_mit_license("Your
#      Name")) and the data/README.md citations are in the tree.
#   5. Optional rendering: GitHub Pages from the repo settings, or
#      quarto publish gh-pages from the terminal for a Quarto
#      report; a Shiny app needs shinyapps.io or Posit Connect
#      instead (static hosts cannot run apps).
#   6. Profile -> Customize your pins: pin the capstone repository.

# ---- 9. Course complete --------------------------------------

# The final self-audit, in order:
#   [ ] audit_project() passes on my capstone folder
#   [ ] README has all six sections; Findings leads with the answer
#   [ ] sessionInfo() record ships with the capstone
#   [ ] LICENSE present; data license recorded in data/README.md
#   [ ] repo description and topics filled in; report viewable
#       online or shared as a rendered file
#   [ ] capstone pinned on my GitHub profile
#   [ ] Modules 35, 36, and 37 ticked in PROGRESS.md - Milestone 4
#       complete - and the capstone published

# Done. Tick Module 37 in PROGRESS.md and move to the exercises.
