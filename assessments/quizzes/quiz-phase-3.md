# Phase 3 Quiz - Machine Learning, Automation and Production (Modules 23-34)

This quiz checks the Phase 3 material: tidymodels workflows, resampling and honest evaluation, unsupervised learning and time series, and the automation habits that turn scripts into pipelines. Answer every question before consulting the key in `assessments/answers/quiz-phase-3-key.md`.

Time: about 20 minutes. Each question has exactly one best answer.

### Module 23

**Q1.** Why write `initial_split(gap_2007, strata = lifeExp)` instead of `initial_split(gap_2007)`?

- A. Stratification makes the split run faster
- B. Stratification keeps the distribution of `lifeExp` similar in the training and test sets, which matters when the outcome is skewed
- C. Stratification removes missing values
- D. Stratification balances the number of rows exactly

### Module 24

**Q2.** Which practice prevents information leakage when preprocessing with recipes?

- A. Prepping the recipe on the full dataset before splitting
- B. Computing means and standard deviations on the test set and applying them to training
- C. Building the recipe from training data only and placing it in a workflow, so each resample is prepped on its own analysis set
- D. Skipping preprocessing entirely

### Module 25

**Q3.** Which parsnip specification declares a linear regression fitted with the `lm` engine?

- A. `linear_reg() |> set_engine("lm") |> set_mode("regression")`
- B. `reg_linear() |> set_engine("glm")`
- C. `set_engine("lm") |> linear_reg()`
- D. `parsnip::lm()`

### Module 26

**Q4.** You classify whether a household received an early warning. In the confusion matrix, a false positive means the model:

- A. Predicted "did not receive" for a household that did
- B. Has row totals that do not sum to the number of households
- C. Scored perfectly on that class
- D. Predicted "received" for a household that did not receive one

### Module 27

**Q5.** A classifier reports `roc_auc = 0.50` on held-out folds. What does this indicate?

- A. Perfect separation of the classes
- B. Performance no better than random ordering of the observations
- C. The model predicts the positive class for exactly half of the observations
- D. The metric could not be computed

### Module 28

**Q6.** Why must predictors be scaled (for example with `step_normalize()`) before k-means clustering?

- A. k-means refuses unscaled inputs
- B. Scaling guarantees the algorithm finds the optimal solution
- C. k-means works from distances, so variables with wide ranges would dominate the cluster assignment
- D. Scaling converts categorical predictors to numeric ones

### Module 29

**Q7.** `nottem` holds 240 monthly temperature readings covering 1920 through 1939. When you evaluate a forecasting method on it, what must the evaluation respect?

- A. Time order: fit on earlier months and evaluate on later months
- B. Random shuffling of observations, so the test is fair
- C. A split made on temperature values rather than time
- D. Nothing special; time series behave like any other data

### Module 30

**Q8.** With `vfold_cv(training_data, v = 5)`, how many analysis/validation pairs does the resample produce?

- A. 1
- B. 5
- C. 10
- D. 25

### Module 31

**Q9.** How does permutation importance decide which predictors matter?

- A. It permutes the outcome variable and refits the model
- B. It deletes predictors with missing values
- C. It ranks predictors alphabetically
- D. It shuffles one predictor at a time on held-out data and measures the drop in performance; a larger drop marks a more useful predictor

### Module 32

**Q10.** Your script must save one PNG per county, iterating over county names and a list of plots in parallel. Which purrr function is designed for this side effect?

- A. `map_dbl()`
- B. `walk2()`
- C. `reduce()`
- D. `flatten()`

### Module 33

**Q11.** How does a pipeline pass a county name into a parameterized R Markdown report?

- A. The report must be edited by hand for each county
- B. A global option is set once per R session
- C. Parameters are declared in the YAML header and supplied at render time, for example `rmarkdown::render("report.Rmd", params = list(county = "Turkana"))`
- D. R Markdown does not support parameters

### Module 34

**Q12.** Why does the course require parameterized SQL queries with placeholders instead of pasting values into a query string?

- A. Parameterized queries always run faster
- B. Placeholders keep code and data separate, which prevents SQL injection and avoids quoting errors
- C. SQL cannot contain literal strings
- D. DBI forbids string concatenation
