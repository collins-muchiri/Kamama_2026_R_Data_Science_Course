# ============================================================
# scripts/parse_check.R - mechanical course hygiene check
#
# Verifies, without executing course code:
#   1. every .R file in the course parses cleanly
#   2. every module directory has the Template A-H file set
#      (lesson README with objectives, exercises/, solutions/)
#
# Exit status 0 = all checks pass; non-zero = failures listed.
# Usage (from the course project root):  Rscript scripts/parse_check.R
# Base R only - no packages required.
# ============================================================

options(warn = 1)

if (!dir.exists("modules")) {
  stop("Run from the course project root (the folder containing modules/).")
}

failures <- character(0)

# ---- 1. Parse every R script in the repository --------------

r_files <- list.files(pattern = "[.]R$", recursive = TRUE, ignore.case = TRUE)
r_files <- r_files[!grepl("^renv/", r_files)]   # ignore renv cache if present

message("Parsing ", length(r_files), " R files...")
for (f in r_files) {
  ok <- tryCatch({
    parse(f)
    TRUE
  }, error = function(e) {
    failures <<- c(failures, sprintf("PARSE FAIL: %s - %s", f, conditionMessage(e)))
    FALSE
  })
  if (ok) message("  ok: ", f)
}

# ---- 2. Module template compliance --------------------------

module_dirs <- list.dirs("modules", recursive = FALSE)
message("Checking template compliance for ", length(module_dirs), " modules...")

for (d in module_dirs) {
  readme <- file.path(d, "README.md")
  if (!file.exists(readme)) {
    failures <- c(failures, sprintf("TEMPLATE: %s missing README.md", d))
    next
  }
  lesson <- paste(readLines(readme, warn = FALSE), collapse = "\n")

  if (!grepl("Learning Objectives", lesson, ignore.case = TRUE)) {
    failures <- c(failures, sprintf("TEMPLATE: %s README lacks a Learning Objectives block", d))
  }
  if (!grepl("Estimated time", lesson, ignore.case = TRUE)) {
    failures <- c(failures, sprintf("TEMPLATE: %s README lacks an Estimated time line", d))
  }
  if (!grepl("Prerequisites", lesson, ignore.case = TRUE)) {
    failures <- c(failures, sprintf("TEMPLATE: %s README lacks a Prerequisites line", d))
  }

  # Exercises and solutions are expected in every module from 01 onward.
  if (basename(d) != "00_getting_started") {
    if (!file.exists(file.path(d, "exercises", "README.md"))) {
      failures <- c(failures, sprintf("TEMPLATE: %s missing exercises/README.md", d))
    }
    if (!file.exists(file.path(d, "solutions", "README.md"))) {
      failures <- c(failures, sprintf("TEMPLATE: %s missing solutions/README.md", d))
    }
  }
}

# ---- 3. Root documentation presence -------------------------

for (doc in c("SYLLABUS.md", "LEARNING_OBJECTIVES.md", "README.md", "PROGRESS.md",
              "CONTRIBUTING.md", "CHANGELOG.md",
              file.path("assessments", "ASSESSMENT_FRAMEWORK.md"),
              file.path("data", "DATASETS.md"))) {
  if (!file.exists(doc)) {
    failures <- c(failures, sprintf("DOCS: missing %s", doc))
  }
}

# ---- 4. Result ----------------------------------------------

if (length(failures) > 0) {
  message("\n=== FAILURES ===")
  for (x in failures) message("  ", x)
  message(sprintf("\nFAILED: %d problem(s).", length(failures)))
  quit(status = 1)
} else {
  message("\nAll checks passed: ", length(r_files),
          " R files parse; module structure and root docs complete.")
  quit(status = 0)
}
