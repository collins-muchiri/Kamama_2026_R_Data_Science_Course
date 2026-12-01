# Module 37 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
# install.packages("dplyr")  # run once, first time only
library(dplyr)

dir.create("outputs", showWarnings = FALSE)

# The functions below are defined in the lesson and in the module
# script 37_capstone_publishing.R; paste them into exercises.R:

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
```

## Exercise 1 - Audit a module folder (Easy)

1. Run `audit_project(file.path("modules", "36_capstone_analysis"))` and print the result.
2. In a comment, state which checks the Module 36 script passes and why the seed check passes.
3. Run the same audit on `file.path("modules", "37_capstone_portfolio")` with `exclude = "37_capstone_publishing.R"` and comment on what the exclusion prevented.

## Exercise 2 - Seed discipline drill (Easy)

1. Write a two-line script to `outputs/seed_check_demo.R` with `writeLines(c("x <- sample(1:6, 1)", "x"))`, then run `audit_one_file()` on it and print the result.
2. Overwrite the same file with a seeded version: `writeLines(c("set.seed(2026)", "x <- sample(1:6, 1)", "x"))`, and audit it again.
3. In a comment, state the two `seed_ok` values you observed and what the difference proves about the check.

## Exercise 3 - Findings paragraph (Medium)

1. Open the metrics and coefficient tables printed by the Module 36 script (`metrics()` and `tidy(extract_fit_parsnip(gap_fit))`) and re-run them so the numbers are in front of you.
2. Write the three-sentence findings paragraph for the Module 36 model in comments: answer first, evidence with one number and its units, caveat last.
3. In a comment, name the sentence a non-technical reader will remember, and say what you cut to make it stand out.

## Exercise 4 - Fill the README template (Medium)

1. Copy `outputs/capstone_README_template.md` into your capstone project folder (or into `outputs/` if your dataset is not ready yet) and fill every `Answer here:` line for the Module 36 gapminder pipeline.
2. For the Findings section, reuse your Exercise 3 paragraph.
3. For Reproducibility, write the exact command a stranger would run, the seed value, and the `sessionInfo()` record location.
4. Run `audit_project()` on your capstone folder and drive every flagged row to PASS by editing the flagged lines.

## Exercise 5 - Publishing run-through (Hard)

In your own capstone repository (not the course repository), perform and document the full publishing sequence. Each step gets its own comment stating what you did and the evidence that it worked.

1. Create the repository (`github.com/new` or `usethis::use_github()`) and record the repository URL in a comment.
2. Push the project (commit scripts, README, LICENSE, data documentation, outputs) and record the commit message you used.
3. Add the repo description and at least three topics via the About gear icon, and record them in a comment.
4. Add the MIT license with `usethis::use_mit_license("Your Name")` and confirm the LICENSE file is in the pushed tree.
5. Optional but recommended: render the report viewable online (GitHub Pages or `quarto publish gh-pages`), and comment which route you chose and why.
6. Pin the repository on your GitHub profile, then re-run `audit_project()` on the capstone folder and confirm the checklist is all PASS.
