# Phase 2 Quiz - Answer Key

Answers for `assessments/quizzes/quiz-phase-2.md`. Attempt all twelve questions before checking your work.

| Question | Module | Answer | Explanation |
|---|---|---|---|
| Q1 | 12 | A | `col_types` accepts a `cols()` specification that pins each column's type instead of relying on readr's guessing. |
| Q2 | 13 | B | `pivot_longer()` collapses multiple value columns into paired name/value columns such as `year` and `value`. |
| Q3 | 14 | B | `left_join()` keeps every row of the first table and adds matches from the second, filling unmatched cells with `NA`. |
| Q4 | 15 | C | Duplicates deserve inspection before deletion; the safe habit is to verify true repeats, keep one row per ID, and record the decision. |
| Q5 | 15 | D | Missing values stay `NA`, impossible-looking entries are resolved deliberately, and both choices are written into the cleaning log. |
| Q6 | 16 | B | Blank lead times are missing by skip logic, not zero, so lead-time summaries must be restricted to households that actually received a warning. |
| Q7 | 17 | A | Side-by-side boxplots (or density plots) compare a numeric variable's distribution across the categories of a second variable. |
| Q8 | 18 | B | Inside `aes()`, an aesthetic is mapped to a variable and ggplot2 builds a legend; a bare constant sets one value for the entire layer. |
| Q9 | 19 | A | `scales::label_comma()` adds thousands separators to continuous axis labels. |
| Q10 | 20 | C | A correlation shows association only; causation requires a design that rules out confounding and alternative explanations. |
| Q11 | 21 | D | A regression slope gives the average change in the predicted outcome per one-unit change in the predictor, within the fitted model. |
| Q12 | 22 | D | `echo = FALSE` hides the code while the chunk still runs, so the output, such as a figure, remains visible. |
