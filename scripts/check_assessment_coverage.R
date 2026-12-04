# Verify all 41 module knowledge checks and answer-guide headings are present.
root <- normalizePath(".", winslash = "/", mustWork = TRUE)
question_file <- file.path(root, "assessments", "quizzes", "module-checks-00-40.md")
answer_file <- file.path(root, "assessments", "answers", "module-checks-00-40-key.md")

for (path in c(question_file, answer_file)) {
  if (!file.exists(path)) stop(sprintf("Missing assessment file: %s", path), call. = FALSE)
}

questions <- paste(readLines(question_file, warn = FALSE), collapse = "\n")
answers <- paste(readLines(answer_file, warn = FALSE), collapse = "\n")
missing <- character()

for (i in 0:40) {
  id <- sprintf("%02d", i)
  heading <- paste0("## Module ", id, " -")
  answer_heading <- paste0("## Module ", id)
  if (!grepl(heading, questions, fixed = TRUE)) {
    missing <- c(missing, paste("question check", id))
  }
  if (!grepl(answer_heading, answers, fixed = TRUE)) {
    missing <- c(missing, paste("answer guide", id))
  }
}

if (length(missing)) {
  stop(paste("Missing module assessment sections:", paste(missing, collapse = ", ")), call. = FALSE)
}
cat("Assessment coverage passed: checks and answer guidance exist for Modules 00-40.\n")
