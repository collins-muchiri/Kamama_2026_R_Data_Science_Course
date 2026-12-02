# Interactive Coding Tutorials

Interactive, learnr-style companions to the module content: real code input inside the tutorial, multi-level hints, instant feedback, and quizzes with retry. Two grading modes are supported.

## Mode 1 - run the tutorials (recommended)

Requires R 4.3+, RStudio, and the `learnr` package:

```r
install.packages("learnr")
```

Open a tutorial file in RStudio and click **Run Document**:

- `tutorial-01-foundations.Rmd` - Phase 1: vectors, writing functions, debugging.
- `tutorial-02-wrangling-modeling.Rmd` - Phase 2/3: cleaning the Binti Rising survey, gapminder EDA and a first linear model.

Behaviour you can rely on inside a tutorial:

- **Real code input.** Every exercise is a live R editor bound to a real session.
- **Hints.** Each exercise ships two progressive hints plus a worked solution.
- **Syntax errors are notified immediately.** The learnr runtime prints the parser message next to the editor the moment your code cannot parse - nothing is silently swallowed.
- **Quizzes** allow retry until correct, with explanations.

The data-backed exercises locate the course project automatically by walking up from the tutorial folder, so they work whether you open the tutorial from the repo root or from `assessments/interactive/`.

## Mode 2 - grade submission files with the audit harness

For environments without the Shiny runtime, write your solutions into a submission file and grade it from a plain R session:

1. Copy `submissions/submission-template.R`, rename it, and fill in each `## exercise:` block.
2. From the course project root, run:

```bash
Rscript assessments/interactive/check_submission.R submissions/my-submission.R
```

Harness semantics (what "audit" means here):

| Situation | Harness behaviour |
|---|---|
| Code block has a syntax error | Notified immediately with the parser message; the block is scored 0 and execution is skipped (later blocks still run). |
| Exercise block missing, or present but empty | Recorded as `missing` / `empty`; the run is labelled **PARTIAL RESULT** and everything else is still graded. |
| Required dataset not in the checkout | Recorded as `skipped_no_data` with a note; never a false zero for a data problem. |
| All blocks present, parsed and checked | Labelled **COMPLETE** with a points total. |

Every run writes `assessments/interactive/results/submission-report.csv` with per-exercise status, check-level detail, points earned, and notes.

## Exercises covered by both modes

| ID | Tutorial | Skill |
|---|---|---|
| `f1-squares` | tutorial-01 | numeric vectors and sequences |
| `f2-mean-positive` | tutorial-01 | writing a guarded function |
| `w1-avg-age-clean` | tutorial-02 | de-duplication and NA handling |
| `w2-kenya-life-leap` | tutorial-02 | filtering and comparing across years |

Tutorial-only exercises (`f3-debug-mean`, `w3-gap-by-continent`) are graded inside the tutorial runtime, where feedback is instant.

## Scope and honesty notes

- Tutorials run your code in a sandboxed R session per exercise; no network access is needed beyond package installation, and no data is modified.
- The harness uses base R only, so it runs anywhere R runs.
- Grading is self-assessment, like everything else in `assessments/`: the goal is honest feedback on where you stand.
