# Glossary

**Version:** 2.0 (2026 curriculum upgrade)  
Plain-language definitions for the course's recurring vocabulary. Each entry
names the module that teaches it. Every term is also defined at first use in
its lesson; this file is the second reference, not a substitute.

## R and programming

| Term | Plain language | Taught in |
|---|---|---|
| R | A free programming language built for data analysis | 01 |
| RStudio | The program you write and run R in (the cockpit; R is the engine) | 01 |
| Console | Where code runs immediately; a scratchpad, not memory | 01 |
| Script | A saved `.R` file; your reproducible record | 01 |
| Package | A bundle of functions, docs and examples someone contributed | 01 |
| CRAN | The official R package archive (20,000+ packages) | 01 |
| tidyverse | A family of packages sharing one design philosophy | 01 |
| Variable | A name attached to a value (`visits <- 342`) | 01 |
| Vector | A sequence of values of one type; R's core data structure | 01, 03 |
| Vectorization | Operations applied to every element at once, no loop | 01, 03 |
| Data type | The kind of a value: numeric, integer, character, logical | 01, 02 |
| Coercion | R silently converting mixed values to one flexible type | 01, 02 |
| NA | Missing - the value is unknown, not zero and not an error | 01, 14 |
| Factor | A categorical variable with a fixed set of levels | 05 |
| Date-time | Calendar dates and timestamps (`Date`, `POSIXct`) | 06 |
| Conditional | Code that chooses: `if`, `else`, `ifelse`, `switch` | 07 |
| Loop | Repeating code: `for`, `while`; often better vectorized | 08 |
| Function | A named, reusable block of code with inputs and output | 09 |
| Error / warning / message | Stop vs caution vs note - different severity | 10 |
| Debugging | Finding and fixing mistakes: traceback, `browser()`, minimal example | 10 |
| Working directory | The folder R reads/writes relative to; projects anchor it | 11, 22 |
| Relative path | A file location stated from the project root, portable | 11 |

## Tidyverse and data workflow

| Term | Plain language | Taught in |
|---|---|---|
| Tibble | A modern, stricter data frame | 12 |
| tibble reader | `readr` - fast, predictable CSV/TSV importing | 12 |
| dplyr | Verbs for tables: filter, select, mutate, group_by, summarize | 14-16 |
| tidyr | Reshaping: `pivot_longer()`, `pivot_wider()`, joins | 15 |
| Join | Combining tables by matching keys (left, inner, full) | 15 |
| Key | The column(s) two tables are matched on | 15 |
| Pipe `\|>` / `%>%` | "then": feed the left result into the next step | 14 |
| tidy data | One row per observation, one column per variable | 15 |
| stringr | Consistent text-manipulation functions | 04 |
| lubridate | Friendly date-time parsing and arithmetic | 06 |
| ggplot2 | Grammar-of-graphics plotting: layers of data + aesthetics + geoms | 17 |
| Aesthetic (aes) | How a variable maps to a visual property (x, y, color, size) | 17 |
| Geom | The mark drawn: points, lines, bars, boxplots | 17 |
| Facet | Splitting one plot into panels by a variable | 18 |
| viridis | A colorblind-safe palette family this course recommends | 18 |
| skimr | One-glance summaries of every column | 01, 16 |
| here | Unambiguous project-root-relative paths | 11, 22 |

## Statistics and inference

| Term | Plain language | Taught in |
|---|---|---|
| Population vs sample | Everyone you care about vs the data you actually have | 19, 38 |
| Distribution | The shape of values: center, spread, skew, tails | 19 |
| Mean / median | Balance point vs middle value (median survives outliers) | 19 |
| Variance / SD | Average squared spread / spread in original units | 19 |
| IQR | The middle 50% spread; robust to outliers | 19 |
| Outlier | A value far from the pattern; investigate, don't auto-delete | 16, 19 |
| Correlation | Strength of linear association (-1 to 1); not causation | 20 |
| Spearman correlation | Correlation on ranks; survives skew and outliers | 20 |
| Effect size | How big the difference is, not just whether one exists | 20, 38 |
| Sampling distribution | The spread of a statistic if you resampled forever | 38 |
| Central Limit Theorem | Sample means are roughly normal, whatever the data's shape | 38 |
| Standard error | The sampling spread of a statistic (sharinks with n) | 38 |
| Confidence interval | A plausible range for the true value | 38 |
| Hypothesis test | A rule for deciding if a result is surprising under "no effect" | 38 |
| p-value | How surprising the data is if there were truly no effect | 38 |
| t-test | Compares two group means (Welch for unequal variance) | 38 |
| Chi-square test | Compares counts across categories | 38 |
| Cramer's V | Strength of a category-vs-category association | 38 |
| Bootstrap | Resample your own data to estimate uncertainty without formulas | 38 |
| Statistical power | Chance of detecting a real effect if it exists | 39 |
| Confounder | A third variable driving both X and Y, faking a link | 39 |
| Randomization | Assigning treatments by chance to balance confounders | 39 |
| Simpson's paradox | An aggregate trend reverses when groups are separated | 39 |
| DAG | A drawn model of cause-and-effect assumptions | 39 |
| Prior / posterior | Belief before data / belief after data (Bayesian) | 40 |
| Credible interval | Bayesian plausible range, statement about the parameter | 40 |

## Modeling and machine learning

| Term | Plain language | Taught in |
|---|---|---|
| Regression | Fitting a line (or curve) to predict/estimate with X's | 21 |
| Residual | Actual minus predicted; what the model failed to explain | 21 |
| Diagnostics | Checks: linearity, residual pattern, outliers, collinearity | 21 |
| Multicollinearity | Predictors telling the same story; unstable estimates | 21 |
| tidymodels | The tidyverse modeling framework (recipes, workflows, resamples) | 23 |
| Recipe | A preprocessing plan (impute, encode, scale) | 23 |
| Train / test split | Data you learn from vs data you judge on | 23, 27 |
| Cross-validation | Repeated honest splits so one split can't fool you | 23, 27 |
| Overfitting | Memorizing noise; great on training data, poor on new data | 23, 27 |
| Leakage | Test information sneaking into training; the honest-model killer | 23, 27 |
| Baseline | The simple model you must beat (majority class, mean) | 23, 27 |
| Confusion matrix | The four-way table of correct/incorrect classifications | 24, 27 |
| Precision / Recall | Of flagged cases, how many real / of real cases, how many caught | 24, 27 |
| F1 | The harmonic balance of precision and recall | 24, 27 |
| ROC-AUC | Ranking quality across all thresholds (0.5 = coin flip) | 24, 27 |
| Clustering | Grouping without labels (k-means, hierarchical) | 25 |
| Time-series split | Judge on the future, never the past (honest forecast splits) | 26 |
| Interpretability | Explaining *why* a model predicts what it predicts | 28 |

## Reproducibility and data governance

| Term | Plain language | Taught in |
|---|---|---|
| Reproducibility | Someone else (or future-you) can rerun and get your result | 22 |
| R Markdown / Quarto | Documents mixing prose, code, and rendered output | 22, 34 |
| Parameterized report | One template, many inputs, rendered in a loop | 30 |
| renv | R's project-environment and version-locking tool | 22, docs |
| `renv.lock` | The exact package-version record for a project | docs |
| Git | Version control: tracked history of every change | 33 |
| Commit | One saved, described snapshot of changes | 33 |
| CI | Continuous Integration: automated checks on every push | docs |
| testthat | R's unit-testing framework; used for the grading harness | tests |
| Data dictionary | A table defining every column: type, meaning, quirks | 14, data |
| Open license | Permission documented by the source (CC-BY, CC0, ...) | data |
| Synthetic data | Simulated values, safe to share, never real evidence | data |
| Skip logic | Survey pattern: a question is blank because it didn't apply | 14, data |
| Provenance | Where data came from and what was done to it | data |

## Assessment vocabulary

| Term | Plain language | Defined in |
|---|---|---|
| L1-L5 | Knowledge check -> capstone, the five assessment levels | framework |
| Baseline comparison | Being honest about whether you beat simple | framework |
| Computed, not asserted | Every finding traces to code someone can run | framework |
| PARTIAL RESULT | Harness outcome when blocks are missing - never a false zero | harness |
| Closed-book first attempt | Quiz taken before the answer key is opened | framework |
| AI-use disclosure | One written line about what AI helped with (L3+) | framework |
