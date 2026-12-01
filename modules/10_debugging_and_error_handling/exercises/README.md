# Module 10 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Two kinds of "object not found" (Easy)

1. Run the two snippets below and read each error carefully.
2. Fix the first with the correct object name and the second with matching case, so both print a result.
3. Add one comment naming the habit that prevents both errors.

```r
household_cash_kes <- c(45000, 62000, 38000)
total_cash <- sum(household_cash)
#> Error: object 'household_cash' not found

respondent_age_median <- median(c(19, 24, 31))
print(Respondent_Age_Median)
#> Error: object 'Respondent_Age_Median' not found
```

## Exercise 2 - "Could not find function" (Easy)

1. Run the snippet below and read the error.
2. Install and attach the package that provides `read_csv()`, then rerun.
3. Confirm the result is a tibble with `class()`.

```r
binti <- read_csv(file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
#> Error: could not find function "read_csv"
```

## Exercise 3 - Two syntax errors (Medium)

1. Run each snippet, read the error, and state in a comment which line the parser actually complains about.
2. Fix the first snippet (a missing separator) and the second (an `else` on its own line).
3. Verify both run and produce results.

```r
county_frame <- data.frame(
  county = c("Kisumu", "Mombasa") households = c(120, 84)
)
#> Error: unexpected symbol in "county_frame <- data.frame(county = c(\"Kisumu\", \"Mombasa\") households"

grade <- 84
if (grade >= 80) {
  band <- "distinction"
}
else {
  band <- "pass"
}
#> Error: unexpected 'else' in "else"
```

## Exercise 4 - Two call-shaped errors (Medium)

1. Run both snippets and read the errors.
2. Fix the first by removing the argument `mean()` does not have, and the second by converting the text to numbers exactly once.
3. Both should print a total without warnings.

```r
mean(c(45000, 62000, 38000), na.rm = TRUE, drop.na = TRUE)
#> Error: unused argument (drop.na = TRUE)

cash_text <- "62000"
cash_total <- cash_text + 38000
#> Error in cash_text + 38000: non-numeric argument to binary operator
```

## Exercise 5 - Two shape mismatches (Medium)

1. Run both snippets and read the errors.
2. Fix the replacement so all three counties get a value, and fix the column selection so it does not rely on position 4.
3. Print `county_frame` to confirm three rows and three columns.

```r
county_frame <- data.frame(
  county = c("Kisumu", "Mombasa", "Nakuru"),
  households = c(120, 84, 65),
  alerts_issued = c(3, 7, 2)
)

county_frame$alerts_issued <- c(10, 20)
#> Error in `$<-.data.frame`: replacement has 2 rows, data has 3

county_frame[, 4]
#> Error: subscript out of bounds
```

## Exercise 6 - A loader that cannot crash (Hard)

The loader below fails twice over: the path is relative to nothing in particular, and any failure crashes the caller.

```r
library(readr)

load_survey <- function(path) {
  read_csv(path)
}

binti <- load_survey("kobo-household-survey_synthetic_2026.csv")
#> Error in file(file, "r"): cannot open the connection
```

1. Explain in a comment why the path fails even though the file exists in the course data folder.
2. Fix the call so it uses `file.path()` and the correct course location.
3. Add a `stopifnot()` guard inside the function that refuses a path with no file behind it, with a clear message.
4. Wrap the whole body in `tryCatch(..., error = ...)` so that ANY failure returns `NULL` plus an informative `message()` instead of crashing.
5. Prove it: call the function once with the real path and once with `file.path("data", "binti-rising", "not-here.csv")`. Both calls must complete - one with a tibble, one with `NULL` and a message.
