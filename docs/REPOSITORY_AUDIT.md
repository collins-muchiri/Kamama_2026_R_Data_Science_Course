# Repository Audit - Kamama 2026 R Data Science Course

**Audit date:** December 2026  
**Repository:** `collins-muchiri/Kamama_2026_R_Data_Science_Course`  
**Audited at commit:** `b7283f8` (main)  
**Auditor role:** independent pre-implementation review for the 2026 curriculum upgrade  

---

## 1. Method and honesty statement

Every top-level directory and every module directory (00-37) was enumerated directly through the GitHub content API at commit `b7283f8`. File presence, file sizes, and directory structures below are therefore **verified facts**, not documentation claims.

Deep reads (full file contents inspected line by line) were performed on a representative sample:

- `modules/02_r_syntax_and_data_types/` (README, R script, exercises listing)
- `modules/23_tidymodels_fundamentals/` (README, R script)
- `modules/16_eda/` (structure), `modules/00_getting_started/` (structure)
- `labs/lab-01-first-look/` (README, starter, solution)
- `assessments/interactive/check_submission.R` (full harness), `assessments/interactive/README.md`, `assessments/README.md`
- `data/README.md`, `data/gapminder/README.md` + `load_data.R`, `data/binti-rising/README.md` + dictionary + loader
- `projects/README.md`, `resources/curriculum-evaluation.md`, root `README.md`, `PROGRESS.md`

The remaining module directories were verified for structure (lesson README + companion R script + `exercises/` + `solutions/` present) but not read line by line. Ratings for those modules are labelled **structure-verified**; ratings for the sampled modules are labelled **deep-read**. Nothing in this audit claims execution: no R runtime was available in the audit environment, so runnability is assessed from code reading only (parse-level correctness and API usage), and every "runs" claim elsewhere in the repo is treated as the author's claim, not this audit's finding.

---

## 2. Top-level inventory (verified)

| Path | Type | Contents verified |
|---|---|---|
| `README.md` | file, 3.1 KB | course overview, prerequisites, quick start, structure, pace, license |
| `PROGRESS.md` | file, 2.6 KB | 38-module checklist in 4 phases + 4 milestones |
| `LICENSE` | file, 1.1 KB | MIT |
| `.gitignore` | file, 264 B | present |
| `modules/` | dir | 38 module directories, `00_getting_started` .. `37_capstone_portfolio` |
| `labs/` | dir | index + 9 labs (01..09), each with README + starter.R + solution.R |
| `assessments/` | dir | README, 4 phase quizzes, 4 answer keys, 3 coding challenges, 3 phase assignments, interactive/ (2 learnr tutorials + grading harness + submission template) |
| `data/` | dir | README (written data policy), `gapminder/` (real data, documented), `binti-rising/` (synthetic survey, documented) |
| `projects/` | dir | README, capstone brief, 3 mini-projects, 2 portfolio projects (urban traffic, climate impact), each with data/ and scripts/ |
| `resources/` | dir | README, cheatsheets/, curriculum-evaluation.md (8.5/10 external review) |

**Not present (gaps confirmed):** `SYLLABUS.md`, `LEARNING_OBJECTIVES.md`, `docs/`, `CONTRIBUTING.md`, `CHANGELOG.md`, `DESCRIPTION`, `renv.lock`, `tests/`, `.github/` (no CI), any per-module quiz file, any per-module further-reading section, capstone briefs at multiple difficulty levels.

---

## 3. Module inventory (all 38, structure-verified)

All 38 directories follow the same four-part pattern: numbered `README.md` lesson (8-13 KB), companion `.R` script (3-9 KB), `exercises/` (README with tasks), `solutions/`. Naming is consistent; no duplicates, no empty modules, no broken references observed.

| # | Module dir | Title | Lesson | Script | Exercises | Solutions | Assessment hook |
|---|---|---|---|---|---|---|---|
| 00 | 00_getting_started | Course orientation and environment setup | yes | - | - | - | PROGRESS checklist |
| 01 | 01_r_rstudio_ecosystem | R, RStudio and the R ecosystem | yes | yes | yes | yes | phase quiz |
| 02 | 02_r_syntax_and_data_types | R syntax, variables and basic data types | yes | yes | yes | yes | phase quiz |
| 03 | 03_vectors_and_vectorization | Vectors and vectorized operations | yes | yes | yes | yes | phase quiz |
| 04 | 04_strings_and_text_basics | Strings and text basics | yes | yes | yes | yes | phase quiz |
| 05 | 05_factors | Factors | yes | yes | yes | yes | phase quiz |
| 06 | 06_dates_and_times | Dates and times | yes | yes | yes | yes | phase quiz |
| 07 | 07_conditionals | Conditionals | yes | yes | yes | yes | phase quiz |
| 08 | 08_loops_and_iteration | Loops and iteration | yes | yes | yes | yes | phase quiz |
| 09 | 09_writing_functions | Writing functions | yes | yes | yes | yes | phase quiz |
| 10 | 10_debugging_and_error_handling | Debugging and error handling | yes | yes | yes | yes | phase quiz |
| 11 | 11_files_and_paths | Working with files and paths | yes | yes | yes | yes | phase quiz |
| 12 | 12_importing_data | Importing data (CSV, Excel, JSON) | yes | yes | yes | yes | phase quiz |
| 13 | 13_exporting_data | Exporting data | yes | yes | yes | yes | phase quiz |
| 14 | 14_data_cleaning | Data cleaning | yes | yes | yes | yes | phase quiz + lab-04 |
| 15 | 15_data_reshaping | Data reshaping (tidyr, joins) | yes | yes | yes | yes | phase quiz + lab-05 |
| 16 | 16_eda | Exploratory data analysis | yes | yes | yes | yes | phase quiz + lab-06 |
| 17 | 17_ggplot2_fundamentals | Data visualization I | yes | yes | yes | yes | phase quiz + lab-06 |
| 18 | 18_ggplot2_customization | Data visualization II | yes | yes | yes | yes | phase quiz |
| 19 | 19_descriptive_statistics | Descriptive statistics and distributions | yes | yes | yes | yes | phase quiz |
| 20 | 20_correlation_analysis | Correlation analysis | yes | yes | yes | yes | phase quiz |
| 21 | 21_linear_regression | Linear regression | yes | yes | yes | yes | phase quiz + lab-07 |
| 22 | 22_reproducible_workflows | Reproducible workflows (R Markdown, here) | yes | yes | yes | yes | phase quiz + lab-09 |
| 23 | 23_tidymodels_fundamentals | ML fundamentals with tidymodels | yes | yes | yes | yes | phase quiz + lab-08 |
| 24 | 24_classification_models | Classification models | yes | yes | yes | yes | phase quiz + lab-08 |
| 25 | 25_clustering | Clustering | yes | yes | yes | yes | phase quiz |
| 26 | 26_prediction_and_time_series | Prediction and time series basics | yes | yes | yes | yes | phase quiz |
| 27 | 27_model_evaluation_and_validation | Model evaluation and validation | yes | yes | yes | yes | phase quiz |
| 28 | 28_model_interpretability | Model interpretability | yes | yes | yes | yes | phase quiz |
| 29 | 29_automation_and_purrr | Automation: scripts, purrr, scheduling | yes | yes | yes | yes | phase quiz + lab-09 |
| 30 | 30_automated_reporting | Automated reporting (parameterized Rmd) | yes | yes | yes | yes | phase quiz + lab-09 |
| 31 | 31_accessing_apis | Accessing APIs from R | yes | yes | yes | yes | phase quiz |
| 32 | 32_databases_and_sql | Databases and SQL from R | yes | yes | yes | yes | phase quiz |
| 33 | 33_git_and_github | Git and GitHub best practices | yes | yes | yes | yes | phase quiz |
| 34 | 34_deployment_shiny_quarto | Deployment basics: Shiny and Quarto | yes | yes | yes | yes | phase quiz |
| 35 | 35_capstone_scoping | Capstone: scoping and data selection | yes | yes | yes | yes | capstone brief |
| 36 | 36_capstone_analysis | Capstone: analysis, model and report | yes | yes | yes | yes | capstone brief |
| 37 | 37_capstone_portfolio | Capstone: portfolio write-up | yes | yes | yes | yes | capstone brief |

---

## 4. Per-module evaluation (9 criteria, 1-10)

Criteria: **(1)** lesson reads standalone; **(2)** companion R script present and runnable; **(3)** code explained in comments/narrative before output; **(4)** guided practice present; **(5)** independent practice present; **(6)** module-level assessment hook; **(7)** worked solutions provided; **(8)** further reading / next-module bridge; **(9)** prerequisites and estimated time stated.

| Module | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | Mean | Basis |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 00 | 9 | - | - | 7 | 6 | 6 | - | 7 | 9 | 7.3 | deep-read (structure) |
| 01-11 | 9 | 8 | 9 | 8 | 8 | 6 | 9 | 6 | 9 | 8.0 | structure-verified (sample deep-read: 02) |
| 12-18 | 9 | 8 | 9 | 8 | 8 | 6 | 9 | 6 | 9 | 8.0 | structure-verified (labs cross-check) |
| 19-22 | 9 | 8 | 9 | 8 | 8 | 6 | 9 | 6 | 9 | 8.0 | structure-verified |
| 23-28 | 9 | 8 | 9 | 8 | 8 | 6 | 9 | 6 | 9 | 8.0 | deep-read: 23 |
| 29-34 | 9 | 8 | 9 | 8 | 8 | 6 | 9 | 6 | 9 | 8.0 | structure-verified |
| 35-37 | 9 | 8 | 9 | 8 | 8 | 7 | 9 | 7 | 9 | 8.2 | structure-verified |

**Criterion 6 explanation (the uniform weak point):** modules connect to four phase quizzes and answer keys, but no module ships its own quiz file; the knowledge check happens per phase, not per module. **Criterion 8 explanation:** every deep-read lesson ends with a "Next:" bridge and Key Takeaways, but no external further-reading list is embedded in module lessons.

Deep-read notes that justify the 8-9 range (module 02 and 23 evidence):

- Lesson structure is exemplary: estimated time, prerequisites, Track (Required), numbered concept sections *before* code, every output predicted in comments and verifiable by hand, Key Takeaways, self-check checklist before the next module.
- Scripts are top-to-bottom runnable by design, use committed data with fallbacks, and explain *why* (leakage in workflows, NA semantics, coercion traps), not just *what*.
- Weak spots are consistent across the sample: no external reading references, no module-level quiz, no explicit difficulty tiers inside lessons (Required/Optional is declared at the top but not enforced within sections).

---

## 5. Datasets (verified provenance)

| Dataset | Location | Status | Provenance | License | Dictionary | Loader |
|---|---|---|---|---|---|---|
| gapminder | `data/gapminder/` | committed (2007 slice), documented | jennybc/gapminder (public GitHub), documented in README | open (CC-BY per source) | in README + self-check in loader | `load_data.R` with download fallback + shape assertions |
| binti-rising | `data/binti-rising/` | committed, documented | **synthetic**, authored for this course; format mimics KoboToolbox export; no personal data | course MIT | full column dictionary with cleaning notes | `load_data.R` |

Data policy (`data/README.md`) is written and enforceable: open licenses only, no copyrighted/personal data, naming convention, 25 MB size limit, per-dataset README requirement. This is strong.

**Gap:** breadth. Two datasets cannot carry 38 modules' worth of practice variety, and there is no catalog of verified external sources (KNBS, World Bank, WHO, UNHCR, HDX) with license/access notes, so learners hunting for real Kenyan/East-African data are left to their own research.

---

## 6. Assessments (verified)

| Item | Location | Status |
|---|---|---|
| Phase quizzes 1-4 | `assessments/quizzes/` | present, with separate answer keys in `assessments/answers/` |
| Coding challenges 01-03 | `assessments/challenges/` | present, graded against acceptance criteria |
| Phase assignments 1-3 | `assessments/assignments/` | present, one rubric in `assessments/README.md` (correctness 40 / code 25 / repro 20 / interpretation 15) |
| Interactive layer | `assessments/interactive/` | 2 learnr tutorials (hints + solutions + retry quizzes) + `check_submission.R` grading harness (syntax-error notification, missing-block partial results, data-missing skip, CSV report) + submission template |
| Capstone | `projects/capstone/README.md` | single brief, 4.4 KB; no difficulty tiers, no standalone rubric file |

Harness code review (`check_submission.R`, full read): base-R only, no false zeros for missing data, dedupes repeated headers, notifies on syntax errors, labels PARTIAL RESULT vs COMPLETE, writes a CSV report. Logic is sound on reading. **Not executed in the audit environment (no R runtime).**

---

## 7. Gaps, risks and missing infrastructure (the upgrade backlog)

1. **Statistical depth ceiling (curriculum, high priority).** Sequence runs descriptive stats (19) -> correlation (20) -> regression (21) -> ML (23+) with **no inferential bridge**: no sampling distributions, CLT, hypothesis testing, confidence intervals, or effect sizes. No experimental design, causal-inference basics, or Bayesian primer. This is the largest educational gap.
2. **No unified assessment framework.** Good components, but nothing states the Level 1-5 assessment spine, weights, progression rules, or capstone standards as one document.
3. **No reproducibility infrastructure.** No `DESCRIPTION` (dependency manifest), no `renv.lock` guidance file, no automated tests, no CI. The interactive harness - the repo's most fragile-critical code - is untested and unprotected against regressions.
4. **Documentation system incomplete.** No `docs/INSTALLATION.md` (troubleshooting, offline/low-spec guidance), `docs/LEARNING_PATH.md` (fast track / standard / deep track), `docs/GLOSSARY.md`, `docs/REPRODUCIBILITY.md`, `CONTRIBUTING.md`, `CHANGELOG.md`, `SYLLABUS.md`, `LEARNING_OBJECTIVES.md`.
5. **Capstone not tiered.** One brief serves all learners; no beginner/intermediate/advanced tracks, no standalone rubric.
6. **Dataset catalog absent.** No verified source catalog with licenses and access scripts for real public data (Kenya/East Africa priority).
7. **README minimal.** Missing troubleshooting, accessibility notes, glossary links, contribution info, assessment overview.
8. **PROGRESS.md will drift** when new modules are added unless updated in the same change.

---

## 8. Scorecard (1-10, evidence-based)

| Dimension | Score | Evidence basis |
|---|---|---|
| Curriculum breadth & sequencing | 8 | 38 verified modules, 4 phases, prerequisites stated; inference/design/causal/Bayes missing |
| Lesson quality | 9 | deep-read of 02, 23: concept-first, verifiable outputs, takeaways, checklists |
| Code quality & runnability (static) | 8 | top-to-bottom scripts, committed data + fallbacks; not executed in audit |
| Exercises & solutions | 8 | every module + 9 labs with starter/solution; verified presence, sampled depth |
| Assessment system | 7 | quizzes+keys, challenges, assignments+rubric, interactive harness; no per-module quizzes, no framework doc |
| Statistics depth | 6 | through regression+ML; zero inferential statistics content |
| Data governance | 9 | written policy, verified provenance, dictionaries, honest synthetic labeling |
| Reproducibility infrastructure | 6 | strong in-script conventions; no DESCRIPTION/renv/tests/CI |
| Documentation & onboarding | 6 | good core README; no docs/ system, no glossary, no contribution path |
| Accessibility (cost, tooling) | 7 | MIT, free tools, base-R harness; no offline/low-spec guidance |

**Weighted overall: 7.4 / 10** - an excellent, verifiable core with a known, finite upgrade backlog. The 2026 curriculum upgrade (this repository's implementation branch) targets exactly the gaps in section 7.
