# Kamama_2026_R_Data_Science_Course

> **Interactive course website:** [Launch the R Data Science Course](https://collins-muchiri.github.io/Kamama_2026_R_Data_Science_Course/)

**Version 2.0** - a comprehensive, self-contained, open-source R data science course: from zero R to a portfolio-grade capstone through a staged, self-paced pathway,
with hands-on labs, a five-level assessment framework, tiered capstones,
real-world Kenya/East-Africa datasets, and full reproducibility
infrastructure. Everything lives in this repository; no paid platforms or
external LMS are required - only R, RStudio, and Git.

---

## Decision-first module notes

Use the [41 one-page decision-first notes](docs/DECISION_FIRST_NOTES.md) before reading each module lesson. They start with a course artefact, explain the practical decision in plain language, name a common wrong intuition and offer an optional formalism lane. Repeated cohort questions are recorded through the feedback process at the end of the notes.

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
| 0 | Onboarding and environment setup | 00, 01 | 1-2 | Module 00 checklist |
| 1 | R programming foundations | 02-11 | 3-8 | quiz-phase-1, challenge-01, mini-project-1 |
| 2 | Data acquisition and cleaning | 12-15 | 9-11 | labs 04-05, quiz-phase-2 part 1 |
| 3 | Exploratory analysis and visualization | 16-18 | 12-13 | lab-06, quiz-phase-2 part 2 |
| 4 | Probability and statistical foundations | 19, 20, 38 | 14-15 | quiz-phase-2 part 3 |
| 5 | Statistical modeling | 21, 39, 40* | 16-17 | lab-07, quiz-phase-2 part 4 |
| 6 | Machine learning | 23-28 | 18-22 | lab-08, challenge-03, quiz-phase-3 |
| 7 | Automation and reproducible research | 22, 29-34 | 23-26 | lab-09, mini-project-3 |
| 8 | Capstone | 35-37 + tier brief | 27-32 | capstone repository |

\* Module 40 (Bayesian primer) is optional deep-track work.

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


See the [workload calculation and week-by-week plan](docs/LEARNING_PATH.md). The 41 module estimates sum to 146-224 hours; separate lab, assessment, and capstone time is not fully measured.

| Track | Weeks | Weekly hours | Scope |
|---|---|---|---|
| Fast | 16 | 12-15 | Experienced learners; required modules and a bounded capstone |
| Standard | 32 | 8-10 | Recommended pathway; required modules, labs, checkpoints and capstone |
| Deep | 40-44 | 6-8 | Required and optional content, both portfolio projects, Tier C capstone |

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
  `data/README.md`.

## 11. Projects and capstone tiers

- **Mini-projects** (one per phase) and **two portfolio projects** (urban
  traffic analysis; climate impact assessment with SPI drought indexing):
  `projects/`.
- **Capstone (Weeks 27-32 in the Standard plan)** - choose your tier in `projects/capstone/`:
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


---

## Learner pathways, assessment and support

- **[Learning experience standard](docs/LEARNING_EXPERIENCE_STANDARD.md):** required module sequence, assessment evidence and validation levels.
- **[Module knowledge checks 00-40](assessments/quizzes/module-checks-00-40.md):** formative prompts for every module, with a separate [expected-response guide](assessments/answers/module-checks-00-40-key.md).
- **[Accessibility](docs/ACCESSIBILITY.md):** inclusive content, offline alternatives and manual review requirements.
- **[Learner pilot protocol](docs/LEARNER_PILOT.md):** proposed learner testing, evidence collection and release criteria.
- **[Learner support](SUPPORT.md):** how to ask reproducible questions and contribute peer feedback.
- **[Contributing](CONTRIBUTING.md):** contribution and evidence standards.

The required CI checks now include static parsing, grading-harness tests and module assessment coverage. They do not execute every lesson or project script and do not constitute a formal accessibility certification.

- **[Choose your Kamama course](docs/COURSE_ECOSYSTEM.md):** compare the three curricula and select an entry pathway.
- **[Portfolio evidence standard](docs/PORTFOLIO_EVIDENCE_STANDARD.md):** common expectations for provenance, implementation, reproducibility, evaluation and communication.
