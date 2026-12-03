# Reproducibility Guide

**Version:** 2.0 (2026 curriculum upgrade)  
**Related:** `DESCRIPTION`, `scripts/parse_check.R`, `tests/testthat/`,
`.github/workflows/course-checks.yml`, `data/README.md` (provenance rules),
`docs/INSTALLATION.md`

Reproducibility in this course is a set of small habits, not a toolchain.
This document collects them in one place: what the repository enforces,
what the course teaches, and what a learner's own project should copy.

---

## 1. What the repository enforces

| Mechanism | File | What it guarantees |
|---|---|---|
| Dependency manifest | `DESCRIPTION` | one auditable list of the teaching stack (R >= 4.3 + `Suggests:`). Explicitly *not* an installable package |
| Static hygiene gate | `scripts/parse_check.R` | every `.R` file parses; every module satisfies Template A-H structure; required root docs exist. Base R only, exits non-zero on failure |
| Grading-harness tests | `tests/testthat/` | the documented semantics of `assessments/interactive/check_submission.R` are pinned by 7 tests |
| Continuous integration | `.github/workflows/course-checks.yml` | hygiene gate + tests run on every push/PR. CI never executes course code and never fetches external data, so missing optional datasets cannot fail it |

Run the gate locally any time:

```bash
Rscript scripts/parse_check.R
```

## 2. Habits the course teaches (module by module)

- **Paths** (Modules 11, 22): relative paths via `here::here()`, never
  `setwd()`, never absolute paths. A script must run from the project root
  on any machine.
- **Fresh sessions** (Module 22): work Session > Restart R often; never
  restore `.RData` at startup; the script, not the memory, is the record.
- **Seeded randomness** (Modules 23, 26, 27): every simulation, resample or
  tune is preceded by `set.seed(...)` with the seed recorded in a comment.
- **Data provenance** (Module 14, `data/README.md`): every dataset documents
  source, license, dictionary, and known quirks; raw data is never modified
  in place - cleaning happens in code with a written cleaning log.
- **Fetching** (Module 31, `data/fetch_scripts/`): downloads cache to a
  git-ignored folder; raw fetched files are never committed.
- **Reporting** (Modules 22, 30, 34): R Markdown / Quarto documents render
  end-to-end from a fresh session; parameterized reports for repeats.

## 3. Environment pinning with renv

`renv` is listed in `DESCRIPTION` and the recommended way to pin exact
package versions for *your* capstone. Status honesty: **`renv.lock` is not
yet committed to this repository** - generating it requires an R runtime,
which the authoring environment lacked (tracked in
`docs/IMPLEMENTATION_STATUS.md`). The intended workflow, for maintainers and
learners alike:

```r
install.packages("renv")
renv::init(bare = TRUE)          # once per project: creates renv/ + .Rprofile
renv::install(c("tidyverse", "tidymodels", "here", "rmarkdown", "jsonlite"))
renv::snapshot()                 # writes renv.lock from the project library
# ... later, on another machine (R >= 4.3):
renv::restore()                  # reinstalls the exact recorded versions
```

Rules that accompany it:

- Commit `renv.lock`; never commit the `renv/` library itself (the
  `.gitignore` already excludes it).
- Re-snapshot after any deliberate package change; note the change in the
  commit message.
- When `renv.lock` lands in this repository, CI or a contributor may then
  add `renv::restore()` to setup - until then CI installs `testthat` alone
  (it needs nothing else).

## 3a. Container-based course environment

The repository now includes a Docker-based development environment:

- `Dockerfile` pins the R runtime to 4.3.3, within the course's declared R >= 4.3 requirement.
- The image reads the package names from `DESCRIPTION` rather than maintaining a second hand-written dependency list.
- `.devcontainer/devcontainer.json` allows VS Code to reopen the repository in that container.
- Exact R package versions are **not** pinned by this container. For an individually reproducible capstone, use `renv::snapshot()` and commit the resulting project-level `renv.lock`. A root `renv.lock` is still not present.

See [Container setup](CONTAINER_SETUP.md) for build, run and validation commands.

## 4. The fresh-session checklist (use it on your own projects)

- [ ] `git clone` into an empty folder; open as an RStudio project.
- [ ] `renv::restore()` (or: install the packages listed in the README).
- [ ] Run every script top-to-bottom, in the documented order - no
      interactive fixing.
- [ ] Every figure/number in the report regenerates from those runs.
- [ ] No absolute paths (`grep -R "/Users/\|C:/" scripts/` finds none).
- [ ] Every random step has a recorded seed.
- [ ] Data provenance (source + license) stated in the README.

## 5. What CI can and cannot verify

**Can:** parse success, template compliance, required documents, harness
test semantics.

**Cannot (yet):** executing the course's statistical scripts end-to-end
(deliberate: CI stays deterministic and network-free), judging the honesty
of an analysis, or validating rendered reports. Those remain review and
self-assessment duties, as stated in
`assessments/ASSESSMENT_FRAMEWORK.md` ("Automated checking").

## 6. Where this fits the assessment framework

Reproducibility is one of the four scoring criteria (20% weight) at every
level, and the capstone rubric makes a top-to-bottom fresh-session run an
explicit submission item (`projects/capstone/RUBRIC.md`).
