# Accessibility and Learner Experience

**Version:** 2.0 (2026 curriculum upgrade)  
**Owner:** docs/  
**Related:** `SYLLABUS.md` (pacing tracks), `docs/INSTALLATION.md`, `docs/GLOSSARY.md`, `assessments/ASSESSMENT_FRAMEWORK.md`

---

## Purpose

The course is designed to be completable by learners on modest hardware,
with limited or intermittent internet, and without prior statistical or
programming background. This document states what that means in practice,
what accommodations already exist, and what remains imperfect.

## 1. Low-specification and older devices

The full curriculum runs on the minimal, free stack: **R (>= 4.3), RStudio
Desktop, Git**. No container, cloud platform, or paid tool is required.

- All committed datasets are small (the largest in-repo file is a 33 KB CSV),
  so exercises run comfortably on machines with 4 GB of RAM.
- The ML modules deliberately use small grids and small data so tidymodels
  workflows fit-and-tune in minutes, not hours, on a basic laptop.
- Shiny deployment (Module 34) is marked Optional; every other module runs
  entirely in a local R session.
- Terminal-only option: every lesson separates *the code* (plain `.R` files
  runnable with `Rscript`) from *RStudio conveniences* (panes, plots pane).
  A learner without RStudio can still complete every module using the
  console, any text editor, and `quarto render` or `rmarkdown::render()` for
  reports.

## 2. Offline learning

- Every lesson, exercise, solution, quiz and answer key is plain Markdown -
  readable in any editor, no platform required.
- Both committed datasets (gapminder, binti-rising) ship in the repository;
  `load_data.R` scripts cache downloads locally, so once present they work
  without internet.
- Network-required content is isolated and marked: Module 31 (APIs), Module
  34 (publishing), the optional YouTube video pathway, and the fetch scripts
  under `data/fetch_scripts/`. Each states what needs connectivity and what
  works offline.
- YouTube videos are optional supplements, not prerequisites or graded
  requirements. Learners with limited connectivity can complete every
  outcome using the repository's plain-text lessons, local scripts, exercises
  and practical task descriptions in `resources/youtube-practice-pathway.md`.
- Package installation is a one-time step (`docs/INSTALLATION.md`); the
  `Suggests:` field of `DESCRIPTION` lists the full teaching stack so a
  learner can pre-install everything in a single session before going
  offline.

## 3. Plain language and terminology

- Every technical term is defined at first use in the lesson where it
  appears.
- `docs/GLOSSARY.md` collects the recurring vocabulary (R foundations,
  tidyverse, statistics, machine learning, reproducibility) with one-line
  plain-language definitions and the module that teaches each term.
- Interpretation requirements throughout the assessment framework are
  written to reward plain-language explanation, not jargon: a 10/10 answer
  is one a non-technical reader understands.
- Code comments explain decisions and expected output, not just syntax.

## 4. Layered content: beginner / intermediate / advanced

Every module labels content Required, Optional, or Advanced; `PROGRESS.md`
and `docs/LEARNING_PATH.md` map these to three pacing tracks:

| Layer | Meaning | Who can skip |
|---|---|---|
| Required | core objectives depend on it | no one |
| Optional | valuable practice, not load-bearing | learners pressed for time |
| Advanced | depth for its own sake (e.g., Module 40 Bayesian primer) | anyone |

The tiered capstone (A beginner EDA / B statistical investigation / C
end-to-end predictive modeling) is the same principle at the exit point:
choosing Tier A or B is a supported, respectable completion path, not a
fallback.

## 5. Figures and color vision

- ggplot2 lessons teach explicitly colorblind-safe defaults
  (`scale_color_viridis_d()`, `scale_fill_viridis_c()`), and Module 18
  explains why default categorical palettes can fail readers with
  color-vision deficiency.
- Course guidance: never encode meaning in color alone; pair color with
  shape, direct labels, or facets; check greyscale printing before
  publishing a report.

## 6. Screen readers and assistive technology

Known status, stated honestly:

- All course materials are Markdown with semantic headings, lists, tables
  and fenced code blocks - the formats assistive technologies handle best.
- The two learnr-style interactive tutorials in `assessments/interactive/`
  are R Markdown documents rendered by learnr; their accessibility has
  **not** been audited with a screen reader. The plain-Markdown path (read
  lesson, run script, do exercises, self-check against solutions) is the
  fully supported route and covers the same objectives.
- Figures in lessons are accompanied by their code and by verbal description
  of the expected pattern in the surrounding text, so a learner who cannot
  see the rendered plot still gets the finding from the lesson.

## 7. Learner experience details

- Every module opens with estimated time, prerequisites, and a Required/
  Optional/Advanced track line, so a learner can plan a session before
  starting it.
- Every module ends with Key Takeaways and a self-check checklist before the
  next module (the A-H template in `docs/MODULE_TEMPLATE.md`).
- Quizzes are closed-book first attempts with answer keys kept separate
  (`assessments/answers/`) so self-testing is honest.
- The grading harness returns PARTIAL RESULT rather than a zero when blocks
  are missing, and skips (never punishes) missing external data - no
  learner is graded on a connectivity failure.

## 8. What is still imperfect

1. No formal accessibility audit (screen reader walkthrough, contrast
   checks) has been run on the materials. This is recorded in
   `docs/IMPLEMENTATION_STATUS.md` as remaining debt.
2. The learnr tutorials have not been accessibility-tested (see section 6).
3. Materials are English-only; a Swahili-language onboarding summary is the
   highest-value translation target given the Kenya/East-Africa data focus
   (see `CONTRIBUTING.md`).


## 9. Release review checklist

The items below are required for a future manual accessibility review. They are not certified by the current static CI checks.

- [ ] Review heading order and link descriptions across the README, syllabus and module guides.
- [ ] Test all interactive learnr tutorials with keyboard-only navigation.
- [ ] Test interactive tutorials with at least one screen reader and document results.
- [ ] Review colour contrast and verify charts remain understandable without colour.
- [ ] Confirm informative diagrams and plots have useful text descriptions.
- [ ] Check code blocks, tables and long pages at 200% zoom.
- [ ] Confirm every required outcome has a text-based offline alternative.
- [ ] Record findings and remediation issues with affected paths.

The accessibility review should identify the assistive technology, browser, operating system, reviewer and date. A checklist that has not been tested must remain unchecked.
