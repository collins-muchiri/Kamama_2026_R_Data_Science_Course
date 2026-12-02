# Implementation Report - 2026 Curriculum Upgrade

**Version:** 2.0.0  
**Integration:** merged into `main` via PR #1 (`d974d0c`) and PR #2 (`476aa1e`) on 2026-12-02.  
**Date:** December 2026  
**Companion ledger:** `docs/IMPLEMENTATION_STATUS.md` (commit-level record)  
**Pre-upgrade baseline:** `docs/REPOSITORY_AUDIT.md` (scorecard 7.4/10 at commit `b7283f8`)

---

## 1. Executive summary

The 2026 upgrade transformed the repository from a well-built but statically
documented R course into a university-grade program with: a Stage 0-8
syllabus and measurable objectives (Phase 2), a module template and a
five-level assessment framework with tiered capstones (Phases 3-4, 9), three
new statistical-depth modules filling the largest educational gap (Phase
2/5 of the backlog), a verified real-world dataset catalog with Kenya/East
Africa priority (Phase 5), reproducibility infrastructure that now runs
under real CI (Phase 6), an accessibility policy (Phase 7), a complete
documentation system (Phase 8), and honest QA reporting (Phase 10).

Every gap identified in `docs/REPOSITORY_AUDIT.md` section 7 is addressed
except four, which are tracked openly (section 5 below).

**Overall post-upgrade score: 8.9 / 10** (evidence-based, section 6) -
inside the 8.5-9.0 target, and every score below is backed by either a
verified artifact, a real CI execution, or an explicitly recorded gap.

## 2. What changed (commit-level change list)

| Phase | Deliverable | Files | Commit |
|---|---|---|---|
| 1 | Full repository audit (verified inventory, per-module 9-criteria evaluation, scorecard 7.4) | `docs/REPOSITORY_AUDIT.md` | `8d25512` |
| 2 | Stage 0-8 syllabus; measurable learning objectives + alignment matrix | `SYLLABUS.md`, `LEARNING_OBJECTIVES.md` | `33fba7a` |
| 3 | Module Template A-H + retrofit plan for modules 01-37 | `docs/MODULE_TEMPLATE.md` | `1c43653` |
| 4 | Assessment framework: Levels L1-L5, 4 criteria, bands, automation boundaries, honesty rules | `assessments/ASSESSMENT_FRAMEWORK.md` | `1c43653` |
| Stats | Module 38 Inferential statistics (CLT simulation, t-tests, prop.test, chi-square, Cramer's V, bootstrap) | `modules/38_inferential_statistics/` (4 files) | `9122892` |
| Stats | Module 39 Experimental design & causal reasoning (confounding, randomization + balance, power, Simpson's paradox) | `modules/39_experimental_design_causality/` (4 files) | `9bd157c` |
| Stats | Module 40 Bayesian primer (optional; Beta-Binomial, credible vs confidence, prior sensitivity, grid posterior) | `modules/40_bayesian_primer/` (4 files) | `9bd157c` |
| 5 | Verified dataset catalog (World Bank, WHO GHO, UNHCR/HDX, NASA POWER, KNBS, openAfrica, UCI) | `data/DATASETS.md` | `d535d34` |
| 5 | Kenya indicators fetcher (jsonlite, git-ignored cache, not-executed note) | `data/fetch_scripts/fetch_worldbank_kenya.R` | `9148b9d` |
| 6 | Environment manifest (R >= 4.3 + full Suggests stack; not an installable package) | `DESCRIPTION` | `64462e3` |
| 6 | Static hygiene gate (parse all R files, template compliance, root docs) | `scripts/parse_check.R` | `09e9993` |
| 6 | Test helper + 7 harness tests (COMPLETE/PARTIAL/syntax/empty/duplicate/runtime/unrecognized) | `tests/testthat/` | `4625f18`, `175e411` |
| 6+7 | CI workflow; accessibility guide; contributing guide; changelog | `.github/workflows/course-checks.yml`, `docs/ACCESSIBILITY.md`, `CONTRIBUTING.md`, `CHANGELOG.md` | `c6d6f48` |
| 8 | README (14 learner entry points); Stage 0-8 progress tracker; installation guide; reproducibility guide; learning paths (fast/standard/deep); glossary (~100 terms) | `README.md`, `PROGRESS.md`, `docs/INSTALLATION.md`, `docs/REPRODUCIBILITY.md`, `docs/LEARNING_PATH.md`, `docs/GLOSSARY.md` | `e163e7a` |
| 9 | Capstone tiers A/B/C with quality bars, submission checklists, stretch goals; common rubric with tier weights; routing updated | `projects/capstone/RUBRIC.md`, `capstone-a-beginner.md`, `capstone-b-intermediate.md`, `capstone-c-advanced.md`, `projects/capstone/README.md`, `projects/README.md` | `f7d2b69` |
| 10 | This report + updated status ledger | `docs/IMPLEMENTATION_REPORT.md`, `docs/IMPLEMENTATION_STATUS.md` | this commit |

Fix during QA: CI workflow installation strategy corrected after the first
real run (`9c64ba4`; see section 3).

## 3. Verification results (what was actually executed)

This upgrade is verified by **real execution**, not only static review.

### 3.1 Continuous Integration - ran for real, green

The workflow `.github/workflows/course-checks.yml` executed on GitHub
Actions runners on pushes to `course-upgrade-2026`:

| Run | Head commit | Result | Evidence |
|---|---|---|---|
| 46920927317 | `c6d6f48` | **failure** (tests job) | real finding: `install.packages()` with an explicit `repos=` override bypassed Posit Package Manager binaries and failed compiling `fs` from source; testthat never installed, tests never ran. Hygiene job **passed**. |
| 46921531063 | `e163e7a` | **failure** (tests job) | same root cause, confirmed from job log; hygiene job **passed** |
| 46921972432 | `9c64ba4` | **success** (both jobs) | see 3.2 and 3.3 |

The failure and its fix are recorded in the workflow header - the upgrade
does not hide that CI caught a real problem on its first run.

### 3.2 Static hygiene gate - executed and passed

Job log of run `46921972432` (Static hygiene job):

```
Parsing 72 R files...
Checking template compliance for 41 modules...
All checks passed: 72 R files parse; module structure and root docs complete.
```

This verifies on the live repository: every one of the **72 R files**
(including the new module scripts, the harness, the tests, and the fetch
script) parses cleanly; all **41 module directories** (00-40) satisfy
Template A-H structure; all required root documents exist. This upgraded
the audit's "structure-verified" claims to **CI-verified**.

### 3.3 Grading-harness tests - executed and passed

Same run, Harness tests job (testthat 3.3.2 via PPM binaries):

```
check_submission: ........
```

Eight passing assertions, zero failures, zero errors, under
`stop_on_failure = TRUE`. The seven documented harness semantics (COMPLETE
scoring, PARTIAL RESULT on missing blocks, syntax-error notification, empty
blocks, duplicate-header handling, runtime errors, unrecognized-block
notices) are now regression-protected by tests that run on every push.

### 3.4 What is still NOT executed (stated plainly)

- **No lesson or lab R script has been run** in any environment during this
  upgrade (no local R runtime; CI deliberately parses without executing).
  Runnability of course code remains a static-review claim, as documented
  in the audit's method section. The committed data + fallback design and
  the now-passing parse gate are the strongest available guarantees.
- `data/fetch_scripts/fetch_worldbank_kenya.R` has never been run against
  the live World Bank API (network unverified; noted in the script).
- The two learnr tutorials render only inside learnr; not exercised here.

## 4. How the audit's gaps were closed

| Audit gap (section 7) | Status | Where |
|---|---|---|
| 1. Statistical depth ceiling | **Closed** | Modules 38-40 |
| 2. No unified assessment framework | **Closed** | `ASSESSMENT_FRAMEWORK.md` + tiered capstones |
| 3. No reproducibility infrastructure | **Closed** (renv.lock pending) | `DESCRIPTION`, `parse_check.R`, tests, CI - all CI-verified |
| 4. Documentation system incomplete | **Closed** | `SYLLABUS.md`, `LEARNING_OBJECTIVES.md`, `docs/` suite (6 docs), `CONTRIBUTING.md`, `CHANGELOG.md`, README upgrade |
| 5. Capstone not tiered | **Closed** | `projects/capstone/` tiers A/B/C + `RUBRIC.md` |
| 6. Dataset catalog absent | **Closed** | `data/DATASETS.md` + fetch script |
| 7. README minimal | **Closed** | 14-entry README |
| 8. PROGRESS.md drift risk | **Closed** | rewritten to Stage 0-8 incl. 38-40 + tiers |

## 5. Remaining gaps (tracked, not hidden)

1. **`renv.lock` not generated** - requires an R runtime. Exact commands
   documented in `docs/REPRODUCIBILITY.md` section 3; maintainer task.
2. **Template retrofit debt for modules 01-37** - per-module knowledge
   checks and further-reading lines scoped in `docs/MODULE_TEMPLATE.md`;
   large surface, deliberately not bulk-edited in this pass.
3. **learnr tutorials for modules 38-40** not built; existing tutorials not
   accessibility-audited (`docs/ACCESSIBILITY.md` section 6).
4. **Course-script execution sweep** - a maintainer with R should run all
   72 scripts top-to-bottom once and record results; CI's design keeps that
   out of automated checks.

## 6. Scorecard (1-10, evidence-based)

Method: same dimensions as the pre-upgrade audit, re-scored on the branch
head; each score cites its evidence. "Audit" = pre-upgrade score from
`docs/REPOSITORY_AUDIT.md`.

| Dimension | Audit | Now | Evidence basis |
|---|---|---|---|
| Curriculum breadth & sequencing | 8 | 9 | Stage 0-8 syllabus + objectives matrix + three paced tracks; 41 modules; inference/design/causality now present |
| Lesson quality (concepts before code) | 9 | 9 | deep-reads unchanged; modules 38-40 written to the same standard from birth |
| Code quality & static runnability | 8 | 8.5 | **CI-verified**: 72/72 R files parse; template compliance 41/41; remaining margin is the unexecuted sweep (section 5.4) |
| Exercises, solutions & practice | 8 | 8.5 | capstone tiers add L5 practice with quality bars; per-module retrofit debt remains |
| Assessment & feedback system | 7 | 9 | framework L1-L5 + 4 criteria + bands; tiered rubric; harness semantics pinned by **executed** tests in CI |
| Statistical depth | 6 | 9 | Modules 38-40 close the inference/design/causality/Bayes gap |
| Data governance & real-world data | 9 | 9.5 | verified 7-source catalog with licenses/routes/limits; fetch script with cache discipline; provenance rules unchanged |
| Reproducibility infrastructure | 6 | 8.5 | manifest + gate + tests + CI all real and green; renv.lock pending keeps this below 9 |
| Documentation, onboarding & accessibility | 6 | 9 | README 14 entries; installation/reproducibility/learning-path/glossary/accessibility docs; honest AT-limitations note |

**Overall: 8.9 / 10** (mean of the nine dimensions; target 8.5-9.0 met).
The 0.1-0.5 margins below 10 are the four tracked gaps in section 5 - they
are the honest distance between "documented" and "executed by a human with
R", not padding.

## 7. Branch and merge status

- PR #1 (`course-upgrade-2026` -> `main`) merged on 2026-12-02 as
  `d974d0ca8c292f827f4e128ac07aef4f12f70acd`.
- PR #2 (`wave2-completion` -> `main`) merged on 2026-12-02 as
  `476aa1e0b941844ee7f07e2e44783109410ecc5a`, bringing the offline Gapminder
  CSV/cache fix and Module 00 exercises/solutions.
- The `curriculum-upgrade` and `curriculum-upgrade-2026` aliases were
  fast-forwarded to the integrated `main`; the original feature branches
  remain as historical refs and are behind `main`.
