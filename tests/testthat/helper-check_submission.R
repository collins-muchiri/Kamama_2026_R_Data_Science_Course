# Helper: load the interactive grading harness into an isolated
# environment, stripping the command-line guard so that sourcing
# inside a test run cannot trigger main().
#
# The harness (assessments/interactive/check_submission.R) is base-R
# only and self-contained; tests exercise its documented semantics:
#   - syntax errors are notified, block scores 0, later blocks graded
#   - missing/empty blocks recorded; run labelled PARTIAL RESULT
#   - duplicate headers keep the first block (NOTICE)
#   - runtime errors recorded as runtime_error
#   - unrecognized blocks noticed, never silently dropped

repo_root <- normalizePath(file.path("..", ".."), mustWork = TRUE)
harness_path <- file.path(repo_root, "assessments", "interactive", "check_submission.R")
stopifnot(file.exists(harness_path))

harness_lines <- readLines(harness_path, warn = FALSE)
# Remove the trailing CLI guard so the harness can be sourced in tests
harness_lines <- harness_lines[!grepl("^if\\s*\\(!interactive\\(\\)\\)\\s*main\\(\\)\\s*$",
                                      harness_lines)]

harness_env <- new.env(parent = globalenv())
eval(parse(text = paste(harness_lines, collapse = "\n")), envir = harness_env)

check_submission <- harness_env$check_submission
mk_check         <- harness_env$mk_check

# Minimal two-check spec used by the tests
simple_spec <- function(ids, points = 1) {
  lapply(ids, function(id) {
    list(
      id = id,
      title = paste("exercise", id),
      points = points,
      setup = "",
      checks = list(
        mk_check(paste0("exists('", id, "')"), paste(id, "exists")),
        mk_check(paste0(id, " == 42"), paste(id, "equals 42"))
      )
    )
  })
}

write_submission <- function(lines, dir, name = "sub.R") {
  path <- file.path(dir, name)
  writeLines(lines, path)
  path
}

fresh_tmp <- function(prefix = "harness-test-") {
  tmp <- file.path(tempdir(), paste0(prefix, as.integer(Sys.time()) * 1000,
                                     "-", sample.int(1e6, 1)))
  dir.create(tmp, recursive = TRUE, showWarnings = FALSE)
  tmp
}
