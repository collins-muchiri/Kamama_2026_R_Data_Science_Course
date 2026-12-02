# Assessment Framework - Levels 1-5

**Version:** 2.0 (2026 curriculum upgrade)  
**Owner:** assessments/  
**Related:** `SYLLABUS.md` (stage checkpoints), `LEARNING_OBJECTIVES.md` (alignment matrix), `projects/capstone/` (Level 5)

---

## Purpose

One spine, five levels, four criteria. Every graded artifact in this course - from a module quiz to the capstone - sits at exactly one level and is scored against the same four criteria, so a learner's growth is comparable across the whole program. The free YouTube companion pathway (`resources/youtube-practice-pathway.md`) is optional learning support: assess the learner's submitted code and interpretation, never video viewing, watch time, or access to an online platform.

## The five levels

| Level | Name | What it measures | Artifacts | Estimated load |
|---|---|---|---|---|
| **L1** | Knowledge check | recall and comprehension of concepts | module checklists; `assessments/quizzes/quiz-phase-{1..4}.md` (+ keys in `assessments/answers/`) | 15-25 min each |
| **L2** | Programming exercise | correct, runnable, readable code on a scoped task | per-module `exercises/` + `solutions/`; labs 01-03 | 30-90 min each |
| **L3** | Analytical assignment | multi-step analysis on real data with interpretation | labs 04-09; `assessments/challenges/` 01-03; phase assignments 1-3; mini-projects 1-2 | 2-6 h each |
| **L4** | Applied project | end-to-end pipeline with automation and honest reporting | mini-project-3; `projects/portfolio-project-1` (traffic), `portfolio-project-2` (climate) | 1-3 days each |
| **L5** | Capstone | portfolio-grade, tiered (A EDA / B statistical investigation / C predictive modeling) | `projects/capstone/` briefs + rubric | 3 weeks |

Progression rule: a learner may attempt any level, but the recommended path completes the level below first. Self-directed learners who skip levels record the debt in `PROGRESS.md` (mastery rule in `LEARNING_OBJECTIVES.md` section 4).

## The four scoring criteria (all levels)

| Criterion | Weight | 10/10 looks like |
|---|---|---|
| **Correctness** | 40% | runs without errors; results match expected output; every number traces to the code; appropriate statistical choice for the question |
| **Code quality** | 25% | clear snake_case names; functions do one job; no copy-paste blocks; comments explain decisions |
| **Reproducibility** | 20% | fresh-session run succeeds; relative paths (`here()`); seeded randomness; dependencies stated |
| **Interpretation** | 15% | findings in plain language; limits stated; a non-technical reader understands the result |

Grading bands (applies to every rubric): **Exemplary 90-100** - publishable; **Proficient 75-89** - meets the bar; **Developing 60-74** - core idea right, execution gaps; **Needs work <60** - rework with solutions in hand.

## Level-specific notes

### L1 Knowledge checks
- Closed-book first attempt; key stays in `assessments/answers/` until attempted.
- Pass bar: 70%. Below that, revisit the module sections the quiz maps to, then retake a fresh copy.
- Every question states which module section it targets (traceability).

### L2 Programming exercises
- Guided (D) tasks may be checked against `solutions/` immediately; independent (E) tasks must be attempted before opening solutions.
- The interactive harness (`assessments/interactive/check_submission.R`) mechanically checks submission blocks for the foundation skills: syntax errors are notified with the parser message, missing blocks yield a **PARTIAL RESULT** (never a false zero), missing data skips with a note, and a CSV report lands in `assessments/interactive/results/`. Its semantics are covered by `tests/testthat/test-check_submission.R`.

### L3 Analytical assignments
- Deliverable: one R script or R Markdown report + a 5-sentence interpretation.
- The rubric is in `assessments/README.md`; challenges add explicit acceptance criteria per task.

### L4 Applied projects
- Deliverable: a mini-repository (README, data/, scripts/, outputs/) whose pipeline runs top-to-bottom.
- Portfolio projects state limitations honestly and compute findings - never assert them.

### L5 Capstone
- Three tiered briefs in `projects/capstone/` (A beginner EDA, B statistical investigation, C end-to-end predictive modeling), each with its own rubric weights and submission checklist.
- Baseline comparison and a written limitations section are mandatory at every tier.
- AI-use disclosure required (see Academic honesty below).

## Automated checking (what the machine can and cannot grade)

- **Can:** parse success, script execution, output values, file structure, dependency hygiene - via `scripts/parse_check.R`, `tests/testthat/`, and the interactive harness, wired into `.github/workflows/course-checks.yml`.
- **Cannot (yet):** interpretive quality, visualization design, honesty of claims. These stay human/self-graded by rubric. The framework never pretends otherwise.

## Academic honesty and AI use

1. Attempt first; solutions are for checking, not substitution.
2. AI assistants may explain errors and concepts; submitted code must be typed and understood by the learner.
3. L3+ artifacts include a one-line disclosure of any AI assistance.
4. Capstones require a written AI-use section and a data-provenance statement (sources + licenses).

## Maintenance

- Rubric weights are stable across v1/v2 so historical self-assessments remain comparable.
- New assessment artifacts must declare their level and criteria in a front-matter block; `docs/IMPLEMENTATION_STATUS.md` tracks retrofit debt.
