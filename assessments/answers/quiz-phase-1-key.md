# Phase 1 Quiz - Answer Key

Answers for `assessments/quizzes/quiz-phase-1.md`. Attempt all twelve questions before checking your work.

| Question | Module | Answer | Explanation |
|---|---|---|---|
| Q1 | 00 | B | The course follows the tidyverse style guide, which assigns with the `<-` operator and reserves `=` for function arguments. |
| Q2 | 01 | C | When any element is character, R coerces every element to character, so the number and the logical become their text forms. |
| Q3 | 02 | D | A single `NA` in the input makes `mean()` return `NA` unless you pass `na.rm = TRUE`. |
| Q4 | 03 | A | Multi-position selection needs a vector of positions inside square brackets; `x(2, 4)` is a function call, and `x[2:4]` grabs positions 2 through 4. |
| Q5 | 04 | D | The caret `^` anchors the pattern to the start of the string, so only strings beginning with `BR-` match. |
| Q6 | 05 | C | `factor()` builds default levels by sorting the character input alphabetically unless you supply `levels` explicitly. |
| Q7 | 06 | B | `ymd()` parses an ordered year-month-day string into a `Date` object, which carries no time-of-day or time zone. |
| Q8 | 07 | A | `if_else()` performs strict type checks on its two alternatives, turning the silent coercions of `ifelse()` into explicit errors. |
| Q9 | 08 | B | Vectorized operations express the intent once and run in optimized internal code, which is why the course prefers them for elementwise work. |
| Q10 | 09 | A | Validating at the top of the body fails fast on bad inputs, before the function wastes effort or produces confusing errors downstream. |
| Q11 | 10 | D | The error catalog is a personal log of real errors, their causes, and their fixes, built so future debugging is faster. |
| Q12 | 11 | B | `here::here()` resolves paths from the project root, so scripts behave identically no matter where they are executed from. |
