# Capstone Rubric (all tiers) - Level 5

**Version:** 2.0 (2026 curriculum upgrade)  
**Framework:** `assessments/ASSESSMENT_FRAMEWORK.md` (L5; four criteria; bands)  
**Briefs:** `capstone-a-beginner.md`, `capstone-b-intermediate.md`,
`capstone-c-advanced.md`

The capstone is scored on the same four criteria as every other graded
artifact, with tier-specific weights documented below. Weights within the
base framework remain stable across versions; the tier deltas exist because
a beginner EDA and an end-to-end modeling pipeline demonstrate different
skills, and the rubric says so openly.

---

## The four criteria

| Criterion | What a 10/10 looks like |
|---|---|
| **Correctness** | The question is answered by the analysis; every number in the report traces to a script; the statistical choice fits the question and its assumptions are checked; a baseline comparison is present and honest |
| **Code quality** | Functions do one job; snake_case names; the code reads top-to-bottom; comments explain decisions; no copy-paste blocks |
| **Reproducibility** | A fresh session reruns everything from the README alone; `here()` paths; documented seeds; dependencies stated; data provenance (source + license) recorded |
| **Interpretation** | Findings in plain language; claims match the evidence; limits stated; a non-technical reader finishes understanding the result and its uncertainty |

## Tier weights

| Tier | Correctness | Code quality | Reproducibility | Interpretation |
|---|---|---|---|---|
| A - beginner EDA | 35% | 20% | 20% | **25%** |
| B - statistical investigation | **40%** | 20% | 15% | **25%** |
| C - end-to-end predictive modeling | 40% | **25%** | 20% | 15% (framework base) |

Rationale: Tier A shifts weight toward communication (an EDA's value is
mostly what a reader learns); Tier B emphasizes statistical correctness and
interpretation over pipeline engineering; Tier C uses the framework's base
weights unchanged - its engineering and interpretation demands are both
full-strength.

## Grading bands (all tiers)

| Band | Score | Meaning |
|---|---|---|
| Exemplary | 90-100 | publishable as a professional portfolio piece |
| Proficient | 75-89 | meets the bar for course completion |
| Developing | 60-74 | core idea right, execution gaps; revise the weakest criterion |
| Needs work | < 60 | rework with the tier brief and worked portfolio examples open |

## Mandatory at every tier

1. **Baseline comparison** - every analysis is compared against the simple
   approach (mean/majority/descriptive-only) and the comparison is honest.
2. **Written limitations section** - what the data cannot answer; threats to
   validity; what you would do with more time or better data.
3. **Data-provenance statement** - source, license, retrieval date, and any
   modifications (per `data/README.md` and `data/DATASETS.md`).
4. **AI-use disclosure** - one written section describing any AI assistance
   (per `assessments/ASSESSMENT_FRAMEWORK.md`).
5. **Computed, not asserted** - every finding traces to a script; no number
   appears in the report that the pipeline cannot regenerate.

## Portfolio presentation (assessed alongside the criteria)

- Public repository of your own, navigable at a glance.
- README answers what / why / how-to-reproduce within the first screen.
- Predictable layout (`data/`, `scripts/`, `outputs/`); rendered report
  linked from the README.
- Commit history shows development over time, not a single dump.

## Self-assessment

Score yourself against the tier's four weights before submission, in
writing, in the repository (e.g., `SELF_ASSESSMENT.md`). The framework's
rule applies: honest self-grades are graded generously in interpretation
and harshly in correctness of the self-assessment itself.
