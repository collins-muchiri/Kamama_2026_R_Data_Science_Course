# Mini-Project 1 - A Well-Organized Analysis Script (Phase 1)

## Task

Write one well-organized R script, `mini_project_phase_1.R`, that takes a small text or data file from raw to a tidy, checked output using multiple single-purpose functions. This is the project companion to the Phase 1 modules: it is where functions, validation, and project organization stop being exercises and become habits.

Choose your input:

- A small CSV or TSV you author yourself (roughly 20-50 rows), stored under `data/self-authored/` and clearly labeled as your own data; or
- The course gapminder data, loaded with `source(file.path("data", "gapminder", "load_data.R"))`.

The script should read the file, validate it, transform it, summarize it, and write one tidy output to `outputs/`.

## Requirements checklist

- [ ] Between three and five functions, each doing exactly one job.
- [ ] Roxygen-style documentation (`#' @param`, `#' @return`) on every function.
- [ ] `stopifnot()` validation at the start of every data-handling function.
- [ ] No absolute paths; `here::here()` or `file.path()` only.
- [ ] Functions are defined above, and the main analysis flow reads top to bottom below them.
- [ ] One tidy output written to `outputs/`.
- [ ] Runs top to bottom in a fresh session without errors or warnings you cannot explain.
- [ ] R 4.3 or newer, native pipe `|>`, snake_case names, no `sapply()`.

## Expected deliverables

1. `mini_project_phase_1.R`
2. The input file, if self-authored.
3. The output file under `outputs/`.
4. A two- or three-sentence note in the script header describing what the script does.

## Self-check

- Can a classmate run your script without asking you a single question?
- If the input file were moved or renamed, would the script fail loudly with a helpful message rather than silently?
- Does every function have one job that fits in one sentence?
- If you delete one function, does the resulting error make the missing piece obvious?
- Does the output file contain what the header note promises?
