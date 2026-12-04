# Capstone Tier A - Beginner Exploratory Data Analysis

**Level:** L5, Tier A (weights in `RUBRIC.md`: correctness 35 / code 20 /
reproducibility 20 / interpretation 25)  
**Load:** plan six weeks (Weeks 27-32 in the current Standard plan); duration is not learner-pilot validated.    
**Prerequisites:** Stages 0-4 complete (modules 00-20, 38); Stage 5
regression helpful but not required

---

## Who this tier is for

Learners completing the Standard or Fast track who want a rigorous,
publishable exploratory analysis as their capstone. Tier A proves you can
take a real public dataset from raw file to an honest, well-communicated
EDA report - the analytical competence most employers actually screen for.

You will **not** build a predictive model in Tier A, and the brief says so
up front so nobody mistakes the scope: this is a complete, disciplined
*understanding* project, not a prediction project.

## Learning goals

1. Scope a real question with the SMART framework and answer it with
   descriptive and inferential statistics (t-tests, chi-square, effect
   sizes, confidence intervals - Module 38).
2. Audit a real dataset completely: rows, duplicate keys, missingness,
   ranges, dictionary.
3. Produce publication-quality, colorblind-safe, captioned figures.
4. Write an interpretation a non-technical stakeholder could act on.

## Deliverables

A public GitHub repository of your own containing:

- `README.md` - question, data source + license, headline finding,
  reproduction instructions (first screen).
- `data/` - the dataset (if small and license permits) or a fetch script +
  documented provenance.
- `scripts/` - numbered, top-to-bottom runnable scripts (audit, clean,
  analyze, visualize).
- `outputs/` - rendered report (R Markdown or Quarto), figures.
- `SELF_ASSESSMENT.md` - your scores against the four weights.

## Suggested datasets (from `data/DATASETS.md`)

- World Bank Kenya indicators (life expectancy, under-5 mortality, GDP per
  capita) - annual country series, CC-BY 4.0, API fetcher provided.
- gapminder (in-repo) - if you want fully offline work; extend with a
  regional question (e.g., East-African country comparisons).
- KNBS county publications - strong local relevance; PDF extraction is
  itself a graded exercise in patience.

## Week plan

| Week | Focus | Evidence |
|---|---|---|
| 14 | Scoping (Module 35): SMART question; dataset audit recorded; pipeline skeleton | audit output in repo |
| 15 | Analysis (Module 36): cleaning log; descriptive + inferential statistics; at least 6 figures; effect sizes with CIs | analysis scripts run clean |
| 16 | Portfolio (Module 37): report for a non-technical reader; README polish; self-assessment | public repo |

## Submission checklist

- [ ] README states question, source + license, headline finding,
      reproduction steps.
- [ ] Dataset audit recorded (row counts, duplicates, missingness, ranges).
- [ ] Scripts run top-to-bottom from a fresh session; no absolute paths;
      seeds documented (if any randomness).
- [ ] At least one inferential test with its assumptions checked and an
      effect size reported (not just a p-value).
- [ ] Descriptive baseline stated: what does the naive description say?
- [ ] Every figure captioned with the finding it shows.
- [ ] Limitations section written.
- [ ] Data-provenance statement and AI-use disclosure included.
- [ ] Self-assessment against the four weights recorded.

## Stretch goals (optional, Advanced)

- A Shiny or Quarto dashboard presenting the EDA interactively (Module 34).
- A second dataset joined in for a richer question (Module 15 skills).
- A short methods note explaining one statistical choice for a
  non-statistician (Module 38 communication practice).
