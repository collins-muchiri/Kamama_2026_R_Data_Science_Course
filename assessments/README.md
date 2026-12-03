# Assessments

Checks for understanding, organized to match the modules:

- **Module knowledge checks** - three short prompts for each module (explain, apply, identify a failure mode), with expected-response guidance in `answers/module-checks-00-40-key.md`. These are formative checks; phase quizzes and project assessments remain summative evidence.
- **Coding challenges** - small problems solved in a single R script; graded against explicit acceptance criteria (does it run, is output correct, is the code readable).
- **Interactive tutorials** (`interactive/`) - learnr-style, in-browser tutorials with real code input, multi-level hints and instant feedback, plus a base-R audit harness (`interactive/check_submission.R`) that grades submission files, notifies on syntax errors, and returns partial results when blocks are missing.
- **Assignments** - larger graded tasks (per phase) with a published rubric covering correctness, code style, reproducibility and clarity of interpretation.

See [Module Knowledge Checks 00-40](quizzes/module-checks-00-40.md) for complete coverage and [the answer guide](answers/module-checks-00-40-key.md) for feedback after an independent attempt.\n\n## Grading rubric (assignments)

| Criterion | Weight | What full marks looks like |
| --- | --- | --- |
| Correctness | 40% | Runs without errors; results match the expected output |
| Code quality | 25% | Clear names, functions reused sensibly, no copy-paste blocks |
| Reproducibility | 20% | Works from a fresh session using relative paths and a setup chunk |
| Interpretation | 15% | Findings explained in plain language, not just printed numbers |

Self-assessment first, then check against solutions. Everything in this folder is graded by you, for you - the goal is honest feedback on where you stand.
