# Learning Objectives - Kamama 2026 R Data Science Course

**Version:** 2.0 (2026 curriculum upgrade)

Objectives are written with measurable verbs (Bloom level in brackets). Every objective must be assessable by at least one artifact in `assessments/` or `labs/` or `projects/`. The alignment matrix at the bottom maps each stage's objectives to the assessments that evidence them.

---

## 1. Course-level outcomes

A completing learner can:

1. **[Create]** Produce a reproducible, end-to-end data analysis in R: import real public data, clean it with a documented audit, model it, evaluate honestly, and publish the pipeline and report on GitHub.
2. **[Analyze]** Choose and justify appropriate descriptive, inferential, or predictive methods for a given question and dataset, and state their assumptions and limits.
3. **[Evaluate]** Assess model quality with correct held-out evaluation (cross-validation, baselines, confusion matrices, ROC-AUC) and detect leakage and overfitting.
4. **[Apply]** Automate multi-file workflows (purrr, parameterized R Markdown) and manage projects with Git and GitHub.
5. **[Explain and interpret]** Explain the Central Limit Theorem, calculate and interpret confidence intervals, select and conduct appropriate hypothesis tests, interpret regression and classification outputs, and communicate what p-values do and do not establish.
6. **[Create]** Communicate results to non-technical audiences with layered ggplot2 graphics and plain-language interpretation.
7. **[Evaluate]** Apply data governance habits: open-license verification, data dictionaries, missingness handling, honest synthetic-data labeling.
8. **[Create]** Complete a portfolio-grade capstone at one of three tiers (EDA / statistical investigation / predictive modeling) with a rubric-scored self-assessment.

---

## 2. Stage-level objectives

### Stage 0 - Onboarding and environment setup

- S0.1 Install and verify R 4.3+, RStudio, and Git. [Apply]
- S0.2 Open the course as an RStudio project and explain the working-directory model. [Understand]
- S0.3 Adopt the course learning loop (read, run, exercise, check, record). [Apply]

### Stage 1 - R programming foundations

- S1.1 Predict the result of type coercion and comparison operations. [Understand]
- S1.2 Manipulate vectors: creation, names, subsetting, vectorized arithmetic, NA handling. [Apply]
- S1.3 Parse and format text and dates (stringr, lubridate) on real survey exports. [Apply]
- S1.4 Use factors deliberately: ordered levels, recoding, drops. [Apply]
- S1.5 Write conditional logic and loops; select between vectorized, apply-family, and loop solutions with justification. [Create]
- S1.6 Write defensive functions with inputs, defaults, and error handling. [Create]
- S1.7 Debug systematically and recover from common runtime errors. [Apply]
- S1.8 Manage files and paths portably (here, relative paths). [Apply]

### Stage 2 - Data acquisition and cleaning

- S2.1 Import CSV, Excel, and JSON with correct column types. [Apply]
- S2.2 Export analysis artifacts as CSV, RDS, and rendered reports. [Apply]
- S2.3 Clean real data: deduplicate, repair coercion damage, recode, document every change in a cleaning log. [Create]
- S2.4 Reshape with pivots and join with verified keys (anti-join checks). [Apply]
- S2.5 Run and record a dataset audit (rows, dupes, missingness, ranges). [Apply]

### Stage 3 - Exploratory analysis and visualization

- S3.1 Execute the EDA loop and document findings as questions answered. [Analyze]
- S3.2 Construct correct chart types for the data relationship (bar/line/box/scatter/histogram). [Create]
- S3.3 Customize ggplot2 to publication standard (scales, facets, themes, captions). [Create]
- S3.4 Render an R Markdown report a non-technical reader can follow. [Create]

### Stage 4 - Probability and statistical foundations

- S4.1 Choose robust summary statistics for skewed and clean distributions. [Analyze]
- S4.2 Compute and interpret correlation (Pearson vs Spearman) with effect-size language. [Analyze]
- S4.3 **Explain** sampling distributions and the CLT via simulation. [Understand]
- S4.4 **Run** one-sample/two-sample t-tests, proportion tests, and chi-square tests; state assumptions. [Apply]
- S4.5 **Interpret** confidence intervals and p-values correctly; compute Cohen's d / Cramer's V. [Evaluate]
- S4.6 **Bootstrap** a statistic when parametric assumptions fail. [Apply]

### Stage 5 - Statistical modeling

- S5.1 Fit and interpret OLS: coefficients, R-squared, F-test, prediction. [Apply]
- S5.2 Diagnose regression (residual plots, multicollinearity, influential points) and fix what is fixable. [Evaluate]
- S5.3 **Design** a simple experiment: randomization, baseline balance, power intuition. [Create]
- S5.4 **Reason** about confounding with DAGs and detect Simpson's paradox. [Analyze]
- S5.5 **(Optional)** Update a Beta-Binomial posterior and contrast credible vs confidence intervals. [Understand]

### Stage 6 - Machine learning

- S6.1 Build leakage-safe tidymodels workflows (split/recipe/fit/augment/metrics). [Apply]
- S6.2 Train and tune classifiers; evaluate with confusion matrix, precision, recall, F1, ROC-AUC. [Evaluate]
- S6.3 Cluster and profile unsupervised groups with justified k. [Analyze]
- S6.4 Forecast with honest time-series validation (no shuffling). [Apply]
- S6.5 Compare models against baselines and select with resampling statistics. [Evaluate]
- S6.6 Explain predictions (coefficients, variable importance, partial effects). [Analyze]

### Stage 7 - Automation and reproducible research

- S7.1 Write dependency-manifested, seeded, relative-path pipelines. [Apply]
- S7.2 Iterate workflows with purrr (map families, safely). [Apply]
- S7.3 Render parameterized reports for many groups. [Create]
- S7.4 Fetch data from REST APIs and SQL databases with pagination and secrets hygiene. [Apply]
- S7.5 Use Git branching and PR workflow; publish Quarto/Shiny outputs. [Apply]

### Stage 8 - Capstone

- S8.1 Scope a real question with SMART criteria on an openly licensed dataset. [Create]
- S8.2 Execute the tier-appropriate analysis (EDA / inference+regression / predictive pipeline). [Create]
- S8.3 Evaluate honestly: baselines, resampling, limitations. [Evaluate]
- S8.4 Publish and defend the work: README, rendered report, self-assessment against the rubric. [Create]

---

## 3. Module-level objective map

Each module README carries its own numbered objectives (source of truth). The table maps modules to the stage outcomes they primarily serve:

| Module | Primary objectives | Secondary |
|---|---|---|
| 00, 01 | S0.1-S0.3 | - |
| 02 | S1.1 | S1.2 |
| 03 | S1.2 | S1.1 |
| 04 | S1.3 | S2.3 |
| 05 | S1.4 | - |
| 06 | S1.3 | - |
| 07 | S1.5 | - |
| 08 | S1.5 | S7.2 |
| 09 | S1.6 | - |
| 10 | S1.7 | - |
| 11 | S1.8 | S2.1 |
| 12 | S2.1 | S2.5 |
| 13 | S2.2 | - |
| 14 | S2.3, S2.5 | S1.3 |
| 15 | S2.4 | S2.3 |
| 16 | S3.1 | S3.4 |
| 17 | S3.2 | S3.4 |
| 18 | S3.3 | S3.2 |
| 19 | S4.1 | S4.5 |
| 20 | S4.2 | S5.4 |
| 21 | S5.1, S5.2 | S4.5 |
| 22 | S7.1 | S3.4 |
| 23 | S6.1 | S6.5 |
| 24 | S6.2 | S6.1 |
| 25 | S6.3 | - |
| 26 | S6.4 | S6.1 |
| 27 | S6.5 | S6.2 |
| 28 | S6.6 | S6.5 |
| 29 | S7.2 | S7.1 |
| 30 | S7.3 | S3.4 |
| 31 | S7.4 | S2.1 |
| 32 | S7.4 | S2.4 |
| 33 | S7.5 | S7.1 |
| 34 | S7.5 | S3.4 |
| 35 | S8.1 | S2.5 |
| 36 | S8.2, S8.3 | - |
| 37 | S8.4 | - |
| **38 (new)** | S4.3, S4.4, S4.5, S4.6 | S4.1 |
| **39 (new)** | S5.3, S5.4 | S4.4 |
| **40 (new, optional)** | S5.5 | S4.5 |

---

## 4. Assessment alignment matrix

| Stage | Formative (practice) | Summative (evidence) | Level (see ASSESSMENT_FRAMEWORK) |
|---|---|---|---|
| 0 | module exercises | quiz-phase-1 Q1-2 | L1 |
| 1 | module exercises, lab-01..03 | quiz-phase-1, challenge-01, mini-project-1 | L1-L3 |
| 2 | labs 04-05 | quiz-phase-2 part 1, challenge-02 | L2-L3 |
| 3 | lab-06 | quiz-phase-2 part 2, mini-project-2 | L3 |
| 4 | 38 simulation exercises | quiz-phase-2 part 3 | L1-L2 |
| 5 | lab-07, 39 design exercises | quiz-phase-2 part 4 | L3-L4 |
| 6 | lab-08 | quiz-phase-3, challenge-03 | L3-L4 |
| 7 | lab-09 | quiz-phase-3 part 2, mini-project-3 | L4 |
| 8 | capstone modules | tiered capstone + rubric | L5 |

Mastery rule: a stage is complete when its summative evidence reaches the rubric's "developing" band or above AND the learner's self-assessment is recorded. Advance without mastery only on the fast track, and record the debt in `PROGRESS.md`.
