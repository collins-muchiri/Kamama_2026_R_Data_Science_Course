# Module Knowledge Checks: Modules 00-40

These checks are short formative assessments, not substitutes for the exercises, labs or capstone. Attempt each module's prompts before consulting the separate [answer guide](../answers/module-checks-00-40-key.md). A learner should be able to explain the concept, apply it to a small example and identify a relevant failure mode.

## Module 00 - Course orientation and environment setup
1. Explain the roles of R, RStudio and Git.
2. Create and run a script that prints the R version and a short message.
3. Identify two signs that the working directory or project setup is incorrect.

## Module 01 - R and RStudio ecosystem
1. Distinguish the console, script editor, environment pane and working directory.
2. Use `help(mean)` or `?mean` to find one argument and explain it.
3. Explain why a script is a more reproducible record than a sequence of console-only commands.

## Module 02 - R syntax and data types
1. Compare an integer, double, character, logical and factor vector.
2. Predict the result of combining numeric and character values in one vector.
3. Show how silent coercion could corrupt a summary and how you would detect it.

## Module 03 - Vectors and vectorization
1. Create a named numeric vector and select values by name and position.
2. Replace a loop with a vectorized calculation.
3. Explain how recycling or missing values can produce an unexpected result.

## Module 04 - Strings and text basics
1. Extract, trim and normalize a text field containing inconsistent whitespace.
2. Use a regular expression to identify a simple pattern such as an ID prefix.
3. Explain why case normalization and Unicode/locale assumptions should be documented.

## Module 05 - Factors
1. Convert a character variable into a factor with an explicit level order.
2. Drop unused factor levels after filtering.
3. Explain how an unintended level order can change a chart or model result.

## Module 06 - Dates and times
1. Parse dates in two different input formats and standardize them.
2. Calculate elapsed days between two dates.
3. Explain why time zones and ambiguous day/month formats can change an analysis.

## Module 07 - Conditionals
1. Write an `if / else` rule that classifies a value into clear categories.
2. Use vectorized conditional logic on a data frame column.
3. Explain why `if` and `ifelse` are not interchangeable for all vector lengths and missing values.

## Module 08 - Loops and iteration
1. Use a loop to apply the same summary to several groups.
2. Reproduce the result with an apply-family or vectorized approach.
3. Explain when a loop is clearer or safer than a compact vectorized expression.

## Module 09 - Writing functions
1. Write a function with validated inputs, a default argument and a documented return value.
2. Add a test for a normal case and a boundary case.
3. Explain why hidden global state makes a function difficult to test.

## Module 10 - Debugging and error handling
1. Reproduce a simple error and interpret the key part of its message.
2. Use `stopifnot()` or an explicit condition to validate an input.
3. Distinguish a syntax error, runtime error and incorrect analytical result.

## Module 11 - Files and paths
1. Build a file path relative to the project root.
2. Read a local file without changing the working directory.
3. Explain why absolute paths and undocumented working-directory assumptions break portability.

## Module 12 - Importing data
1. Import a CSV while explicitly checking column types and missing-value codes.
2. Inspect row count, column types, duplicates and missingness after import.
3. Explain how type guessing can silently misinterpret identifiers or dates.

## Module 13 - Exporting data
1. Export a cleaned table to CSV and RDS.
2. Read each export back and compare dimensions and key values.
3. Explain which metadata may be lost when exporting to a plain CSV.

## Module 14 - Data cleaning
1. Identify duplicate records, invalid ranges and inconsistent categories.
2. Apply a documented cleaning rule and retain a before/after count.
3. Explain why a cleaning decision must not silently convert missing values to zero.

## Module 15 - Data reshaping and joins
1. Pivot a table between wide and long layouts.
2. Join two tables after checking key uniqueness and row counts.
3. Explain how a many-to-many join can multiply observations and bias a result.

## Module 16 - Exploratory data analysis
1. Produce summaries for distributions, missingness and key relationships.
2. Identify one outlier and investigate rather than automatically deleting it.
3. Write a finding that distinguishes observation from explanation.

## Module 17 - ggplot2 fundamentals
1. Choose a chart for a trend, distribution and relationship.
2. Build a labelled ggplot with appropriate axes and units.
3. Explain how a misleading axis or aggregation can distort interpretation.

## Module 18 - ggplot2 customization
1. Apply facets, scales, themes and annotations to improve a chart.
2. Use an accessible palette and ensure meaning is not encoded by colour alone.
3. Provide a text description of the chart's main message for a reader who cannot see it.

## Module 19 - Descriptive statistics
1. Calculate and compare mean, median, quantiles and spread.
2. Choose robust summaries for a skewed distribution.
3. Explain why a mean alone can hide inequality or outliers.

## Module 20 - Correlation analysis
1. Calculate Pearson and Spearman correlations for a suitable dataset.
2. Interpret direction, magnitude and uncertainty in plain language.
3. Explain why correlation does not establish causation and identify one confounder.

## Module 21 - Linear regression
1. Fit an OLS model and interpret a coefficient with its units.
2. Inspect residuals, multicollinearity and influential observations.
3. Explain one reason a statistically significant coefficient may still be misleading.

## Module 22 - Reproducible workflows
1. Set a seed, use relative paths and record required package versions.
2. Rebuild an output from a clean R session.
3. Explain the difference between a script that parses and a workflow that executes correctly.

## Module 23 - Tidymodels fundamentals
1. Define a recipe, model specification, workflow and resampling plan.
2. Create training/test partitions before preprocessing.
3. Explain why preprocessing must be estimated within resampling folds.

## Module 24 - Classification models
1. Build a classification workflow and report a confusion matrix.
2. Compare precision, recall, F1 and ROC-AUC for a stated decision context.
3. Explain how class imbalance and threshold choice affect false-positive and false-negative costs.

## Module 25 - Clustering
1. Scale appropriate variables and fit a clustering model.
2. Compare at least two cluster solutions and examine stability.
3. Explain why clusters are model-dependent groupings, not necessarily natural categories.

## Module 26 - Prediction and time series
1. Create a time-ordered training and test split.
2. Compare a forecast with a naive baseline using suitable error metrics.
3. Explain why random shuffling can leak future information into a time-series evaluation.

## Module 27 - Model evaluation and validation
1. Compare a baseline and a tuned model using resampling.
2. Report performance variability, not only the best score.
3. Explain leakage, overfitting and the purpose of an untouched final test set.

## Module 28 - Model interpretability
1. Explain a model prediction using coefficients or variable importance.
2. Compare global and local explanations.
3. Describe one way an explanation method can be unstable or misleading.

## Module 29 - Automation and purrr
1. Use a map function to apply the same analysis to multiple inputs.
2. Handle a failed item without losing all other results.
3. Explain when error-catching should surface a warning rather than silently return missing output.

## Module 30 - Automated reporting
1. Render a parameterized report for at least two groups.
2. Verify that figures and tables are regenerated from the source data.
3. Explain how stale cached output can misrepresent the current analysis.

## Module 31 - Accessing APIs
1. Retrieve a paginated public API response and inspect its structure.
2. Cache the response and document retrieval date and source.
3. Explain how rate limits, schema changes and secrets should be handled.

## Module 32 - Databases and SQL
1. Query a database using a join, filter and aggregation.
2. Validate key uniqueness and compare SQL output with an R summary.
3. Explain why credentials and database exports containing personal data must not be committed.

## Module 33 - Git and GitHub
1. Create a feature branch, make a commit and open a pull request.
2. Resolve a simple merge conflict and explain the final diff.
3. Explain why a successful commit does not prove that code or analysis is correct.

## Module 34 - Shiny and Quarto deployment
1. Render a Quarto report or run a minimal Shiny application.
2. State the deployment requirements and reproduce the output locally.
3. Explain what should happen when data are unavailable or a user submits invalid input.

## Module 35 - Capstone scoping
1. Write a SMART analytical question with a target population and unit of analysis.
2. Assess dataset provenance, access, licence and feasibility.
3. Identify one ethical risk and one limitation before analysis begins.

## Module 36 - Capstone analysis
1. Build the analysis pipeline appropriate to the selected capstone tier.
2. Compare results with a baseline and validate assumptions.
3. Explain how each major conclusion is supported by computed evidence.

## Module 37 - Capstone portfolio
1. Prepare a README with question, data, methods, results and limitations.
2. Re-run the project from a clean session and verify every reported figure.
3. Respond to a peer-review comment with evidence and a documented change.

## Module 38 - Inferential statistics
1. Demonstrate the Central Limit Theorem with a simulation and describe what changes as sample size changes.
2. Choose and run an appropriate test, confidence interval and effect-size calculation.
3. Explain the test assumptions and why a p-value is not the probability that the null hypothesis is true.

## Module 39 - Experimental design and causal reasoning
1. Define treatment, comparison, outcome and estimand for a simple experiment.
2. Draw a causal DAG and identify a plausible confounder.
3. Explain randomization, baseline balance and one limitation of a difference-in-differences design.

## Module 40 - Bayesian inference primer (optional)
1. Define prior, likelihood and posterior for a Beta-Binomial example.
2. Compare a credible interval with a frequentist confidence interval.
3. Explain how prior sensitivity and posterior predictive checks affect interpretation.
