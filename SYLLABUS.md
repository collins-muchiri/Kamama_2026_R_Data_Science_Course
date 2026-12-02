# Kamama 2026 R Data Science Course - Syllabus

**Version:** 2.0 (2026 curriculum upgrade)  
**Duration:** 16 weeks at 8-10 hours/week (approximately 128-160 guided hours)  
**Audience:** absolute beginners through working professionals; three pacing tracks (see `docs/LEARNING_PATH.md`)  
**Prerequisites:** none beyond curiosity; no prior programming or statistics assumed  
**License:** MIT (see `LICENSE`)

---

## How to read this syllabus

The course is organized into **nine stages (0-8)**. Module directory numbers reflect authoring order; the **learning order is the stage order below**. A module's own README always states its prerequisites and estimated time, and every module follows the same learner sequence: read the lesson, run the companion script, do the guided exercises, do the independent exercises, take the knowledge check, compare with solutions, then optionally use the free video and practical extension.

Every module has an optional [free YouTube walkthrough and practical build task](resources/youtube-practice-pathway.md). Use the video to reinforce the topic, then complete the build task and save the resulting code/output. The written lesson, module exercises and formal assessments remain the required curriculum.

| Stage | Title | Modules (learning order) | Weeks | Summative checkpoint |
|---|---|---|---|---|
| 0 | Onboarding and environment setup | 00, 01 | Week 0-1 | Module 00 checklist + quiz-phase-1 Q1-2 |
| 1 | R programming foundations | 02, 03, 04, 05, 06, 07, 08, 09, 10, 11 | Weeks 1-3 | quiz-phase-1, challenge-01, mini-project-1 |
| 2 | Data acquisition and cleaning | 12, 13, 14, 15 | Weeks 4-5 | quiz-phase-2 (part 1), lab-04, lab-05 |
| 3 | Exploratory analysis and visualization | 16, 17, 18 | Week 6 | quiz-phase-2 (part 2), lab-06 |
| 4 | Probability and statistical foundations | 19, 20, 38 (new) | Week 7 | quiz-phase-2 (part 3) |
| 5 | Statistical modeling | 21, 39 (new), 40 (optional) | Week 8 | quiz-phase-2 (part 4), lab-07 |
| 6 | Machine learning | 23, 24, 25, 26, 27, 28 | Weeks 9-11 | quiz-phase-3, lab-08, challenge-03 |
| 7 | Automation and reproducible research | 22, 29, 30, 31, 32, 33, 34 | Weeks 12-13 | quiz-phase-3 (part 2), lab-09, mini-project-3 |
| 8 | Capstone | 35, 36, 37 + tiered brief | Weeks 14-16 | capstone (tier A/B/C) |

**Note on module 22** (reproducible workflows): the directory numbering places it mid-course, but Stage 7 is its natural home. Learners on the standard track may read it at the end of Week 8 (immediately after Stage 5) so that Stage 6 project work already uses R Markdown; Stage 7 then deepens it with parameterized reporting (30) and Git (33).

---

## Stage details

### Stage 0 - Onboarding and environment setup (Weeks 0-1)

**Modules:** 00 (orientation, 2 h), 01 (R/RStudio ecosystem, 3 h)

**Learning goals:**
- Install R 4.3+, RStudio Desktop, and Git; open the course as an RStudio project.
- Explain what R and RStudio each do, and where packages, working directories, and scripts live.
- Establish the course workflow habit: read, run, exercise, check, record.

**Evidence of completion:** Module 00 checklist all ticked; `sessionInfo()` captured in the learner's notes; quiz-phase-1 questions 1-2 correct.

### Stage 1 - R programming foundations (Weeks 1-3)

**Modules:** 02 syntax and types, 03 vectors and vectorization, 04 strings, 05 factors, 06 dates and times, 07 conditionals, 08 loops and iteration, 09 writing functions, 10 debugging and error handling, 11 files and paths

**Learning goals:**
- Write idiomatic base-R: atomic vectors, coercion, subsetting, and the `apply` family.
- Parse and format dates and text with confidence; choose factors deliberately.
- Write, test, and debug multi-function scripts; handle errors gracefully; manage paths portably.

**Evidence:** quiz-phase-1; challenge-01 (fix the import); mini-project-1 (multi-function script); Milestone 1.

### Stage 2 - Data acquisition and cleaning (Weeks 4-5)

**Modules:** 12 importing (CSV/Excel/JSON), 13 exporting, 14 cleaning, 15 reshaping and joins

**Learning goals:**
- Import every common tabular format into tidy tibbles with correct types.
- Diagnose and repair real-data pathologies: duplicates, silent coercion, mixed-type columns, skip-logic blanks.
- Reshape between wide and long, and join tables safely with explicit key checks.

**Evidence:** labs 04 and 05 (the Binti Rising survey); quiz-phase-2 part 1; dataset audit habit established.

### Stage 3 - Exploratory analysis and visualization (Week 6)

**Modules:** 16 EDA, 17 ggplot2 fundamentals, 18 ggplot2 customization

**Learning goals:**
- Run a disciplined EDA loop: audit, univariate, bivariate, missingness, outliers.
- Build layered, honest graphics with ggplot2; customize for publication quality.
- Write an EDA report in R Markdown that a non-technical reader can follow.

**Evidence:** lab-06; quiz-phase-2 part 2; Milestone 2 (end-to-end EDA report).

### Stage 4 - Probability and statistical foundations (Week 7)

**Modules:** 19 descriptive statistics and distributions, 20 correlation, **38 inferential statistics (new)**

**Learning goals:**
- Summarize distributions numerically and visually; choose statistics robust to skew and outliers.
- Quantify association with Pearson/Spearman correlation and interpret effect sizes, not just p-values.
- **NEW:** explain sampling distributions and the Central Limit Theorem by simulation; run t-tests, proportion tests, and chi-square tests; compute and interpret confidence intervals and effect sizes; bootstrap when assumptions fail.

**Evidence:** quiz-phase-2 part 3; Module 38 knowledge check; simulation exercises in `38_inference.R`.

### Stage 5 - Statistical modeling (Week 8)

**Modules:** 21 linear regression, **39 experimental design and causality (new)**, **40 Bayesian inference primer (optional deep track)**

**Learning goals:**
- Fit, interpret, and diagnose OLS regression (linearity, residual structure, multicollinearity, influential points).
- **NEW:** design a simple experiment (randomization, power intuition) and reason about confounding, DAGs, and Simpson's paradox; interpret an A/B test as an experiment.
- **Optional:** update prior beliefs with the Beta-Binomial model; contrast Bayesian credible intervals with frequentist CIs.

**Evidence:** lab-07 (model life expectancy); quiz-phase-2 part 4; Module 39 knowledge check.

### Stage 6 - Machine learning (Weeks 9-11)

**Modules:** 23 tidymodels fundamentals, 24 classification, 25 clustering, 26 prediction and time series, 27 evaluation and validation, 28 interpretability

**Learning goals:**
- Build leakage-safe tidymodels workflows (split, recipe, fit, augment, metrics).
- Train and tune classifiers; evaluate with confusion matrices, precision/recall/F1, ROC-AUC.
- Cluster unsupervised; forecast with honest time-series splits; explain models; never trust a single metric.

**Evidence:** lab-08; quiz-phase-3; challenge-03 (model comparison); Milestone 3.

### Stage 7 - Automation and reproducible research (Weeks 12-13)

**Modules:** 22 reproducible workflows, 29 automation and purrr, 30 automated reporting, 31 APIs, 32 databases and SQL, 33 Git and GitHub, 34 Shiny and Quarto deployment

**Learning goals:**
- Package analysis into reproducible pipelines: `here()`, seeded randomness, dependency manifests.
- Automate multi-file workflows with purrr; render parameterized reports; fetch data from APIs and databases.
- Use Git/GitHub professionally; publish Quarto/Shiny outputs.

**Evidence:** lab-09 (automated county reports); mini-project-3 (automated pipeline); quiz-phase-3 part 2.

### Stage 8 - Capstone (Weeks 14-16)

**Modules:** 35 scoping, 36 analysis, 37 portfolio publishing - executed against one of the three tiered briefs in `projects/capstone/`:

- **Tier A - Beginner EDA:** a complete, honest exploratory analysis of one public dataset.
- **Tier B - Statistical investigation:** question-driven analysis with inference, a regression model with diagnostics, and causal-reasoning discussion.
- **Tier C - End-to-end predictive modeling:** full tidymodels pipeline with resampling, tuning, evaluation, and interpretability, published as a portfolio-grade repository.

**Evidence:** capstone repository + Milestone 4.

---

## Workload and pacing

| Track | Weeks | Weekly hours | Modules |
|---|---|---|---|
| Fast | 10 | 12-15 | Required modules only, mini-projects every other phase |
| Standard | 16 | 8-10 | All required + labs |
| Deep | 20-22 | 6-8 | All modules + optional sections + both portfolio projects + tier C capstone |

See `docs/LEARNING_PATH.md` for the track-by-track schedule.

---

## Academic honesty and AI use

- Solutions exist for self-assessment, not substitution. Attempt every exercise before opening a solution.
- AI assistants may explain errors and concepts; code you submit as your own work must be typed and understood by you. The capstone requires a written AI-use disclosure.
- Capstone findings must be **computed, not asserted**; every figure must trace to a script.

---

## Change log

- v2.0 (December 2026): restructured into Stages 0-8; added modules 38-40 (inferential statistics, experimental design/causality, Bayesian primer); tiered capstone briefs; assessment framework v2 with Levels 1-5.
- v1.0 (November 2026): original 38-module course.
