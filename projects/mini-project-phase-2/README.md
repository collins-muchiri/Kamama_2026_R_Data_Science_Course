# Mini-Project 2 - End-to-End EDA Report (Phase 2)

## Task

Produce a complete exploratory data analysis report, rendered with R Markdown, using one of the documented datasets below. The report should support a real question and be understandable to a programme, policy or business reader. File name: `mini_project_phase_2.Rmd`.

## Dataset options

- **World Bank Kenya indicators (recommended real-data option):** use the course fetcher at `data/fetch_scripts/fetch_worldbank_kenya.R`. Possible question: how have life expectancy and under-five mortality changed over time, and how do the observed trends compare with GDP per capita? This is a descriptive country time-series exercise; it does not establish that GDP changes caused health outcomes.
- **Gapminder (offline real data):** use a defined comparison of Kenya with selected East African countries, with clear explanation that the series ends in 2007.
- **Kaggle US Weather Events (optional large-data exercise):** [dataset page](https://www.kaggle.com/datasets/sobhanmoosavi/us-weather-events). The dataset page describes approximately 8.6 million events across 49 U.S. states during 2016–2022, from 2,071 airport-based weather stations. Its stated licence is CC BY-NC-SA 4.0: use only for non-commercial academic/research purposes, provide attribution, and observe ShareAlike obligations for adapted material. Download manually; do not commit the raw data. It is a U.S. dataset and cannot support claims about Kenyan weather or risk.
- **Binti Rising household survey (synthetic only):** `data/binti-rising/kobo-household-survey_synthetic_2026.csv`. It is a designed KoboToolbox-style teaching dataset. Its values are simulated and must never be described as observations from real households or used to support programme claims.

## Required sections

1. Decision context, research question, target population and unit of analysis.
2. Source, licence, retrieval date, time coverage and data dictionary.
3. Import with explicit column types where relevant.
4. Data audit: row counts, unique keys, duplicates, missingness, impossible values and coverage.
5. Cleaning log with each decision, affected rows and reason.
6. Descriptive statistics with denominators and meaningful groupings.
7. At least four figures, each with axis labels, title, caption and a plain-language interpretation.
8. One association or correlation, with interpretation and limits.
9. One regression (`lm()`) with residual diagnostics, coefficient interpretation, and explicit distinction between association and causation.
10. Limitations, data-quality concerns and a practical next-step recommendation.
11. `sessionInfo()` in a final chunk.

For time series, plot the observation coverage and identify missing years before interpreting a trend. For small country-year samples, avoid over-fitting and report the number of observations used in each model.

## Rubric alignment

| Dimension | Weight | Evidence |
|---|---:|---|
| Correctness | 40% | Report knits from a fresh session; checks and cleaning decisions are correct and traceable |
| Code quality | 25% | Short, named chunks and readable transformations |
| Reproducibility | 20% | Relative paths, source and licence documented, `sessionInfo()` recorded |
| Interpretation | 15% | Findings are qualified; association is not presented as causation |

## Submission checklist

- [ ] `mini_project_phase_2.Rmd` knits without errors from a fresh session.
- [ ] Rendered HTML is saved alongside the source report.
- [ ] Four or more figures have labels, titles, captions and interpretations.
- [ ] Data audit and cleaning log are included.
- [ ] Missingness and time coverage are visible.
- [ ] Regression assumptions are checked; no causal claim is made from observational data alone.
- [ ] Source, licence, access date, limitations and `sessionInfo()` are recorded.
