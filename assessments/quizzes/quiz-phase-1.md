# Phase 1 Quiz - Foundations (Modules 00-11)

This quiz checks the foundations built in Modules 00 through 11: core R objects, vector behavior, missing values, and the working habits that keep scripts trustworthy. Answer every question before consulting the key in `assessments/answers/quiz-phase-1-key.md`.

Time: about 20 minutes. Each question has exactly one best answer.

### Module 00

**Q1.** Which assignment operator does the course style guide use when storing a computed value under a name?

- A. `=`
- B. `<-`
- C. `->`
- D. `:=`

### Module 01

**Q2.** After coercion, what does the vector `c(1, "two", TRUE)` contain?

- A. A numeric vector: `1 1 1`
- B. A logical vector: `TRUE TRUE TRUE`
- C. A character vector: `"1" "two" "TRUE"`
- D. An error, because a vector cannot mix types

### Module 02

**Q3.** What does `mean(c(2, 4, NA))` return by default?

- A. `3`
- B. `3`, with a warning about the missing value
- C. `0`
- D. `NA`

### Module 03

**Q4.** With `x <- c(10, 20, 30, 40, 50)`, which expression selects the second and fourth elements?

- A. `x[c(2, 4)]`
- B. `x(2, 4)`
- C. `x[[2, 4]]`
- D. `x[2:4]`

### Module 04

**Q5.** You are screening submission IDs such as `BR-0100` and want strings that begin with `BR-`. Which regular expression does that?

- A. `"BR-$"`
- B. `"BR-."`
- C. `".BR-"`
- D. `"^BR-"`

### Module 05

**Q6.** After running `f <- factor(c("low", "high", "medium"))`, what are the levels of `f`?

- A. `low`, `high`, `medium`, in the order the values first appear
- B. `low`, `medium`, `high`, because R knows the natural order
- C. `high`, `low`, `medium`, because default levels are sorted alphabetically
- D. No levels, because the input is character

### Module 06

**Q7.** What does `lubridate::ymd("2026-03-14")` return?

- A. A character string
- B. A `Date` object
- C. A `POSIXct` datetime with a time zone
- D. The number `20260314`

### Module 07

**Q8.** Which statement describes a real advantage of `dplyr::if_else()` over base R's `ifelse()`?

- A. It checks that the `true` and `false` alternatives have compatible types, so mismatches fail loudly instead of coercing silently
- B. It accepts factors in the condition
- C. It never returns `NA` when the condition is `NA`
- D. It works directly on data frames

### Module 08

**Q9.** Why does the course reach for vectorized code rather than a `for` loop when the same operation must be applied to every element of a column?

- A. Loops are not allowed in R
- B. Vectorized code states the intent once, is usually shorter and clearer, and lets optimized internal code do the heavy lifting
- C. Vectorized code always uses less memory in every situation
- D. Loops cannot call other functions

### Module 09

**Q10.** In a function that validates its inputs with `stopifnot()`, where should the validation happen?

- A. At the very top of the body, so bad inputs fail fast before any work is done
- B. At the end, just before the value is returned
- C. In a comment block, so the rules are documented without running
- D. Inside the function's name

### Module 10

**Q11.** What belongs in the personal error catalog you maintain during Phase 1?

- A. Your quiz scores and assignment grades
- B. An alphabetical list of every base R function
- C. Copies of `sessionInfo()` from every session
- D. Errors you actually hit: the message text, the cause you traced, and the fix, so similar errors are faster to diagnose next time

### Module 11

**Q12.** Why does the course use `here::here("data", "survey.csv")` instead of the plain relative path `"data/survey.csv"`?

- A. `here::here()` reads files faster
- B. `here::here()` anchors the path to the project root, so the script works no matter which working directory or subfolder it is run from
- C. `here::here()` creates missing folders automatically
- D. Plain relative paths do not work on Windows
