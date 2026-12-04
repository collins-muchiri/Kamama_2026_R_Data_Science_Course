# Learning path and workload guide

**Review date:** 4 December 2026  
**Related:** [`SYLLABUS.md`](../SYLLABUS.md), [`PROGRESS.md`](../PROGRESS.md), [`docs/ACCESSIBILITY.md`](ACCESSIBILITY.md)

The course has 41 numbered modules (00-40). Every module README includes an estimated duration. Adding those estimates gives **146-224 hours**, including Module 40, which is optional. Excluding the optional four-hour Module 40 gives **142-220 hours** for the required module sequence.

| Stage | Modules counted | Estimated module hours |
|---|---|---:|
| 0: Orientation | 00-01 | 6-8 |
| 1: Programming foundations | 02-11 | 43-44 |
| 2: Data acquisition and cleaning | 12-15 | 13-20 |
| 3: Exploration and visualization | 16-18 | 9-18 |
| 4: Probability and statistical foundations | 19-20, 38 | 12-18 |
| 5: Statistical modeling | 21, 39, 40 optional | 12-15 |
| 6: Machine learning | 23-28 | 18-36 |
| 7: Automation and reproducible research | 22, 29-34 | 21-41 |
| 8: Capstone preparation | 35-37 | 12-24 |
| **All numbered modules** | **00-40** | **146-224** |

The published 16-week schedule at 8-10 hours per week provides 128-160 hours. That is below the upper module estimate, before separate time for the nine labs, quizzes, challenges, portfolio projects, and capstone brief. The 16-week schedule is therefore a compressed pathway for experienced learners, not the default expectation for every learner.

The repository does not yet contain time-on-task evidence for the labs, assessments, or capstone briefs. The pacing plans below are planning budgets, not validated guarantees. A learner pilot should record time separately for module lessons, labs, assessments, and capstone work before the course publishes a definitive total duration.

## Choose a pacing track

| Track | Weeks | Weekly budget | Intended use |
|---|---:|---:|---|
| Fast | 16 | 12-15 hours | Experienced programmers; required material and a bounded Tier A or B capstone. Extend if evidence is incomplete. |
| Standard | 32 | 8-10 hours | Recommended self-study sequence; all required modules, nine labs, checkpoints, and capstone. |
| Deep | 40-44 | 6-8 hours | All required material, optional sections, Module 40, both portfolio projects, and Tier C capstone. |

Switch tracks at a stage boundary. Record the change in `PROGRESS.md`, check which optional tasks were added or deferred, and retain the same assessment standard. A missed week changes the calendar, not the completion criteria.

## Standard track: 32-week plan

This is a pacing guide. If a week exceeds the available study time, split it across two weeks and move the remaining checkpoints forward.

| Week | Modules and practical work | Evidence or checkpoint |
|---:|---|---|
| 1 | Module 00; install and verify R, RStudio, and Git | Environment checklist |
| 2 | Module 01; Lab 01 first look | Quiz-phase-1 questions 1-2 |
| 3 | Modules 02-03; Lab 02 vector skills | Short script and expected-output check |
| 4 | Modules 04-05; Lab 03 text and dates | Exercise review |
| 5 | Modules 06-07 | Date handling and control-flow exercises |
| 6 | Modules 08-09 | Loop and function exercises |
| 7 | Modules 10-11; challenge 01 and mini-project 1 | Stage 1 checkpoint |
| 8 | Review or catch-up for Stage 1 | Complete missing evidence before continuing |
| 9 | Modules 12-13 | Import/export practice with provenance notes |
| 10 | Module 14; Lab 04 clean the survey | Data-quality audit |
| 11 | Module 15; Lab 05 reshape and join | Reshaped data and join validation |
| 12 | Module 16; Lab 06 begins | Reproducible EDA script |
| 13 | Modules 17-18; finish Lab 06 | Accessible visualization report |
| 14 | Modules 19 and 38 | Quiz-phase-2 part 3; inference interpretation |
| 15 | Module 20 | Correlation analysis and limitations |
| 16 | Module 21; Lab 07 model life expectancy | Regression diagnostics |
| 17 | Module 39; Module 22 reproducibility primer; Module 40 optional | Quiz-phase-2 part 4 and causal reasoning note |
| 18 | Module 23; Lab 08 begins | Leakage-safe workflow plan |
| 19 | Module 24 | Classification metrics and baseline |
| 20 | Module 25 | Cluster interpretation and limitations |
| 21 | Module 26; continue Lab 08 | Forecast split and comparison |
| 22 | Modules 27-28; finish Lab 08 and challenge 03 | Quiz-phase-3; model evaluation and interpretation |
| 23 | Module 29 | Automation exercise |
| 24 | Module 30; Lab 09 county reports begins | Parameterized report draft |
| 25 | Modules 31-32 | API and SQL exercises; record connectivity limits |
| 26 | Modules 33-34; finish Lab 09 and mini-project 3 | Reproducible research checkpoint |
| 27 | Module 35; choose a capstone tier and question | Approved scope and analysis protocol |
| 28 | Module 36; audit and clean the selected dataset | Provenance and data audit |
| 29 | Module 36; conduct the main analysis | Scripted, reproducible results |
| 30 | Module 36; test assumptions and alternatives | Diagnostics and limitations |
| 31 | Module 37; prepare report and portfolio repository | Draft report and peer review |
| 32 | Module 37; revise and present the capstone | Final repository and defence evidence |

The week plan schedules Module 22 before the main machine-learning sequence so that reproducible reporting is available for later project work. Stage 7 revisits that workflow while learners develop automated and parameterized reports.

## Fast track: 16 weeks

The Fast track is for learners who already write code and can explain basic statistical summaries. It uses the required learning outcomes, combines related modules, and limits optional extensions. Learners still complete the core labs and at least a Tier A or B capstone. The weekly budget is 12-15 hours. If that budget is not available, use the Standard plan; do not remove assessment evidence to keep a calendar date.

Suggested compression: Weeks 1-4 cover Stages 0-1; Weeks 5-7 cover Stages 2-3; Weeks 8-10 cover Stages 4-5; Weeks 11-13 cover Stage 6; Weeks 14-15 cover Stage 7; Week 16 begins capstone scoping. The capstone will commonly extend beyond the 16-week module plan.

## Deep track: 40-44 weeks

Use the Standard sequence with additional weeks for the optional Module 40 Bayesian primer, both portfolio projects, the advanced sections of each module, and a Tier C capstone. Follow further reading where it supports an outcome. Keep the same provenance, validation, interpretation, and reproducibility evidence required in the Standard track.

## Catch-up, skipped work, and readiness

1. Move the schedule when work takes longer; do not skip a checkpoint just to meet a date.
2. Record skipped optional work and the reason in `PROGRESS.md`.
3. Complete the module knowledge check and stage assessment before advancing.
4. If a prerequisite is weak, revisit its lesson and exercise, then record the result.
5. Use a local or synthetic dataset when an external download is unavailable. Do not treat a connectivity failure as a statistical result.

## How the estimate was checked

The range was calculated from the `Estimated time` field at the top of each of the 41 module README files. For a range such as `4-5 hours`, the lower total uses 4 and the upper total uses 5. For a single value, both totals use that value. The stage subtotals sum to 146-224 hours. The method verifies arithmetic, not whether individual durations match real learner time.
