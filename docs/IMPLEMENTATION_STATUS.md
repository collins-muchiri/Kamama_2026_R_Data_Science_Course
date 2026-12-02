# Implementation Status - 2026 Curriculum Upgrade

**Integration:** curriculum upgrade merged to `main` via PR #1 (merge SHA `d974d0c`); offline Gapminder and Module 00 completion merged via PR #2 (merge SHA `476aa1e`).  
**Last updated:** 2026-12-02, post-merge learning-resource update  
**This file is the honest ledger of the upgrade.** Anything not listed as
committed here is not done, whatever any other document may claim. Final
QA evidence: `docs/IMPLEMENTATION_REPORT.md`.

---

## 1. Integration ledger (original commits verified against GitHub)

| Phase | Deliverable | Files | Commit |
|---|---|---|---|
| 1 | Full repository audit (verified inventory, per-module 9-criteria evaluation, gaps, scorecard 7.4/10) | `docs/REPOSITORY_AUDIT.md` | `8d25512` |
| 2 | Stage 0-8 syllabus (workload, checkpoints, pacing tracks, honesty policy) | `SYLLABUS.md` | `33fba7a` |
| 2 | Measurable learning objectives, course + stage + module levels, assessment alignment matrix | `LEARNING_OBJECTIVES.md` | `33fba7a` |
| 3 | Module Template A-H (the standard every module follows) + retrofit status | `docs/MODULE_TEMPLATE.md` | `1c43653` |
| 4 | Assessment Framework: Levels L1-L5, four scoring criteria, bands, automated-checking boundaries, AI-use policy | `assessments/ASSESSMENT_FRAMEWORK.md` | `1c43653` |
| Stats gap | Module 38 - Inferential statistics (lesson + script + exercises + solutions; CLT simulation, t-tests, prop.test with deliberate column-ordering, chi-square, Cramer's V, bootstrap) | `modules/38_inferential_statistics/*` (4 files) | `9122892` |
| Stats gap | Module 39 - Experimental design and causal reasoning (confounding simulation, randomization + balance checks, A/B testing + power simulation, Simpson's paradox with the published kidney-stone data) | `modules/39_experimental_design_causality/*` (4 files) | `9bd157c` |
| Stats gap | Module 40 - Bayesian primer, optional deep track (Beta-Binomial conjugacy, credible vs confidence intervals, prior-sensitivity demonstrations, Normal-Normal, grid-posterior recipe) | `modules/40_bayesian_primer/*` (4 files) | `9bd157c` |
| Ledger v1 | First status ledger (Phases 1-4 + modules 38-40) | `docs/IMPLEMENTATION_STATUS.md` | `909130f` |
| 6 | Base-R hygiene gate (parse every R script, check module template compliance, verify root docs) | `scripts/parse_check.R` | `09e9993` |
| 5 | Verified dataset catalog (World Bank/WHO GHO/UNHCR/HDX/NASA POWER/KNBS/openAfrica/UCI with licenses, access routes, limitations) | `data/DATASETS.md` | `d535d34` |
| 5 | World Bank Kenya fetch script (jsonlite, git-ignored cache, honest not-executed note) | `data/fetch_scripts/fetch_worldbank_kenya.R` | `9148b9d` |
| 6 | DESCRIPTION environment manifest (not an installable package; documents the teaching stack) | `DESCRIPTION` | `64462e3` |
| 6 | Test helper isolating the grading harness (strips CLI guard, provides spec/fixture builders) | `tests/testthat/helper-check_submission.R` | `4625f18` |
| 6 | Test suite covering all documented harness semantics (COMPLETE, PARTIAL, syntax/empty/duplicate/runtime/unrecognized) | `tests/testthat/test-check_submission.R` | `175e411` |
| 6+7 | CI workflow + accessibility guide + contributing guide + changelog | `.github/workflows/course-checks.yml`, `docs/ACCESSIBILITY.md`, `CONTRIBUTING.md`, `CHANGELOG.md` | `c6d6f48` |
| 8 | Documentation system: README 14-entry upgrade, Stage 0-8 PROGRESS tracker, INSTALLATION, REPRODUCIBILITY (renv workflow, honest lockfile status), LEARNING_PATH (fast/standard/deep), GLOSSARY (~100 terms) | `README.md`, `PROGRESS.md`, `docs/INSTALLATION.md`, `docs/REPRODUCIBILITY.md`, `docs/LEARNING_PATH.md`, `docs/GLOSSARY.md` | `e163e7a` |
| 9 | Tiered capstones A/B/C + common rubric with tier weights; capstone + projects routing updated | `projects/capstone/RUBRIC.md`, `capstone-a-beginner.md`, `capstone-b-intermediate.md`, `capstone-c-advanced.md`, `projects/capstone/README.md`, `projects/README.md` | `f7d2b69` |
| QA fix | CI fix from real-execution finding: setup-r-dependencies (PPM binaries) replaces the repos=-overridden install | `.github/workflows/course-checks.yml` | `9c64ba4` |
| 10 | Final implementation report (evidence-based 9-dimension scorecard 8.9/10) + this ledger update | `docs/IMPLEMENTATION_REPORT.md`, `docs/IMPLEMENTATION_STATUS.md` | this commit |

## 2. Real-execution verification (this upgrade's strongest claims)

Recorded from GitHub Actions on branch `course-upgrade-2026`:

1. **CI ran for real, three times.** First two runs (commits `c6d6f48`,
   `e163e7a`): hygiene job PASSED, test job failed at package installation
   (explicit `repos=` override bypassed Posit Package Manager binaries;
   root cause and fix documented in the workflow header). Third run
   (commit `9c64ba4`, run ID 46921972432): **both jobs green**.
2. **Hygiene gate passed on the live repository:** 72 R files parse, 41
   modules template-compliant, required root docs present ("All checks
   passed: 72 R files parse; module structure and root docs complete.").
3. **Grading-harness tests passed:** `check_submission: ........` (all
   assertions green under `stop_on_failure = TRUE`, testthat 3.3.2).

## 3. Remaining after Phase 10 (tracked, not silently dropped)

1. **`renv.lock` generation** - needs an R runtime; exact commands in
   `docs/REPRODUCIBILITY.md` section 3; maintainer task.
2. **Template retrofit for modules 01-37** - per-module knowledge checks
   and further-reading lines, scoped in `docs/MODULE_TEMPLATE.md`.
3. **learnr tutorials for modules 38-40**; accessibility audit of the
   existing two tutorials (`docs/ACCESSIBILITY.md`).
4. **Human execution sweep of all 72 R scripts** - a maintainer with R
   runs each script top-to-bottom once and records results; deliberately
   outside CI's network-free design.

## 4. Verification honesty (read this before trusting any "done")

- **Executed for real:** GitHub API operations; the CI hygiene gate
  (parse_check.R) and the testthat suite on GitHub-hosted runners; local
  verification of token scopes and branch state.
- **Never executed:** any lesson/lab/module R script (no R runtime in the
  authoring environment; CI parses without running), the World Bank
  fetcher (network unverified), the learnr tutorials.
- The audit and this ledger distinguish *verified structure* (API
  enumeration + CI-verified parsing) from *verified execution* (CI-backed
  for infrastructure code) throughout; claims never exceed their basis.
- Retrofit debt (per-module knowledge checks and further-reading lines for
  modules 01-37, learnr tutorials for the new modules) is scoped in
  `docs/MODULE_TEMPLATE.md` and tracked in section 3 rather than silently
  dropped.

## 5. Main-branch safety

`main` is the source of truth and now contains both reviewed integrations:
PR #1 (`course-upgrade-2026` to `main`, merge commit `d974d0c`) and PR #2
(`wave2-completion` to `main`, merge commit `476aa1e`). The two curriculum
alias branches were fast-forwarded to `main` after those merges. The original
feature branches remain as historical refs and are behind `main`; they do
not contain unique changes that still need integrating.

## 6. Post-merge learning enhancement

A free YouTube companion pathway is now available at
`resources/youtube-practice-pathway.md`. It contains 41 module-specific
video walkthrough entries (modules 00-40), each paired with a practical
build task and a suggested learner artifact. Every module README links
directly to its matching section. Videos are optional supplements and are
not part of the grading requirements; learners can complete all assessed
outcomes from the repository's written lessons, scripts and exercises.
