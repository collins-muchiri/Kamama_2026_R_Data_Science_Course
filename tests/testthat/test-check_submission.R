# Tests for the interactive grading harness (check_submission.R).
#
# These exercise the documented semantics of the harness:
#   COMPLETE scoring, PARTIAL RESULT on missing blocks, syntax-error
#   notification, empty blocks, duplicate-header handling, runtime
#   errors, and unrecognized-block notices.
#
# All tests use temp directories; no repo data files are required.

test_that("a fully correct submission scores all points and labels COMPLETE", {
  tmp <- fresh_tmp()
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  spec <- simple_spec(c("t1", "t2"))
  sub <- write_submission(
    c("## exercise: t1", "t1 <- 42", "", "## exercise: t2", "t2 <- 42"),
    tmp
  )
  out <- capture.output(
    res <- check_submission(sub, spec = spec, results_dir = file.path(tmp, "res"))
  )
  expect_s3_class(res, "data.frame")
  expect_true(all(res$status == "checked"))
  expect_true(all(res$earned == res$points))
  expect_true(any(grepl("COMPLETE", out)))
  expect_true(file.exists(file.path(tmp, "res", "submission-report.csv")))
})

test_that("a missing block is recorded and the run is a PARTIAL RESULT", {
  tmp <- fresh_tmp()
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  spec <- simple_spec(c("t1", "t2"))
  sub <- write_submission(c("## exercise: t1", "t1 <- 42"), tmp)
  out <- capture.output(
    res <- check_submission(sub, spec = spec, results_dir = file.path(tmp, "res"))
  )
  expect_true("missing" %in% res$status)
  expect_equal(res$checks_passed[res$status == "missing"], 0L)
  expect_true(any(grepl("PARTIAL RESULT", out)))
})

test_that("a syntax error is notified and scores zero for that block", {
  tmp <- fresh_tmp()
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  spec <- simple_spec("t1")
  sub <- write_submission(c("## exercise: t1", "t1 <- ("), tmp)
  expect_message(
    res <- check_submission(sub, spec = spec, results_dir = file.path(tmp, "res")),
    regexp = "NOTIFY"
  )
  expect_equal(res$status, "syntax_error")
  expect_equal(res$earned, 0)
})

test_that("an empty block is recorded as empty", {
  tmp <- fresh_tmp()
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  spec <- simple_spec("t1")
  sub <- write_submission(c("## exercise: t1", "# only a comment, no code"), tmp)
  res <- check_submission(sub, spec = spec, results_dir = file.path(tmp, "res"))
  expect_equal(res$status, "empty")
  expect_equal(res$earned, 0)
})

test_that("a duplicate header keeps the first block and notifies", {
  tmp <- fresh_tmp()
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  spec <- simple_spec("t1")
  sub <- write_submission(
    c("## exercise: t1", "t1 <- 42", "## exercise: t1", "t1 <- 999"),
    tmp
  )
  expect_message(
    res <- check_submission(sub, spec = spec, results_dir = file.path(tmp, "res")),
    regexp = "NOTICE"
  )
  expect_equal(res$status, "checked")
  expect_equal(res$earned, res$points)   # the correct first block was graded
})

test_that("a runtime error is recorded as runtime_error", {
  tmp <- fresh_tmp()
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  spec <- simple_spec("t1")
  sub <- write_submission(c("## exercise: t1", "stop('boom')"), tmp)
  expect_message(
    res <- check_submission(sub, spec = spec, results_dir = file.path(tmp, "res")),
    regexp = "NOTIFY"
  )
  expect_equal(res$status, "runtime_error")
  expect_equal(res$earned, 0)
})

test_that("unrecognized blocks are noticed, not silently dropped", {
  tmp <- fresh_tmp()
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  spec <- simple_spec("t1")
  sub <- write_submission(
    c("## exercise: t1", "t1 <- 42", "## exercise: bonus", "bonus <- 1"),
    tmp
  )
  expect_message(
    res <- check_submission(sub, spec = spec, results_dir = file.path(tmp, "res")),
    regexp = "unrecognized"
  )
  expect_equal(nrow(res), 1L)
  expect_equal(res$status, "checked")
})
