# Module 35 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
# install.packages("dplyr")  # run once, first time only
# install.packages("readr")  # run once, first time only
library(dplyr)
library(readr)

source(file.path("data", "gapminder", "load_data.R"))

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

audit_dataset <- function(df, name) {
  tibble::tibble(
    dataset         = name,
    n_rows          = nrow(df),
    n_cols          = ncol(df),
    n_complete_cols = sum(colSums(is.na(df)) == 0),
    total_missing   = sum(is.na(df)),
    duplicate_rows  = sum(duplicated(df)),
    column_classes  = paste(
      unique(vapply(df, function(x) class(x)[1], character(1))),
      collapse = ", "
    )
  )
}
```

## Exercise 1 - Audit a new dataset (Easy)

1. Run `audit_dataset(mtcars, "mtcars")` and print the result.
2. In a comment, write down `n_rows`, `n_cols`, and `n_complete_cols` from your run.
3. In a comment, name the audit column you would check FIRST before committing to a dataset, and say why it outranks the row count.

## Exercise 2 - SMART surgery (Easy)

1. Rewrite each of these vague topics as one SMART data question: (a) "Education in Kenya"; (b) "Which countries are wealthy?"; (c) "Does cash assistance help households?".
2. For each rewrite, add a comment naming the one SMART letter the rewrite improved most.
3. For rewrite (a) only, comment the response variable and two features your question implies, using gapminder columns where possible.

## Exercise 3 - Duplicate forensics (Medium)

1. Run `audit_dataset(binti, "binti_rising")` and print the number of full-row duplicates it reports.
2. Produce the id-level view: `binti |> count(submission_id) |> filter(n > 1)`, and confirm it surfaces exactly three ids.
3. For each duplicated id, extract its rows with `filter(submission_id %in% ...)` and compare them - in a comment, state whether the repeated ids are full-row duplicates or rows that differ in other columns.
4. In a comment, say which cleaning call matches the problem you found (`distinct()` or `distinct(submission_id, .keep_all = TRUE)`) and what Module 36's clean stage should do.

## Exercise 4 - Policy check on your chosen dataset (Medium)

1. Name your capstone candidate dataset in a comment, and record for it: source URL, license name, and download date - the three lines your own `data/README.md` will carry.
2. Check the size rule: compute the file's size in MB with `file.size()` divided by 1024^2 (or the total of its files), and comment whether it passes the about-25-MB rule.
3. Check the personal-data rule: in comments, list the identifying columns your file does or does not contain, and state why it passes or fails.
4. Write the three `data/README.md` lines for your dataset as comments, in the format `source: ...`, `license: ...`, `downloaded: ...`.

## Exercise 5 - The one-page proposal (Hard)

Draft your full one-page proposal. For each field below, keep the field name as a comment and write your answer on the `Answer here:` line that follows it. Every field must be answered; "see above" is not an answer.

```r
# Working title
# Answer here:

# The question (one SMART sentence)
# Answer here:

# The data (file, source, license, size, and why it can answer the question)
# Answer here:

# The method (import, clean, and EDA steps, in order)
# Answer here:

# The model (response variable, features, model family and engine)
# Answer here:

# Honest evaluation (split proportion, seed value, lazy baseline to beat)
# Answer here:

# Week 14-16 milestones (one concrete artifact per week)
# Answer here:

# Risks and fallback (what could stall this, and the smaller scope you would retreat to)
# Answer here:
```
