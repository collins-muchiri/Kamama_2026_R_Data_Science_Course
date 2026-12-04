# Assignment - Stage 1: R Programming Foundations (Weeks 3-8)

## Purpose

Phase 1 built your foundations: objects and types, vectors, missing values, functions, validation, and project organization. This assignment turns those pieces into one working script that moves a small data file from raw input to a trustworthy output, with every step guarded by checks you wrote yourself.

## The task

Write a script named `assignment_phase_1.R` that processes a small text or data file end to end and produces a summary output. Choose one of these inputs:

- A small CSV or TSV you author yourself (roughly 20-50 rows) on a topic you care about, stored inside the project (for example under `data/self-authored/`) and clearly labeled as data you created; or
- The course gapminder data, loaded with `source(file.path("data", "gapminder", "load_data.R"))`.

The script must:

1. Read the input through a dedicated function.
2. Validate the input through a dedicated function.
3. Transform or summarize the data through at least one more dedicated function.
4. Write a tidy result to `outputs/` (CSV recommended).

That is a minimum of three functions. Give each a roxygen-style comment block (`#' @param`, `#' @return`) and keep each function to one clear job.

## Requirements

- [ ] At least three functions, each documented with roxygen-style comments.
- [ ] Input validation with `stopifnot()` at the top of every function that receives data.
- [ ] No absolute paths; use `here::here()` or `file.path()` only.
- [ ] The script runs top to bottom in a fresh session (`source("assignment_phase_1.R")` or `Rscript assignment_phase_1.R`) without errors.
- [ ] Code style: R 4.3 or newer, native pipe `|>`, snake_case names, no `sapply()`.
- [ ] A short header comment states what the script does, its input, and its output.
- [ ] Any decisions about missing values or odd values are documented in comments where they are made.

## Deliverables

1. `assignment_phase_1.R`
2. The input data file, if you authored it.
3. The output file(s) under `outputs/`.
4. A short `README.md` (or the script header comment) explaining how to run the script and what it produces.

## How this assignment is graded

The course rubric applies with these weights: Correctness 40%, Code quality 25%, Reproducibility 20%, Interpretation 15%. For this assignment, interpretation is carried by your comments: in one or two plain sentences, say what the summary shows and who would care.

## Self-grading

Score yourself honestly against each dimension before submitting, and record your reasoning in a short note at the bottom of the script or in the README.

| Dimension | Weight | Ask yourself |
|---|---|---|
| Correctness | 40% | Does the script run clean from a fresh session? Do the checks actually reject bad input? Are the numbers in the output right? |
| Code quality | 25% | Does every function do one clear job, documented and named in snake_case? Would a classmate understand it in one read? |
| Reproducibility | 20% | Can someone else run it with no edits? Are all paths relative and all decisions recorded? |
| Interpretation | 15% | Do the comments explain what the output means, not just what the code does? |
