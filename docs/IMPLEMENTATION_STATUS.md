# Implementation Status - 2026 Curriculum Upgrade

**Branch:** `course-upgrade-2026` (never merged to main without review)  
**Last updated:** December 2026  
**This file is the honest ledger of the upgrade.** Anything not listed as committed here is not done, whatever any other document may claim.

---

## 1. Committed on this branch (verified by GitHub API after each commit)

| Phase | Deliverable | Files | Commit |
|---|---|---|---|
| 1 | Full repository audit (verified inventory, per-module 9-criteria evaluation, gaps, scorecard 7.4/10) | `docs/REPOSITORY_AUDIT.md` | `8d25512` |
| 2 | Stage 0-8 syllabus (workload, checkpoints, pacing tracks, honesty policy) | `SYLLABUS.md` | `33fba7a` |
| 2 | Measurable learning objectives, course + stage + module levels, assessment alignment matrix | `LEARNING_OBJECTIVES.md` | `33fba7a` |
| 3 | Module Template A-H (the standard every module follows) + retrofit status | `docs/MODULE_TEMPLATE.md` | `1c43653` |
| 4 | Assessment Framework: Levels 1-5, four scoring criteria, bands, automated-checking boundaries, AI-use policy | `assessments/ASSESSMENT_FRAMEWORK.md` | `1c43653` |
| Stats gap | Module 38 - Inferential statistics (lesson + script + exercises + solutions; CLT simulation, t-tests, prop.test with deliberate column-ordering, chi-square, Cramer's V, bootstrap) | `modules/38_inferential_statistics/*` (4 files) | `9122892` |
| Stats gap | Module 39 - Experimental design and causal reasoning (confounding simulation, randomization + balance checks, A/B testing + power simulation, Simpson's paradox with the published kidney-stone data) | `modules/39_experimental_design_causality/*` (4 files) | `9bd157c` |
| Stats gap | Module 40 - Bayesian primer, optional deep track (Beta-Binomial conjugacy, credible vs confidence intervals, prior-sensitivity demonstrations, Normal-Normal, grid-posterior recipe) | `modules/40_bayesian_primer/*` (4 files) | `9bd157c` |

All three new modules follow Template A-H from birth: estimated time, prerequisites, measurable objectives, concepts-before-code, runnable companion script with expected outputs, guided + independent exercises, knowledge check with separated answer key, further reading, next-module bridge.

## 2. Prepared and ready to commit (blocked mid-session by a GitHub App permission error, 403 on write)

These files were fully drafted when the branch write started failing. Content is preserved in the working session and will be committed as soon as repository write access is restored:

- `data/DATASETS.md` - verified catalog of real public sources (World Bank API, WHO GHO, UNHCR/HDX, NASA POWER, KNBS, openAfrica, UCI ML Repo) with licenses, access routes, limitations; in-repo datasets documented; rules for adding sources.
- `data/fetch_scripts/fetch_worldbank_kenya.R` - jsonlite fetcher for 4 Kenya indicators, caches to a git-ignored folder, never commits raw downloads; carries an explicit not-executed-in-authoring-environment honesty note.
- `DESCRIPTION` - environment manifest (R >= 4.3, Suggests: tidyverse stack, here, rmarkdown, knitr, learnr, tidymodels, shiny, jsonlite, httr, DBI, RSQLite, renv, testthat); explicitly not an installable package.
- `scripts/parse_check.R` - base-R hygiene gate: parses every course .R file, checks module template compliance (README + exercises + solutions + objectives block), exits non-zero on failure.
- `tests/testthat/helper-check_submission.R` + `tests/testthat/test-check_submission.R` - 7 tests covering the documented harness semantics (COMPLETE scoring, PARTIAL RESULT on missing blocks, syntax-error notification, empty blocks, duplicate-header handling, runtime errors, unrecognized-block notices).
- `.github/workflows/course-checks.yml` - CI: parse-check + template compliance + testthat on push/PR (r-lib/actions/setup-r).

## 3. Remaining after access is restored

1. **Phase 7:** `docs/ACCESSIBILITY.md` (low-spec/offline guidance, plain-language policy, colorblind-safe figures).
2. **Phase 8:** README.md upgrade (14-section learner entry point), `docs/REPRODUCIBILITY.md`, `docs/INSTALLATION.md`, `docs/LEARNING_PATH.md` (fast/standard/deep tracks), `docs/GLOSSARY.md`, `CONTRIBUTING.md`, `CHANGELOG.md`, `PROGRESS.md` update (stages 0-8 + modules 38-40 + capstone tiers).
3. **Phase 9:** tiered capstone briefs `projects/capstone/capstone-a-beginner.md` / `capstone-b-intermediate.md` / `capstone-c-advanced.md` + `RUBRIC.md`; update `projects/README.md` pointer.
4. **Phase 10:** final `docs/IMPLEMENTATION_REPORT.md` with evidence-based 9-dimension scores and explicit unverified-items disclosure.
5. **PR:** open a pull request `course-upgrade-2026` -> `main` for human review; merging requires explicit authorization.

## 4. Verification honesty (read this before trusting any "done")

- **Executed:** only GitHub API reads/writes. **No R runtime exists in the authoring environment**, so no R script - existing or new - was executed there. All code claims rest on static review (parse-level correctness, standard API usage, committed data with fallbacks).
- **Not executed anywhere:** the testthat suite (written against the harness's actual source, reviewed line by line), the CI workflow (authored, never run), the World Bank fetcher (documented, network unverified).
- Every new R script states its assumptions at the top; the audit and this file distinguish *verified structure* from *verified execution* throughout.
- Retrofit debt (per-module knowledge checks and further-reading lines for modules 01-37, learnr tutorials for the new modules) is scoped in `docs/MODULE_TEMPLATE.md` and tracked here rather than silently dropped.

## 5. Main-branch safety

`main` was never written to. All work lives on `course-upgrade-2026`, with `curriculum-upgrade-2026` and `wave2-completion` untouched by this upgrade. Merge happens only through a reviewed PR after explicit authorization.
