# Phase 3 Quiz - Answer Key

Answers for `assessments/quizzes/quiz-phase-3.md`. Attempt all twelve questions before checking your work.

| Question | Module | Answer | Explanation |
|---|---|---|---|
| Q1 | 23 | B | Stratifying on the outcome keeps its distribution balanced across the training and test sets, which matters for skewed outcomes. |
| Q2 | 24 | C | Recipes inside workflows are prepped per resample on the analysis set only, so statistics from held-out rows never reach the fitting data. |
| Q3 | 25 | A | `linear_reg()` declares the model, `set_engine("lm")` picks the fitter, and `set_mode("regression")` states the task. |
| Q4 | 26 | D | A false positive is a predicted positive that turns out negative in reality. |
| Q5 | 27 | B | An AUC of 0.50 means the model ranks a random positive and a random negative wrongly as often as correctly. |
| Q6 | 28 | C | k-means minimizes distances, so an unscaled wide-range variable would dominate the objective and the clusters. |
| Q7 | 29 | A | Forecasting evaluation must respect time order: train on the earlier portion and test on the later portion. |
| Q8 | 30 | B | Five folds create five analysis/validation pairs; each fold serves as the validation set exactly once. |
| Q9 | 31 | D | Permutation importance shuffles one predictor at a time and reads the resulting performance drop as that predictor's contribution. |
| Q10 | 32 | B | `walk2()` iterates over two parallel vectors for side effects such as saving files, and returns nothing. |
| Q11 | 33 | C | Parameters declared in the YAML header receive values through the `params` argument of `rmarkdown::render()`. |
| Q12 | 34 | B | Parameterized queries separate code from data, blocking SQL injection and quoting mistakes. |
