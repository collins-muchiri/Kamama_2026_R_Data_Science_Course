# Free YouTube companion pathway: watch, code, build

This guide adds a free video companion to **every module (00-40)**. It is designed for practical study: watch a focused walkthrough, pause and reproduce the code, then complete the linked hands-on task using the course repository.

The videos are supplementary teaching resources, not replacements for the lesson, starter scripts, exercises, labs, quizzes, or solutions in this repository. The repository's code and learning objectives remain the source of truth.

## How to use the videos

1. Read the module lesson first so you know what to look for.
2. Watch the linked section. Keep RStudio open and pause often. Type the code yourself rather than copying a finished script.
3. Rebuild the technique using the specified course dataset or a small example you create.
4. Save the result under a clear project folder (for example, `outputs/` or your capstone repository). Include the script, output, and a short explanation of what you learned.
5. Run the script from a fresh R session. Record the module and exercise as complete in `PROGRESS.md`.

**Free access:** the linked videos are public YouTube resources or publicly shared workshop recordings. YouTube may show ads, and availability can change. No paid course or subscription is required for the linked teaching material. Some videos use older RStudio interfaces or package versions; follow the current repository lesson when details differ.

## Stage 0-1: setup and programming foundations

### Module 00 — Course orientation and environment setup

**Watch:** [R Programming for Data Science — full course](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=129s) (installation begins at 02:09; RStudio at 05:35).

**Build:** Install R, RStudio and Git. Create `first_script.R`, print your R version, print a message, and capture `sessionInfo()`. Save a screenshot or text log showing that the environment works.

### Module 01 — R/RStudio ecosystem

**Watch:** [RStudio for beginners — R Programming 101](https://www.youtube.com/watch?v=Kgwfuycn9_I) and [R Programming for Data Science — RStudio section](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=335s).

**Build:** Create an RStudio Project for this course. Locate the Console, Source, Environment, History, Files, Plots and Packages panes. Run a script from the Source pane and explain the difference between the Console and a saved script in your notes.

### Module 02 — R syntax and data types

**Watch:** [R Programming for Data Science — variables and data types](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=1495s) (24:55 variables; 33:03 data types; 46:44 relational operators).

**Build:** Create a script that defines character, numeric, integer, logical and factor objects. Demonstrate type coercion, comparisons, `NA` checks and safe conversion. Add comments showing the expected result of each expression.

### Module 03 — Vectors and vectorization

**Watch:** [R Programming for Data Science — vectors](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=7153s) (1:59:13 vectors; 2:14:08 indexing; 2:27:08 vector arithmetic).

**Build:** Create vectors for five Kenyan counties and a numeric indicator for each. Use names, indexing, logical filtering, vectorized arithmetic and `NA` handling to produce a small summary without writing a loop.

### Module 04 — Strings and text basics

**Watch:** [Manipulating text with stringr — R Programming 101](https://www.youtube.com/watch?v=nn_m3aBPDoI).

**Build:** Create a deliberately inconsistent vector of county, programme and category labels. Normalize whitespace and case, detect a keyword, extract a code with a regular expression, and document how many values changed.

### Module 05 — Factors

**Watch:** [R Programming for Data Science — factors](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=10135s) (2:48:55).

**Build:** Convert a categorical field in the Binti Rising synthetic survey into a factor. Set an explicit level order, drop unused levels after filtering, and compare a factor with its original character representation.

### Module 06 — Dates and times

**Watch:** [Tidy time series and forecasting in R — F4SG/Africast workshop](https://www.youtube.com/watch?v=4pYlobR-rbQ) for working with time-indexed data. For a focused date-time walkthrough, [search YouTube for R lubridate date/time tutorials](https://www.youtube.com/results?search_query=R+lubridate+date+time+tutorial).

**Build:** Create a small data frame containing dates in at least three formats. Parse them with `lubridate`, extract year/month, calculate a duration, and aggregate the records by month. Include one invalid date and show how you detect it.

### Module 07 — Conditionals

**Watch:** [R Programming for Data Science — if, if-else and control structures](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=4176s) (1:09:36).

**Build:** Write a function that assigns an operational risk category from a numeric score using `if`, `else if` and `else`. Test values below, at and above every threshold, including `NA`.

### Module 08 — Loops and iteration

**Watch:** [R Programming for Data Science — for, while and repeat loops](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=4800s) (1:20:00).

**Build:** Loop through a named list of county-level data frames and calculate row count, mean and missing-value count for each. Then compare your loop with a vectorized or `lapply()` solution.

### Module 09 — Writing functions

**Watch:** [R Programming for Data Science — user-defined functions](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=5907s) (1:38:27).

**Build:** Write a reusable function that accepts a data frame and a numeric column name, validates its input, and returns count, mean, median and standard deviation. Test it on two different data frames and an invalid input.

### Module 10 — Debugging and error handling

**Watch:** [RStudio for beginners — R Programming 101](https://www.youtube.com/watch?v=Kgwfuycn9_I) for the IDE workflow. For a focused walkthrough, [search YouTube for debugging R errors in RStudio](https://www.youtube.com/results?search_query=debugging+R+errors+RStudio+traceback+browser).

**Build:** Create a script with three intentional errors: an object-name typo, a type mismatch and a missing file. Resolve each using the error message, `traceback()`, `str()` or targeted print statements. Add a `tryCatch()` example that returns a useful message instead of silently failing.

### Module 11 — Files and paths

**Watch:** [The here package — file paths that just work](https://www.youtube.com/watch?v=ciDdNP0Xt5M).

**Build:** Read the Gapminder CSV and Binti Rising survey using project-relative paths. Remove any hard-coded machine-specific path, move the project folder, and verify that the script still runs.

## Stage 2: data acquisition and transformation

### Module 12 — Importing data

**Watch:** [Importing Excel data into RStudio — R Programming 101](https://www.youtube.com/watch?v=UYJysvFfG-I) and [Importing and exporting data in R: CSV, SQL, APIs](https://www.youtube.com/watch?v=c_NElzWY5-I).

**Build:** Import the committed Gapminder CSV, an Excel workbook you create, and a small JSON file. Inspect column types, missing-value conventions and row counts. Document one difference between the three formats.

### Module 13 — Exporting data

**Watch:** [Importing and exporting data in R: CSV, SQL, APIs](https://www.youtube.com/watch?v=c_NElzWY5-I) (exporting is covered near the beginning; database and JSON examples follow).

**Build:** Export a cleaned data frame as CSV and RDS. Re-import both files in a fresh R session, compare dimensions and types, and explain when you would use each format.

### Module 14 — Data cleaning

**Watch:** [How to clean and join data with dplyr — Riffomonas Code Club](https://www.youtube.com/watch?v=e3rKYipvdJo) and [Posit data-wrangling introduction](https://www.youtube.com/watch?v=jOd65mR1zfw).

**Build:** Use the Binti Rising synthetic survey to profile missingness, check duplicates, standardize labels, validate ranges and produce a cleaning log. Keep the raw file unchanged and write the cleaned result to a new output file. State clearly that the data are synthetic.

### Module 15 — Data reshaping

**Watch:** [Tidy data and tidyr — Posit](https://www.youtube.com/watch?v=1ELALQlO-yM) and [Joining two datasets with dplyr — Posit](https://www.youtube.com/watch?v=AuBgYDCg1Cg).

**Build:** Convert a wide table to long form with `pivot_longer()`, then back with `pivot_wider()`. Join it to a separate lookup table and use anti-joins to identify unmatched keys.

## Stage 3: exploration and visualization

### Module 16 — Exploratory data analysis

**Watch:** [Statistics in R for Beginners — Posit](https://www.youtube.com/watch?v=wfMAaXWHGog) (data import, tidyverse exploration, summaries and plots).

**Build:** Complete an EDA report on Gapminder 2007: inspect dimensions and types, profile missingness, calculate univariate summaries, compare groups, identify outliers, and finish with three evidence-based findings and limitations.

### Module 17 — ggplot2 fundamentals

**Watch:** [R Programming for Data Science — plotting fundamentals](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=31502s) (5:15:02 onwards) and [Statistics in R for Beginners — first ggplot](https://www.youtube.com/watch?v=wfMAaXWHGog&t=897s).

**Build:** Produce a histogram, bar chart, scatterplot and line chart from Gapminder. Label axes, use readable units and write one sentence describing the question each chart answers.

### Module 18 — ggplot2 customization

**Watch:** [How to make a data visualization in R — live TidyTuesday workflow, Posit](https://www.youtube.com/watch?v=hrRU2C5r5kA).

**Build:** Take one chart from Module 17 and improve it with facets, a suitable scale, annotations, a colorblind-conscious palette, readable labels and a source caption. Save it as a publication-quality PNG.

## Stage 4-5: statistical foundations and modeling

### Module 19 — Descriptive statistics

**Watch:** [R Programming for Data Science — summary and descriptive analysis](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=3150s) (52:30 onwards) and [Statistics in R for Beginners — Posit](https://www.youtube.com/watch?v=wfMAaXWHGog).

**Build:** Produce a grouped descriptive-statistics table by county for the synthetic Binti Rising survey. Include mean, median, standard deviation, IQR and valid count. Explain why the synthetic results do not describe real county populations.

### Module 20 — Correlation analysis

**Watch:** [Correlations and covariance in R — MarinStatsLectures](https://www.youtube.com/watch?v=XaNKst8ODEQ).

**Build:** Calculate Pearson and Spearman correlations between life expectancy and log GDP per capita in Gapminder 2007. Visualize the relationship, inspect outliers and explain why correlation does not establish causation.

### Module 21 — Linear regression

**Watch:** [Linear regression using R — R Programming 101](https://www.youtube.com/watch?v=-mGXnm0fHtI).

**Build:** Fit `lm(lifeExp ~ log10(gdpPercap))` using Gapminder 2007. Interpret the slope, generate predictions and confidence intervals, inspect residuals, and write a short paragraph on model limitations.

### Module 22 — Reproducible workflows

**Watch:** [Welcome to the Quarto workshop — Posit](https://www.youtube.com/watch?v=yvi5uXQMvu4) and [Introduction to R Markdown and reproducible reports — Duke Center for Computational Thinking](https://www.youtube.com/watch?v=PvfFr-eY77E).

**Build:** Turn one analysis script into a Quarto or R Markdown report that renders from a fresh session. Use relative paths, a fixed seed and a clear data-source statement. Confirm that the HTML output can be regenerated.

### Module 23 — tidymodels fundamentals

**Watch:** [Train, evaluate and deploy a machine-learning workflow with tidymodels — Posit](https://www.youtube.com/watch?v=O0Dklq-IZhw).

**Build:** Create a train/test split, recipe, model specification and workflow for predicting Gapminder life expectancy. Keep preprocessing inside the recipe and explain how that reduces leakage.

### Module 24 — Classification models

**Watch:** [Introduction to classification models using R and tidymodels — Microsoft Developer](https://www.youtube.com/watch?v=4nOPout6mv0).

**Build:** Define a binary outcome from the synthetic Binti Rising survey and train a classification workflow. Report a confusion matrix, sensitivity, specificity and ROC-AUC. Do not interpret the synthetic data as real programme evidence.

### Module 25 — Clustering

**Watch:** [R Programming for Data Science — hierarchical clustering](https://www.youtube.com/watch?v=NVyOEwOJgNQ&t=6149s) (1:42:29 onwards).

**Build:** Standardize log GDP per capita and life expectancy for Gapminder 2007, run a clustering method, compare candidate cluster counts and profile the groups. Explain why the clusters are descriptive, not natural country categories.

### Module 26 — Prediction and time series

**Watch:** [Tidy time series and forecasting in R — F4SG/Africast](https://www.youtube.com/watch?v=4pYlobR-rbQ).

**Build:** Select one country's historical Gapminder series or an annual public indicator from the World Bank. Plot the time series, create a chronological training/test split, fit a baseline and a forecast model, and compare errors. Never randomly shuffle time-ordered observations.

### Module 27 — Model evaluation and validation

**Watch:** [Train and evaluate a machine-learning workflow with tidymodels — Posit](https://www.youtube.com/watch?v=O0Dklq-IZhw) and [F4SG/Africast time-series forecasting workshop](https://www.youtube.com/watch?v=4pYlobR-rbQ) for residual diagnostics and time-aware evaluation.

**Build:** Compare two models against a baseline using the same resampling folds. Record mean and variability of the metrics, keep the test set untouched until final evaluation, and explain what uncertainty remains in the score.

### Module 28 — Model interpretability

**Watch:** [Train, evaluate and deploy with tidymodels — Posit](https://www.youtube.com/watch?v=O0Dklq-IZhw). For a focused explanation, [search YouTube for model interpretability in R](https://www.youtube.com/results?search_query=R+model+interpretability+permutation+importance+tidymodels).

**Build:** Calculate permutation importance on held-out data for your Module 27 model. Compare the most influential features with model performance, and distinguish an explanation of the model from a causal explanation of the real world.

## Stage 7: automation, data integration and deployment

### Module 29 — Automation and purrr

**Watch:** [The purrr package map functions in the tidyverse — DesignCodeDebugRepeat](https://www.youtube.com/watch?v=aIXvKCQA4qI). The video description links to downloadable practice files and auto-graded exercises.

**Build:** Put three CSV files in a list, write a reusable cleaning function, and use `purrr::map()` or `map_dfr()` to process them consistently. Return a clear error for any file that does not match the expected schema.

### Module 30 — Automated reporting

**Watch:** [Introduction to R Markdown and parameterized reports — Duke Center for Computational Thinking](https://www.youtube.com/watch?v=PvfFr-eY77E) and [Quarto workshop — Posit](https://www.youtube.com/watch?v=yvi5uXQMvu4).

**Build:** Create one parameterized report and render it for at least three county values. Confirm that the outputs are reproducible and that synthetic data are labelled as synthetic in every report.

### Module 31 — Accessing APIs

**Watch:** [How to work with APIs using R — httr2 tutorial](https://www.youtube.com/watch?v=8tilyqp4bZY) and [Importing/exporting data in R: APIs and JSON](https://www.youtube.com/watch?v=c_NElzWY5-I).

**Build:** Fetch a public World Bank indicator for Kenya using the course's World Bank fetch script or your own `httr2` request. Handle pagination, inspect the response, cache the result and keep tokens out of source code.

### Module 32 — Databases and SQL

**Watch:** [Importing and exporting data in R: SQL and database connections](https://www.youtube.com/watch?v=c_NElzWY5-I) (DBI and SQL sections).

**Build:** Create a local SQLite database, write a course data frame to a table, query it with SQL from R, and compare the query result with a `dplyr` transformation. Include the SQL statements in your report.

### Module 33 — Git and GitHub

**Watch:** [First steps with Git and GitHub in RStudio — Posit](https://www.youtube.com/watch?v=jN6tvgt3GK8).

**Build:** Create a feature branch, make a focused change to a lesson or analysis, commit it with a useful message, push it to GitHub and open a pull request. Show the diff and explain how version control supports reproducibility.

### Module 34 — Deployment with Shiny and Quarto

**Watch:** [Getting started with Shiny for R — Posit workshop](https://www.youtube.com/watch?v=Hzp2Atmb-tw), [Shiny for beginners — R Programming 101](https://www.youtube.com/watch?v=pI2-UakjCKM), and [Quarto workshop — Posit](https://www.youtube.com/watch?v=yvi5uXQMvu4).

**Build:** Create a small Shiny app that filters a course dataset and updates a chart, then render a companion Quarto report. Test both locally and write down what changes are needed before public deployment.

## Stage 8: capstone and advanced statistical practice

### Module 35 — Capstone scoping

**Watch:** [How to make a data visualization from raw data — Posit TidyTuesday workflow](https://www.youtube.com/watch?v=hrRU2C5r5kA).

**Build:** Write a one-page project brief: decision context, SMART research question, target population, outcome, predictors, unit of analysis, available data, license, risks and success criteria. Do not start modeling until the question and data provenance are clear.

### Module 36 — Capstone analysis

**Watch:** [Statistics in R for Beginners — Posit](https://www.youtube.com/watch?v=wfMAaXWHGog) and [How to make a data visualization in R — Posit](https://www.youtube.com/watch?v=hrRU2C5r5kA).

**Build:** Complete the end-to-end analysis for your chosen capstone tier. Include data audit, cleaning, EDA, appropriate statistical or predictive methods, diagnostics, uncertainty and a limitations section.

### Module 37 — Capstone portfolio publishing

**Watch:** [Quarto workshop — Posit](https://www.youtube.com/watch?v=yvi5uXQMvu4) and [Git/GitHub in RStudio — Posit](https://www.youtube.com/watch?v=jN6tvgt3GK8).

**Build:** Publish a clean GitHub repository with a useful README, reproducible source scripts, data provenance and license notes, rendered report, key figures, environment instructions and a self-assessment against the capstone rubric.

### Module 38 — Inferential statistics

**Watch:** [Hypothesis testing with Student's t-test in R — Peter Klappa](https://www.youtube.com/watch?v=2Tgd-E2ZtIw) and [Statistics in R for Beginners — Posit](https://www.youtube.com/watch?v=wfMAaXWHGog).

**Build:** Use the synthetic Binti Rising dataset to demonstrate a t-test, confidence interval, effect size and bootstrap interval. State assumptions and clearly label the results as instructional demonstrations—not estimates for Kenya's population.

### Module 39 — Experimental design and causal reasoning

**Watch:** [Introduction to DAGs for causal inference in R — UCLA Office of Advanced Research Computing](https://www.youtube.com/watch?v=_26Jzf4Zh9A).

**Build:** Draw a DAG for an early-warning/treatment question, identify confounders and a backdoor path, simulate confounding, and compare a naive estimate with an adjusted estimate. Add a short explanation of why observational association is not proof of impact.

### Module 40 — Bayesian primer

**Watch:** [Bayesian Statistics Using R — University of Canterbury](https://www.youtube.com/watch?v=l5IknTugFKY).

**Build:** Implement a Beta-Binomial update in base R. Compare a uniform, weakly informative and stronger prior on the same simulated data; plot the prior and posterior, calculate a credible interval, and explain how the prior affects the result.

## Reusable practical workflow

For each module, aim to produce one small artifact:

- **Code:** a script or notebook that runs from a clean session.
- **Evidence:** a table, plot, test output, model evaluation or rendered report.
- **Interpretation:** three to five sentences explaining what the output means and what it does not mean.
- **Reproducibility:** data source/license, package requirements, seed where randomness is used, and relative file paths.

Use the module's existing exercises and labs first. These video tasks are additional applications designed to help you transfer the lesson to an independent dataset or portfolio project.
