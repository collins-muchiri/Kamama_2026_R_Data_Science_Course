# Module 11 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Locate yourself (Easy)

1. Print the working directory with `getwd()`.
2. Build the path to the household survey with `file.path()` and check it with `file.exists()`.
3. In one comment, explain why `file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")` is safer than `paste0("data/", "binti-rising/", "kobo-household-survey_synthetic_2026.csv")`.

## Exercise 2 - Split paths apart (Easy)

1. Run the starter vector below.
2. Build a data frame with three columns: `path`, `folder` (from `dirname()`), and `name` (from `basename()`).
3. One of the paths gets `.` as its folder - explain in a comment what `.` means.

```r
paths <- c(
  "data/binti-rising/kobo-household-survey_synthetic_2026.csv",
  "outputs/reports/2026/summary.txt",
  "README.md"
)
```

## Exercise 3 - Build a reporting tree (Medium)

1. Create the folder `outputs/reports/2026/kisumu` in ONE call (with `recursive = TRUE`).
2. Use `writeLines()` to save three lines (no statistics needed - short neutral field notes) into `kisumu-note_binti-rising_2026.txt` inside that folder.
3. Read the note back with `readLines()` and confirm the file exists with `file.exists()`.

## Exercise 4 - Take inventory (Medium)

1. List every file under `data/` with `list.files(..., recursive = TRUE)`.
2. Run `file.info()` on the survey path and identify which fields hold the file size and the modification time.
3. Report how many files the recursive listing found, using `length()`.

## Exercise 5 - Copy, rename, clean up (Medium)

1. Write one line of text into `outputs/kisumu_note_draft.txt`.
2. Copy it to `outputs/kisumu_note_backup.txt` with `file.copy()` and check the return value.
3. Rename the draft to `outputs/kisumu_note_final.txt` with `file.rename()`.
4. Use `stopifnot()` with `file.exists()` to assert: the backup exists, the draft no longer does, and the final does.
5. Remove the backup with `unlink()` and assert it is gone.

## Exercise 6 - Anchor with here (Medium)

```r
# install.packages("here")  # run once, first time only
library(here)
```

1. Print `here()` and compare it with `getwd()`.
2. Build the paths to BOTH course datasets (the gapminder loader and the survey CSV) with `here()` and check both with `file.exists()`.
3. In one or two sentences: what does `here()` look for to find the project root, and why is that more robust than a plain relative path?

## Exercise 7 - A cleanup function with a guard (Hard)

Write a function `remove_output(path)` that:

1. Uses `stopifnot()` to refuse any path that does not start with `"outputs"`.
2. Returns early with an informative `message()` if the file does not exist.
3. Otherwise removes the file with `unlink()` and returns (invisibly) whether the file is now gone.
4. Test it on a scratch file you create under `outputs/`, then wrap a call on `data/gapminder/load_data.R` in `tryCatch(..., error = function(e) conditionMessage(e))` to show the guard firing.
5. In one sentence, connect this exercise to Module 10: which principle is `remove_output()` applying?
