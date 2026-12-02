# ============================================================
# check_submission.R - audit harness for the interactive layer
#
# Grades a submission file against the shared exercise specs.
# Base R only: no packages required beyond a base R installation.
#
# Semantics:
#   * syntax error in a block  -> notified immediately, block scores 0,
#                                 later blocks still graded
#   * missing or empty block   -> recorded; run labelled PARTIAL RESULT
#   * required dataset absent  -> block skipped with a note (never a false
#                                 zero for a data problem)
#   * all blocks present       -> COMPLETE with a points total
#
# Usage (from the course project root):
#   Rscript assessments/interactive/check_submission.R submissions/my-submission.R
# ============================================================

mk_check <- function(expr, desc) {
  list(expr = expr, desc = desc)
}

interactive_spec <- function() {
  list(
    list(
      id = "f1-squares",
      title = "First five squares",
      points = 1,
      setup = "",
      checks = list(
        mk_check("exists('squares')", "object 'squares' exists"),
        mk_check("is.numeric(squares)", "squares is numeric"),
        mk_check("length(squares) == 5L", "squares has 5 elements"),
        mk_check("isTRUE(all.equal(as.numeric(squares), as.numeric((1:5)^2)))",
                 "squares equals (1, 4, 9, 16, 25)")
      )
    ),
    list(
      id = "f2-mean-positive",
      title = "Guarded mean of positive values",
      points = 2,
      setup = "",
      checks = list(
        mk_check("exists('mean_positive')", "function 'mean_positive' exists"),
        mk_check("is.function(mean_positive)", "mean_positive is a function"),
        mk_check("isTRUE(all.equal(mean_positive(c(-1, 2, 4)), 3))",
                 "mean_positive(c(-1, 2, 4)) == 3"),
        mk_check("is.na(mean_positive(c(-1, -2)))",
                 "mean_positive(c(-1, -2)) returns NA")
      )
    ),
    list(
      id = "w1-avg-age-clean",
      title = "Average age after de-duplication",
      points = 2,
      setup = paste(
        "csv <- file.path('data', 'binti-rising',",
        "                  'kobo-household-survey_synthetic_2026.csv')",
        "if (!file.exists(csv)) stop('DATA_MISSING')",
        "survey <- read.csv(csv, stringsAsFactors = FALSE)",
        "survey <- survey[!duplicated(survey$submission_id), ]",
        "expected_avg <- mean(survey$respondent_age, na.rm = TRUE)",
        sep = "\n"
      ),
      checks = list(
        mk_check("exists('avg_age_clean')", "object 'avg_age_clean' exists"),
        mk_check("is.numeric(avg_age_clean) && !is.na(avg_age_clean)",
                 "avg_age_clean is a non-missing number"),
        mk_check("isTRUE(all.equal(avg_age_clean, expected_avg, tolerance = 1e-8))",
                 "avg_age_clean matches the de-duplicated mean")
      )
    ),
    list(
      id = "w2-kenya-life-leap",
      title = "Kenya's life expectancy leap",
      points = 2,
      setup = paste(
        "p_csv <- file.path('data', 'gapminder', 'gapminder_gapminder-org_2007.csv')",
        "p_tsv <- sub('\\\\.csv$', '.tsv', p_csv)",
        "if (file.exists(p_csv)) {",
        "  g <- read.csv(p_csv, stringsAsFactors = FALSE)",
        "} else if (file.exists(p_tsv)) {",
        "  g <- read.delim(p_tsv, stringsAsFactors = FALSE)",
        "} else {",
        "  stop('DATA_MISSING')",
        "}",
        "ken <- g[g$country == 'Kenya', ]",
        "expected_leap <- ken$lifeExp[ken$year == 2007] - ken$lifeExp[ken$year == 1952]",
        sep = "\n"
      ),
      checks = list(
        mk_check("exists('leap_kenya')", "object 'leap_kenya' exists"),
        mk_check("is.numeric(leap_kenya)", "leap_kenya is numeric"),
        mk_check("isTRUE(all.equal(as.numeric(leap_kenya), as.numeric(expected_leap), tolerance = 1e-8))",
                 "leap_kenya matches lifeExp(2007) - lifeExp(1952) for Kenya")
      )
    )
  )
}

script_dir <- function() {
  fa <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", fa[grepl("^--file=", fa)])
  if (length(f) > 0) dirname(normalizePath(f[1], mustWork = FALSE)) else getwd()
}

check_submission <- function(path, spec = interactive_spec(), results_dir = file.path(script_dir(), "results")) {
  if (!file.exists(path)) {
    stop("Submission file not found: ", path)
  }
  lines <- readLines(path, warn = FALSE)

  header_rx <- "^##\\s*exercise:\\s*(\\S+)\\s*$"
  hdr <- grep(header_rx, lines)
  if (length(hdr) == 0) {
    stop(paste(
      "No '## exercise: <id>' headers found.",
      "Copy submissions/submission-template.R and keep its headers."
    ))
  }

  blocks <- list()
  for (i in seq_along(hdr)) {
    id <- sub(header_rx, "\\1", lines[hdr[i]])
    if (id %in% names(blocks)) {
      message(sprintf("NOTICE [duplicate] exercise '%s' appears more than once; keeping the first.", id))
      next
    }
    start <- hdr[i] + 1
    end   <- if (i < length(hdr)) hdr[i + 1] - 1 else length(lines)
    body  <- lines[start:end]
    body  <- body[!grepl("^##\\s*end\\s+exercise\\s*$", body, ignore.case = TRUE)]
    blocks[[id]] <- body
  }

  rows <- list()
  for (j in seq_along(spec)) {
    ex    <- spec[[j]]
    code  <- blocks[[ex$id]]
    notes <- character(0)

    if (is.null(code)) {
      rows[[j]] <- data.frame(
        exercise = ex$id, title = ex$title, status = "missing",
        checks_passed = 0L, checks_total = length(ex$checks),
        points = ex$points, earned = 0,
        note = "no '## exercise: <id>' block in the submission"
      )
      next
    }

    non_comment <- trimws(code[nzchar(trimws(code)) & !grepl("^#", trimws(code))])
    if (length(non_comment) == 0) {
      rows[[j]] <- data.frame(
        exercise = ex$id, title = ex$title, status = "empty",
        checks_passed = 0L, checks_total = length(ex$checks),
        points = ex$points, earned = 0,
        note = "block contains no code lines"
      )
      next
    }

    code_text <- paste(code, collapse = "\n")
    parsed <- tryCatch(
      parse(text = code_text),
      error = function(e) e
    )
    if (inherits(parsed, "error")) {
      message(sprintf("NOTIFY [syntax] exercise %s: %s", ex$id, conditionMessage(parsed)))
      rows[[j]] <- data.frame(
        exercise = ex$id, title = ex$title, status = "syntax_error",
        checks_passed = 0L, checks_total = length(ex$checks),
        points = ex$points, earned = 0,
        note = conditionMessage(parsed)
      )
      next
    }

    env <- new.env(parent = globalenv())
    if (nzchar(ex$setup)) {
      setup_ok <- tryCatch({
        eval(parse(text = ex$setup), envir = env)
        TRUE
      }, error = function(e) {
        msg <- conditionMessage(e)
        if (grepl("DATA_MISSING", msg)) {
          rows[[j]] <<- data.frame(
            exercise = ex$id, title = ex$title, status = "skipped_no_data",
            checks_passed = 0L, checks_total = length(ex$checks),
            points = ex$points, earned = 0,
            note = "required dataset not found - run from the course project root"
          )
        } else {
          rows[[j]] <<- data.frame(
            exercise = ex$id, title = ex$title, status = "setup_error",
            checks_passed = 0L, checks_total = length(ex$checks),
            points = ex$points, earned = 0,
            note = msg
          )
          message(sprintf("NOTIFY [setup] exercise %s: %s", ex$id, msg))
        }
        FALSE
      })
      if (!setup_ok) next
    }

    run_ok <- tryCatch({
      eval(parsed, envir = env)
      TRUE
    }, error = function(e) {
      message(sprintf("NOTIFY [runtime] exercise %s: %s", ex$id, conditionMessage(e)))
      rows[[j]] <<- data.frame(
        exercise = ex$id, title = ex$title, status = "runtime_error",
        checks_passed = 0L, checks_total = length(ex$checks),
        points = ex$points, earned = 0,
        note = conditionMessage(e)
      )
      FALSE
    })
    if (!run_ok) next

    passed <- 0L
    for (k in seq_along(ex$checks)) {
      ck <- ex$checks[[k]]
      ok <- tryCatch(
        isTRUE(eval(parse(text = ck$expr), envir = env)),
        error = function(e) {
          notes <<- c(notes, sprintf("%s: %s", ck$desc, conditionMessage(e)))
          FALSE
        }
      )
      if (isTRUE(ok)) passed <- passed + 1L
    }

    rows[[j]] <- data.frame(
      exercise = ex$id, title = ex$title, status = "checked",
      checks_passed = passed, checks_total = length(ex$checks),
      points = ex$points,
      earned = round(ex$points * passed / length(ex$checks), 2),
      note = if (length(notes)) paste(notes, collapse = " | ") else "all checks passed"
    )
  }

  report <- do.call(rbind, rows)

  extra <- setdiff(names(blocks), spec |> vapply(function(x) x$id, character(1)))
  if (length(extra) > 0) {
    message(sprintf(
      "NOTICE [unrecognized] block(s) not in the spec: %s",
      paste(extra, collapse = ", ")
    ))
  }

  dir.create(results_dir, showWarnings = FALSE, recursive = TRUE)
  write.csv(report, file.path(results_dir, "submission-report.csv"), row.names = FALSE)

  incomplete <- report$status %in% c("missing", "empty", "syntax_error")
  label <- if (any(incomplete)) "PARTIAL RESULT" else "COMPLETE"
  total_points <- sum(report$points)
  total_earned <- sum(report$earned)

  cat("\n=== Submission audit ===\n")
  print(report, row.names = FALSE)
  cat(sprintf("\nRESULT: %s - %.2f / %.0f points\n", label, total_earned, total_points))
  cat(sprintf("Report written to %s\n", file.path(results_dir, "submission-report.csv")))

  invisible(report)
}

main <- function(args = commandArgs(trailingOnly = TRUE)) {
  if (length(args) < 1) {
    stop("Usage: Rscript assessments/interactive/check_submission.R <submission.R>")
  }
  check_submission(args[1])
}

if (!interactive()) main()
