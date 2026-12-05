# Decision-first one-page notes: Kamama 2026 R Data Science Course

**Scope:** modules 00-40 (41 modules). These notes are entry cards for the existing full lessons, exercises, solutions, scripts and assessment framework. They do not replace those materials.

**Layout:** each module has one plain-language main lane and one optional collapsible formalism lane. The sequence is artefact, decision, explanation, common mistake, evidence.

**Data integrity:** the Binti Rising file is synthetic training data. Gapminder and built-in R datasets are used under their documented source and licence conditions. No uncomputed statistic is stated as a course finding.

## Module 00: Course orientation and environment setup

**After this note, you can open the repository as a reproducible R project and capture the environment.**

### Start with the artefact

Start from the repository's `README.md`, `PROGRESS.md` and `sessionInfo()` output. Confirm that R, RStudio and Git are separate tools, then run the first script from the project root.

### Main lane: plain language

The project is the working folder that contains the data, scripts, modules and outputs. A successful console command is not yet a saved lesson artefact.

**Common wrong intuition:** RStudio is not the R language, and a command typed only into the console is not a reproducible script.

**Produce:** a first script, project-open check and environment record.

<details>
<summary>Optional formalism lane</summary>

Record R.version, package versions and working-directory assumptions. Use project-relative paths and capture sessionInfo() when an output depends on a package version.

</details>

---

## Module 01: R and RStudio ecosystem

**After this note, you can choose the right place to write, run and save an R command.**

### Start with the artefact

Start with an `.R` script that imports a course dataset and prints a summary. Show the same command in the console, then save it and rerun from the script.

### Main lane: plain language

The console is for trying a command; a script is for keeping the steps; a project keeps the files and paths together.

**Common wrong intuition:** A result visible in the console does not prove that the script can recreate it.

**Produce:** saved script and a clean-run record.

<details>
<summary>Optional formalism lane</summary>

The source file defines an ordered program; use explicit package dependencies and an isolated project library where reproducibility requires it.

</details>

---

## Module 02: R syntax and data types

**After this note, you can preserve the intended type when transforming a field.**

### Start with the artefact

Start with a survey field that contains both numbers and text. Use `str()` and `class()` before coercion, and inspect what happens to an invalid value.

### Main lane: plain language

R stores values in types. Converting text to numeric can create `NA`, so inspect the values that failed conversion.

**Common wrong intuition:** A number-looking string is not automatically a valid number.

**Produce:** type audit and safe conversion rule.

<details>
<summary>Optional formalism lane</summary>

R's coercion hierarchy can convert mixed atomic vectors to a common type. Validate with `is.na()` after parsing and preserve original values for audit.

</details>

---

## Module 03: Vectors and vectorization

**After this note, you can apply a rule to every row without writing a manual loop.**

### Start with the artefact

Start with a vector of attendance percentages and a threshold rule. Use vectorised comparison, then compare the result with an explicit loop on the same values.

### Main lane: plain language

A vector operation applies one rule to many values and reduces repeated code.

**Common wrong intuition:** `length(x)` is the number of elements, not a promise that every value is valid.

**Produce:** vectorised result and edge-case tests.

<details>
<summary>Optional formalism lane</summary>

Vectorised operations are elementwise functions over atomic vectors; recycling rules must be understood and checked for unintended length mismatch.

</details>

---

## Module 04: Strings and text basics

**After this note, you can normalise a phone or county field without erasing meaningful information.**

### Start with the artefact

Start with the module's Kenyan phone-number and county-name examples. Inspect raw strings, trim whitespace and standardise a documented format using `stringr` before matching or grouping.

### Main lane: plain language

Text cleanup changes what counts as the same value. Keep a raw column and a normalised column when the original form matters.

**Common wrong intuition:** Removing every punctuation mark or leading zero can destroy information needed to interpret a phone number.

**Produce:** raw/normalised comparison and validation table.

<details>
<summary>Optional formalism lane</summary>

Use anchored regular expressions and explicit capture groups. Test valid, invalid, blank and already-normalised inputs; do not assume every string matches the same pattern.

</details>

---

## Module 05: Factors

**After this note, you can encode category order only when the categories really have an order.**

### Start with the artefact

Start with a table of satisfaction responses or status labels. Decide whether the category is nominal or ordered before converting it to a factor.

### Main lane: plain language

A factor stores a set of allowed categories. The order of the levels affects plots and models.

**Common wrong intuition:** Alphabetical order is not necessarily the business order.

**Produce:** factor definition, level order and missing-level check.

<details>
<summary>Optional formalism lane</summary>

For a factor with levels L=(l1,...,lk), the integer codes are labels' internal indices, not meaningful numeric distances.

</details>

---

## Module 06: Dates and times

**After this note, you can parse dates and report when a value cannot be interpreted.**

### Start with the artefact

Start with the `submission_date` field from the synthetic Binti Rising survey export. Inspect the raw strings, parse with lubridate and list the failed values.

### Main lane: plain language

A date is a calendar value, not a string to compare alphabetically.

**Common wrong intuition:** A date parser that returns no visible error may still create missing dates.

**Produce:** date parsing audit and out-of-range report.

<details>
<summary>Optional formalism lane</summary>

Parsing format must match the source representation. Keep raw and parsed fields, record timezone where relevant and validate plausible date ranges.

</details>

---

## Module 07: Conditionals

**After this note, you can write a rule that separates valid and invalid cases explicitly.**

### Start with the artefact

Start with an attendance status field. Classify Present, Absent, Late and Leave, then test an unknown label and a missing value.

### Main lane: plain language

A conditional routes each value through a rule. It should define what happens when no expected case matches.

**Common wrong intuition:** A missing value is not a normal 'else' category unless you explicitly decide it is.

**Produce:** decision table and tests for all branches.

<details>
<summary>Optional formalism lane</summary>

For mutually exclusive predicates p1...pk, test coverage and overlap. Use an explicit default/error branch rather than silently assigning an unknown value.

</details>

---

## Module 08: Loops and iteration

**After this note, you can repeat a task over many files while recording failures.**

### Start with the artefact

Start with a folder containing several county CSV files. Run the same import and summary over each file and produce a result keyed by the file name.

### Main lane: plain language

A loop is useful when the same operation must be repeated. Keep inputs, outputs and errors identifiable.

**Common wrong intuition:** A loop that stops at the first bad file can hide the fact that the rest of the batch was never processed.

**Produce:** batch summary and per-file status log.

<details>
<summary>Optional formalism lane</summary>

Iteration maps each input to an output; log the mapping and error state so incomplete batches are visible and recoverable.

</details>

---

## Module 09: Writing functions

**After this note, you can turn a repeated analysis into a function with a clear contract.**

### Start with the artefact

Start with the same summary calculation repeated in two scripts. Move it into a function with required columns, a stated output and an informative error when the data are incomplete.

### Main lane: plain language

A function is a reusable promise: given valid inputs, it returns a predictable result.

**Common wrong intuition:** A function that hides assumptions in global variables is difficult to test or reuse.

**Produce:** documented function and unit tests.

<details>
<summary>Optional formalism lane</summary>

Define preconditions, return type and invariants. Use small pure functions where practical and pass dependencies as arguments.

</details>

---

## Module 10: Debugging and error handling

**After this note, you can diagnose an error from its message and the state that produced it.**

### Start with the artefact

Start with a failed import or a missing-column error. Reproduce the problem with the smallest input, inspect `str()` and traceback, then fix one cause at a time.

### Main lane: plain language

Debugging is evidence gathering. Do not guess at a fix before locating the failure.

**Common wrong intuition:** Suppressing a warning or wrapping everything in `try()` does not repair the underlying problem.

**Produce:** minimal reproducible example and regression test.

<details>
<summary>Optional formalism lane</summary>

Use condition classes and explicit error handling. Preserve context and fail early when an input violates the contract.

</details>

---

## Module 11: Files and paths

**After this note, you can make a script work from the project root on another computer.**

### Start with the artefact

Start with an input path and output path in the repository. Replace machine-specific absolute paths with `file.path()` and confirm the file exists before reading it.

### Main lane: plain language

A path is part of the project design. The same script should find files from a documented starting location.

**Common wrong intuition:** A path that works on one machine is not portable evidence.

**Produce:** portable path helper and clean-run instruction.

<details>
<summary>Optional formalism lane</summary>

Resolve paths relative to the project root; distinguish working directory from source-file location and validate inputs with `file.exists()`.

</details>

---

## Module 12: Importing data

**After this note, you can verify the imported table before analysis.**

### Start with the artefact

Start with the synthetic Binti Rising CSV. Import it with `readr::read_csv()`, inspect column specifications and compare `nrow()` with the source file's record expectation.

### Main lane: plain language

Importing is not just opening a file. Check types, missing-value markers, encoding and delimiter first.

**Common wrong intuition:** Automatic type guessing is a convenience, not a validation rule.

**Produce:** import log, schema summary and parse-problem report.

<details>
<summary>Optional formalism lane</summary>

Treat parsing problems as data-quality results. Use explicit `col_types` when the schema is known and preserve parse problems for review.

</details>

---

## Module 13: Exporting data

**After this note, you can save an output that another analyst can trace back to its inputs.**

### Start with the artefact

Start with a cleaned analysis table and a report-ready summary. Export the output to a new folder, verify that the file can be read back, and never overwrite the raw source.

### Main lane: plain language

An export is a deliverable with a format, date, provenance and known limitations.

**Common wrong intuition:** A CSV filename alone does not identify which analysis produced it.

**Produce:** exported file, output manifest and round-trip check.

<details>
<summary>Optional formalism lane</summary>

Define output schema, encoding, date convention and version. Test round-trip parsing and include a manifest linking outputs to code and data revisions.

</details>

---

## Module 14: Data cleaning

**After this note, you can clean the Binti Rising export without turning missing values into zero.**

### Start with the artefact

Start with the Binti Rising synthetic 2026 export. `cash_amount_kes` arrives as character because comma-formatted entries such as `5,139` occur alongside numeric-looking strings; empty cells are read as `NA`. Keep the raw import, parse the amount deliberately and inspect failures.

### Main lane: plain language

First identify why the value is missing or malformed. Skip logic, no response and data-entry errors need different treatment.

**Common wrong intuition:** A blank is not zero, and deleting every row with an `NA` can bias the analysis.

**Produce:** raw-to-clean pipeline, DQA log and validation assertions.

<details>
<summary>Optional formalism lane</summary>

Use an explicit parsing rule, duplicate key and validity constraints. Document whether missingness is structural, administrative or unresolved before imputation.

</details>

---

## Module 15: Data reshaping and joins

**After this note, you can change a table's shape without changing its observational grain by accident.**

### Start with the artefact

Start with a country-year table in wide form and reshape it to a tidy long form. Before a join, state whether one row represents country, year or country-year.

### Main lane: plain language

Pivoting changes the layout; joining changes how records relate. Keep the unit of observation visible.

**Common wrong intuition:** A join that duplicates a row can duplicate an outcome in every later summary.

**Produce:** tidy table, join audit and before/after row counts.

<details>
<summary>Optional formalism lane</summary>

Declare key constraints and check row cardinality. Use pivot_longer/pivot_wider only when the identifier columns define the intended observational unit.

</details>

---

## Module 16: Exploratory data analysis

**After this note, you can identify implausible values and variation before selecting a model.**

### Start with the artefact

Start with the course's Gapminder dataset. Inspect `summary()`, missingness and distributions by continent/year; check whether a plot hides a small group or extreme value.

### Main lane: plain language

EDA is the first attempt to understand the shape and limits of the data, not a search for a story to sell.

**Common wrong intuition:** One average can hide very different distributions across countries or years.

**Produce:** EDA report and questions requiring further analysis.

<details>
<summary>Optional formalism lane</summary>

Combine univariate summaries, stratified summaries and visual diagnostics. Track sample size, missingness and units with each summary.

</details>

---

## Module 17: ggplot2 fundamentals

**After this note, you can map a variable to a visual property and distinguish it from a fixed setting.**

### Start with the artefact

Start with the module's Gapminder 2007 scatter plot: GDP per capita on x, life expectancy on y and continent as colour. Compare `aes(colour = continent)` with `geom_point(colour = 'grey40')`.

### Main lane: plain language

Inside `aes()` maps a data variable; outside `aes()` sets a constant visual value.

**Common wrong intuition:** Putting a constant inside `aes()` creates a legend for a value that is not a data variable.

**Produce:** annotated ggplot and a short explanation of mapping vs setting.

<details>
<summary>Optional formalism lane</summary>

A grammar-of-graphics plot combines data, mappings, statistical transformations, geoms, scales, coordinates and theme. Each layer inherits or overrides mappings.

</details>

---

## Module 18: ggplot2 customization

**After this note, you can make a chart readable without changing what the data say.**

### Start with the artefact

Start with the same scatter plot and add units, a finding-led title, a caption and accessible scales. Compare the output before and after each change.

### Main lane: plain language

Style should help the reader interpret the evidence. It should not change the underlying numbers.

**Common wrong intuition:** A polished theme cannot fix a misleading scale or an unclear denominator.

**Produce:** final chart, caption and accessibility check.

<details>
<summary>Optional formalism lane</summary>

Separate data mapping, scale transformation and coordinate zoom. State any transformation such as log10 because it changes how distances are read.

</details>

---

## Module 19: Descriptive statistics

**After this note, you can choose summaries that reflect the distribution and the question.**

### Start with the artefact

Start with the module's summary table for life expectancy or household amount. Inspect the histogram and outliers before choosing mean, median, SD, IQR or quantiles.

### Main lane: plain language

The mean answers an average question; the median describes the middle value. Neither replaces the distribution.

**Common wrong intuition:** The mean is not always a typical value, especially when a distribution is skewed.

**Produce:** descriptive table with units, n and distribution plot.

<details>
<summary>Optional formalism lane</summary>

For a sample, report estimators with defined denominator conventions; pair location with spread and disclose the sample size and missingness rule.

</details>

---

## Module 20: Correlation analysis

**After this note, you can describe association without turning it into cause.**

### Start with the artefact

Start with a scatter plot of GDP per capita and life expectancy for one year in Gapminder. Inspect curvature, clusters, influential points and the variables' scales before calculating r.

### Main lane: plain language

Correlation summarises linear co-movement. The plot shows whether a single number is an adequate summary.

**Common wrong intuition:** A strong correlation does not establish that changing one variable will change the other.

**Produce:** scatter plot, coefficient and non-causal interpretation.

<details>
<summary>Optional formalism lane</summary>

Pearson r=Cov(X,Y)/(s_X s_Y) measures linear association and is sensitive to outliers. Spearman rho measures rank association; neither solves confounding.

</details>

---

## Module 21: Linear regression

**After this note, you can interpret a coefficient in the units of the original variables.**

### Start with the artefact

Start with the built-in ToothGrowth data: `lm(len ~ dose, data = ToothGrowth)`. Read the slope in millimetres per mg/day, then examine residuals and the dose range before writing the interpretation.

### Main lane: plain language

The slope describes the modelled change in the outcome for a one-unit increase in the predictor, subject to the model and study design.

**Common wrong intuition:** The intercept may be an extrapolation if zero is outside the observed dose range; a slope is not automatically causal.

**Produce:** coefficient interpretation, residual plots and interval comparison.

<details>
<summary>Optional formalism lane</summary>

For y_i=beta_0+beta_1 x_i+epsilon_i, report beta_1, SE, interval and diagnostics. Distinguish confidence intervals for the mean response from prediction intervals for a new observation.

</details>

---

## Module 22: Reproducible workflows

**After this note, you can rerun the same analysis from a fresh R session and capture its dependencies.**

### Start with the artefact

Start with a report that reads data, transforms it and saves a figure. Restart R, run the script top-to-bottom and compare outputs with the committed artefacts.

### Main lane: plain language

A reproducible workflow makes dependencies, inputs and outputs explicit.

**Common wrong intuition:** A notebook that works only because objects remain in memory is not a clean workflow.

**Produce:** fresh-session run and reproducibility checklist.

<details>
<summary>Optional formalism lane</summary>

Use deterministic paths, explicit package dependencies, a session record and controlled random seeds. Separate raw inputs, derived outputs and reports.

</details>

---

## Module 23: tidymodels fundamentals

**After this note, you can build preprocessing and modelling into one leakage-safe recipe.**

### Start with the artefact

Start with a recipe and model workflow for a training dataset. Identify where imputation, scaling and feature creation are estimated, then check they are fitted only on training folds.

### Main lane: plain language

A workflow bundles the steps needed to train and predict. Preprocessing belongs inside the resampling procedure.

**Common wrong intuition:** Scaling or imputing the whole dataset before cross-validation leaks information from validation rows.

**Produce:** workflow object, resampling result and leakage check.

<details>
<summary>Optional formalism lane</summary>

A recipe learns preprocessing parameters on analysis folds. The resampling design estimates performance of the full modelling procedure, not only the estimator.

</details>

---

## Module 24: Classification models

**After this note, you can choose a decision threshold with an explicit error trade-off.**

### Start with the artefact

Start with predicted probabilities and an actual confusion matrix. Compare the default 0.5 threshold with a threshold that matches the cost of missed positives and false alarms.

### Main lane: plain language

A probability score is not yet an operational decision. The threshold turns a score into an action.

**Common wrong intuition:** The default 0.5 cut-off is not universally appropriate.

**Produce:** threshold table, confusion matrix and decision note.

<details>
<summary>Optional formalism lane</summary>

For threshold t, classify positive when p_hat>=t. Evaluate sensitivity, specificity, precision, recall and expected loss under the chosen class prevalence.

</details>

---

## Module 25: Clustering

**After this note, you can test whether cluster profiles are stable enough to be used.**

### Start with the artefact

Start with a cluster profile table and cluster-size chart. Compare different seeds and feature scaling before giving groups descriptive names.

### Main lane: plain language

A clustering algorithm groups observations according to a chosen distance and representation.

**Common wrong intuition:** A stable colour in a plot does not establish a meaningful segment.

**Produce:** cluster profiles, stability summary and no-overclaim statement.

<details>
<summary>Optional formalism lane</summary>

K-means minimises within-cluster squared distances. Assess sensitivity to k, scaling and initial centroids; consider silhouette or resampling stability as diagnostics.

</details>

---

## Module 26: Prediction and time series

**After this note, you can evaluate a forecast in the order the data would arrive.**

### Start with the artefact

Start with the module's time-series plot and forecast output. Mark the cutoff date and test the model on later observations; compare against a naive baseline.

### Main lane: plain language

The forecast should be evaluated on information that would actually have been available at the time.

**Common wrong intuition:** Randomly splitting adjacent time points can make a forecast look better than it is.

**Produce:** forecast plot and time-aware evaluation table.

<details>
<summary>Optional formalism lane</summary>

Use rolling-origin resampling and report errors by horizon. Distinguish forecast uncertainty from parameter uncertainty and historical fit.

</details>

---

## Module 27: Model evaluation and validation

**After this note, you can report performance with a clear validation design and baseline.**

### Start with the artefact

Start with the model comparison table. Check which resamples were used, whether class proportions were preserved and whether every preprocessing step was fitted within each fold.

### Main lane: plain language

The score only means what the validation design allows it to mean.

**Common wrong intuition:** A single split can be lucky, and a metric without the test population is incomplete.

**Produce:** model comparison and validation statement.

<details>
<summary>Optional formalism lane</summary>

Report metric M across folds with mean and variability; use stratification where appropriate and keep a final test set independent of tuning.

</details>

---

## Module 28: Model interpretability

**After this note, you can explain what the model learned without claiming more than the explanation shows.**

### Start with the artefact

Start with a variable-importance or partial-dependence plot from the module. Compare the explanation to the data distribution and check whether correlated features share importance.

### Main lane: plain language

An explanation describes how a model behaves under a method. It is not automatically a causal mechanism.

**Common wrong intuition:** Feature importance is not the same as policy importance or causal effect.

**Produce:** interpretability report with caveats and stability check.

<details>
<summary>Optional formalism lane</summary>

Permutation importance measures performance change under feature permutation; partial dependence averages model predictions over a feature grid and can create unrealistic combinations under dependence.

</details>

---

## Module 29: Automation and purrr

**After this note, you can run the same county reporting task reliably and log any failures.**

### Start with the artefact

Start with the module's county export task: one output per county from the Binti Rising synthetic survey. Use `walk2()` for side-effect exports and `safely()` to keep one bad input from hiding the rest of the batch.

### Main lane: plain language

Automation should make repetition consistent and failures visible.

**Common wrong intuition:** A batch that stops at the first error can leave a folder containing only some outputs with no explanation.

**Produce:** county outputs, run log and exception summary.

<details>
<summary>Optional formalism lane</summary>

Use typed map variants for returned values and walk for side effects; capture errors and results as separate fields so partial completion is detectable.

</details>

---

## Module 30: Automated reporting

**After this note, you can turn an analysis into a report whose parameters and data version can be recovered.**

### Start with the artefact

Start with a rendered Quarto report. Inspect its source, parameter values, output path and data manifest, then render it from a fresh session.

### Main lane: plain language

A report is a reproducible output of a workflow, not just a document with a chart pasted in.

**Common wrong intuition:** A PDF or HTML output alone does not reveal which data and parameters produced it.

**Produce:** parameterised report, render log and source manifest.

<details>
<summary>Optional formalism lane</summary>

Parameterised documents define input parameters and render a known code path. Record source revision, data version and session information with the output.

</details>

---

## Module 31: Accessing APIs

**After this note, you can request only the fields required and record the response provenance.**

### Start with the artefact

Start with a JSON response from a public API. Inspect status code, schema, pagination and rate-limit information before converting the payload to a table.

### Main lane: plain language

An API is an interface with a contract. Validate the response rather than assuming every request succeeds.

**Common wrong intuition:** HTTP 200 does not mean the returned data are complete or semantically correct.

**Produce:** API retrieval script and response provenance record.

<details>
<summary>Optional formalism lane</summary>

Handle methods, status codes, pagination, timeouts and rate limits. Store retrieval timestamp, endpoint, parameters and schema version.

</details>

---

## Module 32: Databases and SQL

**After this note, you can query the correct grain and parameterise user-supplied values.**

### Start with the artefact

Start with a grouped SQL query joining two course tables. Inspect primary keys and explain why the query groups at its final reporting level before pulling the result into R.

### Main lane: plain language

The database does the filtering and grouping close to the data. Use parameters for values supplied by users or external forms.

**Common wrong intuition:** A SQL query that returns a plausible total can still count duplicated rows after a join.

**Produce:** SQL file, query result and grain check.

<details>
<summary>Optional formalism lane</summary>

Use explicit joins and `GROUP BY`; parameterise inputs rather than pasting strings into SQL. Validate keys and query plans for larger tables.

</details>

---

## Module 33: Git and GitHub

**After this note, you can make a change reviewable and reversible.**

### Start with the artefact

Start with a `git diff` and branch history. Identify which files belong to one change, write a descriptive commit and compare the branch with `main` before opening a PR.

### Main lane: plain language

Git records how a project changed. A pull request is the reviewable proposal to merge that change.

**Common wrong intuition:** Committing everything in the working directory makes review and rollback harder.

**Produce:** feature branch, PR description and CI result.

<details>
<summary>Optional formalism lane</summary>

Use small coherent commits, branch protection, CI and a merge base that includes the current target branch. Treat generated files consistently with project policy.

</details>

---

## Module 34: Deployment with Shiny and Quarto

**After this note, you can publish a report or app with documented runtime and access assumptions.**

### Start with the artefact

Start with a local Shiny app or Quarto site. Confirm it runs from a clean session, identify external dependencies and document what changes between local and hosted environments.

### Main lane: plain language

A deployment is the running service plus its dependencies, configuration, access rules and support owner.

**Common wrong intuition:** A successful local preview is not proof that the hosted version has the same environment or permissions.

**Produce:** deployment checklist and reproducible local preview.

<details>
<summary>Optional formalism lane</summary>

Separate build-time from runtime dependencies, environment variables and secrets; test health, routing, resource limits and access controls.

</details>

---

## Module 35: Capstone scoping

**After this note, you can convert a broad interest into a bounded, answerable research problem.**

### Start with the artefact

Start with a draft proposal. Highlight the population, unit, decision, outcome, time period, data source and what the project will not attempt.

### Main lane: plain language

A good project has a clear question and a realistic evidence plan.

**Common wrong intuition:** A topic is not a research question, and more variables do not make a project stronger.

**Produce:** one-page project charter and scope exclusions.

<details>
<summary>Optional formalism lane</summary>

Define an estimand and feasible data-generating process. Align the question, unit, design, available observations and analysis capacity before approval.

</details>

---

## Module 36: Capstone analysis

**After this note, you can produce a defensible analysis from the selected data.**

### Start with the artefact

Start with the capstone analysis table, data dictionary and code output. Reproduce one headline result from the raw source and inspect each transformation.

### Main lane: plain language

Analysis is the evidence chain between the research question and the reported conclusion.

**Common wrong intuition:** A chart or model output copied into a report without its data lineage is not a defensible result.

**Produce:** analysis script, diagnostics and traceable tables.

<details>
<summary>Optional formalism lane</summary>

Make the analysis pipeline deterministic and check key invariants. Separate exploratory decisions from confirmatory analysis and document deviations from plan.

</details>

---

## Module 37: Capstone portfolio

**After this note, you can present the complete work so an external reviewer can rerun it.**

### Start with the artefact

Start with the GitHub repository, project README, data licence note, output folder and presentation. Follow the steps as a reviewer who has never seen the project.

### Main lane: plain language

A portfolio demonstrates both the result and how it was produced.

**Common wrong intuition:** A polished chart cannot substitute for a working project and honest limitations.

**Produce:** review-ready repo, report and defence presentation.

<details>
<summary>Optional formalism lane</summary>

Package code, data provenance, environment, tests, results and a concise argument. Make the repository navigable and avoid publishing restricted data.

</details>

---

## Module 38: Inferential statistics

**After this note, you can interpret a confidence interval and test in the context of the sampling design.**

### Start with the artefact

Start with a comparison table containing n, estimate, standard error and interval. Explain the target population and sampling method before interpreting the p-value.

### Main lane: plain language

Inference uses a sample to reason about a population, under assumptions about how observations were collected.

**Common wrong intuition:** A confidence interval is not a range containing 95% of individual observations.

**Produce:** estimate, interval and assumptions paragraph.

<details>
<summary>Optional formalism lane</summary>

For an approximately normal estimator, CI=theta_hat ± z_(1-alpha/2)SE. Match the estimator and SE to the design, clustering and distribution.

</details>

---

## Module 39: Experimental design and causality

**After this note, you can design a comparison that addresses selection and time effects.**

### Start with the artefact

Start with the allocation plan, baseline table and outcome timeline. Check whether treatment assignment is random, whether groups are comparable and whether units can influence one another.

### Main lane: plain language

Causal design is about finding a credible comparison for what would have happened without the intervention.

**Common wrong intuition:** A before-after difference alone cannot separate the intervention from background change.

**Produce:** design diagram, balance or trend checks and bounded claim.

<details>
<summary>Optional formalism lane</summary>

Define potential outcomes Y(1),Y(0) and estimand. For DiD, state the parallel-trends assumption and test pre-trend plausibility without treating the test as proof.

</details>

---

## Module 40: Bayesian primer

**After this note, you can show how prior information and observed data change a posterior belief.**

### Start with the artefact

Start with a prior predictive distribution and a likelihood for an observable outcome. Ask whether the prior generates plausible values before updating.

### Main lane: plain language

Bayesian inference updates prior beliefs using observed data. The result depends on both the data model and prior.

**Common wrong intuition:** A posterior probability is not prior-free, and a narrow posterior does not rescue a misspecified likelihood.

**Produce:** prior predictive plot, posterior summary and sensitivity check.

<details>
<summary>Optional formalism lane</summary>

p(theta|y) ∝ p(y|theta)p(theta). Check prior predictive fit, posterior convergence, posterior predictive fit and sensitivity to plausible priors.

</details>

---

## Cohort feedback and revision loop

No historical learner-question register was found in the course files reviewed. This is not the same as the synthetic community-feedback or course dataset files, which are not learner Q&A records.

After each cohort, capture de-identified questions by module and level. Count distinct learners asking the same conceptual question. If at least two learners in one cohort ask an equivalent question, add a short FAQ, worked counterexample or diagnostic prompt to the next version of the module note. Record the edit date, reason and section changed. Never add names, emails, grades or identifiable learner submissions to the public repository.
