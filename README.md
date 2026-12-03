# Kamama_2026_R_Data_Science_Course

**Repository description:** A self-contained, open-source R data science course: from zero R to job-ready in 12–16 weeks, with hands-on labs, quizzes, and a portfolio capstone project.

[![Course checks](https://github.com/collins-muchiri/Kamama_2026_R_Data_Science_Course/actions/workflows/course-checks.yml/badge.svg)](https://github.com/collins-muchiri/Kamama_2026_R_Data_Science_Course/actions/workflows/course-checks.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![R 4.3+](https://img.shields.io/badge/R-%E2%89%A54.3.0-276DC3?logo=r)](docs/INSTALLATION.md)

**Version 2.0** - a university-grade, self-contained, open-source R data
science course: from zero R to a portfolio-grade capstone in 12-16 weeks,
with hands-on labs, a five-level assessment framework, tiered capstones,
real-world Kenya/East-Africa datasets, and full reproducibility
infrastructure. Everything lives in this repository; no paid platforms or
external LMS are required - only R, RStudio, and Git.

---

## Start here

**New learners:** begin with [Module 00 — Getting Started](modules/00_getting_started/README.md), then follow the [installation guide](docs/INSTALLATION.md) and [standard 16-week learning plan](docs/LEARNING_PATH.md). The [course walkthrough](docs/COURSE_WALKTHROUGH.md) shows the learning loop from first lesson to portfolio capstone.

For the complete stage map, assessments and pacing options, continue below or open [SYLLABUS.md](SYLLABUS.md).

## 1. What this course is

A complete, standalone curriculum for learning R and modern data science
with the tidyverse. Numbered lessons, runnable code examples, guided and
independent exercises with solutions, phase quizzes with separated answer
keys, a graded assessment framework, openly licensed datasets, and three
tiered capstone briefs - all organized so a self-directed learner (or an
instructor) can run the whole program from the repository alone.

## 2. Who it is for

- Absolute beginners with no prior programming or statistics background.
- Students and professionals in public health, monitoring & evaluation,
  economics, and development work who need to analyze real data.
- Learners in Kenya and East Africa: the datasets, examples, and portfolio
  projects are deliberately anchored in regional public data.
- Self-directed learners who want honest self-assessment rather than
  gamified feedback.

## 3. What you will be able to do

By the end of the course you can: write and debug multi-function R
programs; import, clean, and reshape messy real-world data; run disciplined
exploratory analysis and build publication-quality ggplot2 graphics;
quantify uncertainty with inferential statistics (t-tests, chi-square,
bootstrap, effect sizes); fit, diagnose, and honestly interpret regression
models; build leakage-safe machine-learning pipelines with tidymodels;
automate multi-file workflows and parameterized reports; and publish a
reproducible portfolio capstone to your own GitHub repository.

## 4. How the course is structured (Stages 0-8)

Module directory numbers reflect authoring order; the learning order is the
stage order below. Full detail in [`SYLLABUS.md`](SYLLABUS.md).

| Stage | Title | Modules | Weeks | Checkpoint |
|---|---|---|---|---|
| 0 | Onboarding and environment setup | 00, 01 | 0-1 | Module 00 checklist |
| 1 | R programming foundations | 02-11 | 1-3 | quiz-phase-1, challenge-01, mini-project-1 |
| 2 | Data acquisition and cleaning | 12-15 | 4-5 | lab-04, lab-05, quiz-phase-2 (pt 1) |
| 3 | Exploratory analysis and visualization | 16-18 | 6 | lab-06, quiz-phase-2 (pt 2) |
| 4 | Probability and statistical foundations | 19, 20, 38 | 7 | quiz-phase-2 (pt 3) |
| 5 | Statistical modeling | 21, 39, 40* | 8 | lab-07, quiz-phase-2 (pt 4) |
| 6 | Machine learning | 23-28 | 9-11 | lab-08, challenge-03, quiz-phase-3 |
| 7 | Automation and reproducible research | 22, 29-34 | 12-13 | lab-09, mini-project-3 |
| 8 | Capstone | 35-37 + tier brief | 14-16 | capstone repository |

\* Module 40 (Bayesian primer) is an optional deep track.

**Week-by-week plan:** [Open the Standard 16-week schedule](docs/LEARNING_PATH.md) for week-level module assignments and checkpoints. The Fast and Deep alternatives are documented on the same page.

New in v2.0: Module 38 (inferential statistics), Module 39 (experimental
design and causal reasoning), Module 40 (Bayesian primer) - all written to
the A-H module template (`docs/MODULE_TEMPLATE.md`).

## 5. Quick start

```bash
git clone https://github.com/collins-muchiri/Kamama_2026_R_Data_Science_Course.git
cd Kamama_2026_R_Data_Science_Course
```

1. Install the tools (`docs/INSTALLATION.md` covers every platform).
2. Open the folder in RStudio (File > Open Project).
3. Read `modules/00_getting_started/README.md` and follow its checklist.
4. Work through the stages in order; each module follows the same loop
   (section 7 below).
5. Track everything in `PROGRESS.md`; finish with a capstone tier
   (`projects/capstone/`).

## 6. Installation and requirements

- **Required:** R 4.3 or newer, RStudio Desktop (free), Git.
- **Optional:** Quarto (for publishing), a GitHub account (for the Git
  modules and your public capstone portfolio).
- Platform-specific steps, verification commands, and a troubleshooting
  table: **`docs/INSTALLATION.md`**.
- The full teaching package stack is listed in the `Suggests:` field of
  `DESCRIPTION`; install everything in one session with the command given
  there (useful when preparing to work offline).

## 7. How to use the course (the learner loop)

Every module follows the same sequence:

1. **Read the lesson** (`modules/NN_topic/README.md`) - concepts always
   come before code.
2. **Run the companion script** (`NN_topic.R`) - every output is stated in
   comments so you can verify what you see.
3. **Do the guided exercises** in `exercises/` - you may check
   `solutions/` immediately after each guided task.
4. **Do the independent exercises** - attempt fully before opening
   solutions.
5. **Take the knowledge check** (phase quizzes in `assessments/quizzes/`;
   answer keys are kept separately in `assessments/answers/` - closed-book
   first attempt).
6. **Watch and build (optional companion):** open the [free YouTube walkthrough and practical task](resources/youtube-practice-pathway.md) for the current module. Recreate the technique yourself and save the output as a small, reproducible artifact.
7. **Record progress** in `PROGRESS.md` and move to the next module.

## 8. Pacing tracks

| Track | Weeks | Weekly hours | Scope |
|---|---|---|---|
| Fast | 10 | 12-15 | Required modules; mini-projects every other phase |
| Standard | 16 | 8-10 | All required + labs |
| Deep | 20-22 | 6-8 | Everything incl. Optional/Advanced + both portfolio projects + Tier C capstone |

Week-by-week schedules and a "which track is right for me" guide:
**`docs/LEARNING_PATH.md`**.

## 9. Assessment and how you are graded

One spine, five levels, four criteria - full document:
**`assessments/ASSESSMENT_FRAMEWORK.md`**.

| Level | Name | Artifacts |
|---|---|---|
| L1 | Knowledge check | phase quizzes + separate answer keys |
| L2 | Programming exercise | module exercises/solutions; labs 01-03 |
| L3 | Analytical assignment | labs 04-09, challenges, phase assignments, mini-projects 1-2 |
| L4 | Applied project | mini-project-3, portfolio projects 1-2 |
| L5 | Capstone | tiered briefs A/B/C + rubric |

Every artifact is scored on: **correctness (40%), code quality (25%),
reproducibility (20%), interpretation (15%)**, with bands Exemplary /
Proficient / Developing / Needs work. Findings must be *computed, not
asserted*; the capstone requires a written AI-use disclosure.

## 10. Datasets

- **In-repo (offline-ready):** `data/gapminder/` (real, CC-BY-style,
  1952-2007 country panel) and `data/binti-rising/` (synthetic
  KoboToolbox-style household survey for 5 real Kenyan counties - every
  value simulated, safe to share, never evidence about real households).
- **Verified external catalog:** World Bank API, WHO GHO, UNHCR/HDX, NASA
  POWER, KNBS, openAfrica, UCI ML Repository - licenses, access routes,
  limitations: **`data/DATASETS.md`**.
- Data rules (open licenses only, no personal data, naming, size limits):
  [`data/README.md`](data/README.md).

## Learning resources

Use the [syllabus](SYLLABUS.md) and [three-track learning plan](docs/LEARNING_PATH.md) to choose your pace. Then work through each module's written lesson, companion R script, guided and independent exercises, and knowledge check. The following materials provide optional reinforcement and reference support.

| Resource | What it provides |
|---|---|
| [Resource guide](resources/README.md) | Core R references, community guidance and the course's recommended way to troubleshoot |
| [Free YouTube + practical pathway](resources/youtube-practice-pathway.md) | A topic-matched video and a build task for every module 00–40 |
| [R cheatsheets](resources/cheatsheets/) | Quick references for base R, dplyr, ggplot2 and tidyr |
| [Dataset catalogue](data/DATASETS.md) | In-repository and external datasets, access routes, licences and limitations |
| [Assessment framework](assessments/ASSESSMENT_FRAMEWORK.md) | Knowledge checks, practical exercises, project and capstone scoring criteria |
| [Accessibility and learner support](docs/ACCESSIBILITY.md) | Low-spec hardware, offline use, plain-language guidance and content layers |
| [Reproducibility guide](docs/REPRODUCIBILITY.md) | Project paths, seeds, dependency management and fresh-session checks |
| [Glossary](docs/GLOSSARY.md) | Definitions of course terminology |

### Official references

- **R language:** [R manuals](https://cran.r-project.org/manuals.html) and [CRAN](https://cran.r-project.org/).
- **Data science with R:** [R for Data Science (2e)](https://r4ds.hadley.nz/), [tidyverse](https://www.tidyverse.org/), [dplyr](https://dplyr.tidyverse.org/), [ggplot2](https://ggplot2.tidyverse.org/) and [tidymodels](https://www.tidymodels.org/).
- **Reporting and reproducibility:** [Quarto documentation](https://quarto.org/docs/) and [renv](https://rstudio.github.io/renv/).

Videos and external tutorials are optional supplements. The written lessons, course scripts, exercises, assessments and stated learning objectives remain the authoritative requirements. Re-run the code yourself, record your results and cite external datasets or material in your project.

## 11. Projects and capstone tiers

- **Mini-projects** (one per phase) and **two portfolio projects** (urban
  traffic analysis; climate impact assessment with SPI drought indexing):
  `projects/`.
- **Capstone (Weeks 14-16)** - choose your tier in `projects/capstone/`:
  - **Tier A - beginner EDA:** complete, honest exploratory analysis of one
    public dataset.
  - **Tier B - statistical investigation:** question-driven inference, a
    regression model with diagnostics, causal-reasoning discussion.
  - **Tier C - end-to-end predictive modeling:** full tidymodels pipeline
    with resampling, tuning, evaluation, interpretability.
- Common rubric: `projects/capstone/RUBRIC.md`.

## 12. Reproducibility and environment

- Dependency manifest: `DESCRIPTION` (documents the teaching environment).
- Hygiene gate: `Rscript scripts/parse_check.R` (parses every R file,
  checks module template compliance, verifies root docs).
- Tests: `tests/testthat/` cover the grading-harness semantics.
- CI: `.github/workflows/course-checks.yml` (runs on every push/PR; never
  executes course code; never fetches external data).
- Container-based setup: [Docker and VS Code Dev Containers](docs/CONTAINER_SETUP.md); runtime image and package install derive from the existing course manifest.
- Full practices (paths, seeds, renv, fresh-session checklist):
  **`docs/REPRODUCIBILITY.md`**.

## 13. Accessibility and learner experience

**`docs/ACCESSIBILITY.md`** covers: running the course on low-spec
hardware, working offline, plain-language policy and the glossary, the
Required/Optional/Advanced content layers, colorblind-safe figures, and the
honest status of assistive-technology support.

**Free video + practical pathway:** `resources/youtube-practice-pathway.md`
provides a topic-matched YouTube lesson and an applied build task for every
module from 00 to 40. Videos are optional supplements; the written lessons,
exercises and assessment criteria remain authoritative.

## Course demo

See the [short course walkthrough](docs/COURSE_WALKTHROUGH.md) for the learner route, the structure of a module and the evidence expected at each checkpoint.

## 14. Contributing, license, and support

- **Contributing:** `CONTRIBUTING.md` - contribution types, ground rules,
  PR workflow, style conventions.
- **Changes:** `CHANGELOG.md` (Keep a Changelog format).
- **Status ledger:** `docs/IMPLEMENTATION_STATUS.md` is the honest record of
  what is implemented and what remains; `docs/IMPLEMENTATION_REPORT.md`
  holds the final QA scorecard.
- **License:** MIT - covers code and written materials; third-party
  datasets keep their own documented licenses.
- **Issues:** open a GitHub issue with file path, expected vs actual, and
  your R version.

## Repository structure

```text
Kamama_2026_R_Data_Science_Course/
├── README.md            # this file - the 14 learner entry points
├── SYLLABUS.md          # Stage 0-8 curriculum with checkpoints
├── LEARNING_OBJECTIVES.md  # measurable objectives + alignment matrix
├── PROGRESS.md          # learner checklist (Stage 0-8 + capstone tiers)
├── CHANGELOG.md / CONTRIBUTING.md / LICENSE
├── DESCRIPTION          # environment manifest (not an installable package)
├── modules/             # 00-37 original + 38-40 new (Stage 4/5 depth)
├── labs/                # 9 labs with starter and solution code
├── assessments/         # quizzes, keys, challenges, assignments,
│                        # interactive tutorials + grading harness,
│                        # ASSESSMENT_FRAMEWORK.md
├── data/                # committed datasets + DATASETS.md catalog
│                        # + fetch_scripts/
├── projects/            # mini-projects, portfolio projects,
│                        # capstone tiers A/B/C + RUBRIC
├── resources/           # cheatsheets, YouTube/practice pathway, evaluation
├── docs/                # audit, template, learning path, installation,
│                        # reproducibility, glossary, accessibility,
│                        # implementation status + report
├── scripts/             # parse_check.R hygiene gate
└── tests/               # testthat suite for the grading harness
```
