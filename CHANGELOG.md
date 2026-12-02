# Changelog

All notable changes to the Kamama 2026 R Data Science Course.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versions follow semantic versioning at the course level.

## [Unreleased]

### Added
- Free YouTube companion pathway for all 41 modules (00-40), each with a
  practical task and a suggested learner artifact.
- Direct links from every module README to its corresponding video/task
  section; course navigation, learning path and module template updated.

## [2.0.0] - 2026-12

University-grade curriculum upgrade, merged into `main` through PR #1 on
2026-12-02. The offline Gapminder data loader and Module 00 exercise completion
were merged through PR #2 on the same date. The implementation ledger is
`docs/IMPLEMENTATION_STATUS.md`.

### Added
- **Audit (Phase 1):** `docs/REPOSITORY_AUDIT.md` - verified inventory of all
  38 original modules, labs, assessments, data, and projects; per-module
  9-criteria evaluation; gap analysis; scorecard 7.4/10 pre-upgrade.
- **Curriculum (Phase 2):** `SYLLABUS.md` - Stage 0-8 structure (onboarding;
  R foundations; data acquisition/cleaning; EDA and visualization;
  probability and statistics; statistical modeling; machine learning;
  automation and reproducibility; capstone), workload, checkpoints, pacing
  tracks, honesty policy. `LEARNING_OBJECTIVES.md` - measurable course,
  stage and module-level objectives with assessment alignment matrix.
- **Template (Phase 3):** `docs/MODULE_TEMPLATE.md` - the A-H standard
  (orientation; concepts before code; explained implementation; guided
  exercises; independent exercises; knowledge check; independent answers;
  further reading) plus retrofit plan for modules 01-37.
- **Assessment framework (Phase 4):** `assessments/ASSESSMENT_FRAMEWORK.md` -
  Levels L1-L5, four scoring criteria (correctness 40 / code quality 25 /
  reproducibility 20 / interpretation 15), grading bands, what automation
  can and cannot grade, academic honesty and AI-use policy.
- **Statistical depth (new modules, Template A-H):**
  - `modules/38_inferential_statistics/` - sampling distributions, Central
    Limit Theorem by simulation, t-tests, proportion tests (with deliberate
    column-ordering demonstration), chi-square, Cramer's V, bootstrap CIs.
  - `modules/39_experimental_design_causality/` - confounding simulation,
    randomization and balance checks, A/B testing with power simulation,
    Simpson's paradox (published kidney-stone data), DAGs as reasoning tools.
  - `modules/40_bayesian_primer/` - optional deep track: Beta-Binomial
    conjugacy, credible vs confidence intervals, prior sensitivity,
    Normal-Normal updating, grid-posterior recipe.
- **Data (Phase 5):** `data/DATASETS.md` - verified catalog of real public
  sources (World Bank API, WHO GHO OData, UNHCR + HDX, NASA POWER, KNBS,
  openAfrica, UCI ML Repository) with licenses, access routes, limitations,
  and course-stage fit; `data/fetch_scripts/fetch_worldbank_kenya.R` -
  jsonlite fetcher for four Kenya indicators, git-ignored cache, explicit
  not-executed-in-authoring note.
- **Reproducibility (Phase 6):** `DESCRIPTION` - environment manifest (not an
  installable package); `scripts/parse_check.R` - base-R hygiene gate
  (parse every R file, verify module template compliance and root docs);
  `tests/testthat/` - 7 tests covering the grading harness's documented
  semantics; `.github/workflows/course-checks.yml` - CI (static hygiene +
  harness tests; never executes course code; never fetches external data).
- **Accessibility (Phase 7):** `docs/ACCESSIBILITY.md` - low-spec device
  guidance, offline learning paths, plain-language policy, layered content,
  colorblind-safe figure guidance, assistive-technology status stated
  honestly.
- **Documentation (Phase 8):** upgraded `README.md` (14 learner entry
  points), `docs/INSTALLATION.md`, `docs/REPRODUCIBILITY.md`,
  `docs/LEARNING_PATH.md` (fast / standard / deep tracks),
  `docs/GLOSSARY.md`, `CONTRIBUTING.md`, this changelog, updated
  `PROGRESS.md` (Stage 0-8 checklist with modules 38-40 and capstone tiers).
- **Capstone tiers (Phase 9):** `projects/capstone/capstone-a-beginner.md`,
  `capstone-b-intermediate.md`, `capstone-c-advanced.md`,
  `projects/capstone/RUBRIC.md`; `projects/capstone/README.md` and
  `projects/README.md` updated to route learners to the tiers.
- **Reporting (Phase 10):** `docs/IMPLEMENTATION_REPORT.md` - evidence-based
  verification results, remaining gaps, 9-dimension post-upgrade scorecard.

### Known gaps at release (tracked, not hidden)
- `renv.lock` not yet generated (requires an R runtime; workflow documented
  in `docs/REPRODUCIBILITY.md`, tracked in `docs/IMPLEMENTATION_STATUS.md`).
- Retrofit debt: modules 01-37 predate Template A-H and lack per-module
  knowledge checks and further-reading lists (scoped in
  `docs/MODULE_TEMPLATE.md`).
- learnr tutorials for modules 38-40 not yet built; existing tutorials not
  accessibility-audited.
- No R script in this repository has been executed in the authoring
  environment (no R runtime available); runnability claims rest on static
  review. See `docs/REPOSITORY_AUDIT.md` section 1.

## [1.0.0] - 2026-11

### Added
- Original course: 38 numbered modules (00-37) across four phases; nine
  labs with starter/solution code; four phase quizzes with separate answer
  keys; three coding challenges; three phase assignments; two learnr-style
  interactive tutorials plus a base-R submission-grading harness;
  mini-projects and two portfolio projects (urban traffic analysis; climate
  impact assessment with SPI drought indexing); capstone brief;
  cheatsheets; the openly documented gapminder dataset and the clearly
  labeled synthetic binti-rising Kobo-style survey; MIT license.
