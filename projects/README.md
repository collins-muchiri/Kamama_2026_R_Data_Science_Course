# Applied R Data Science Projects

These projects are designed to move from course concepts to reproducible analysis of practical questions. They use publicly accessible, open-licensed or otherwise permissioned data, with a strong Kenya and East Africa focus. Each source retains its own licence and restrictions.

> **Data integrity rule:** a dataset being downloadable does not make it open. Record the source, dataset version, retrieval date, licence, transformations, and known limitations before analysis. Never publish restricted, personal, or unlicensed data.

## Project pathways

### Mini-projects

| Project | Learning outcome | Recommended data |
|---|---|---|
| [Phase 1 - Analysis script](mini-project-phase-1/README.md) | Modular R functions, input validation, transformation and tidy output | World Bank Kenya indicators (real) or Gapminder (real); self-authored files are suitable for software tests, not empirical claims |
| [Phase 2 - EDA report](mini-project-phase-2/README.md) | Full audit, cleaning log, exploratory graphics, association and regression interpretation | World Bank Kenya indicators, Gapminder, optional Kaggle US Weather Events (non-commercial), or clearly labelled synthetic Binti survey |
| [Phase 3 - Automated ML pipeline](mini-project-phase-3/README.md) | Reproducible ingestion, leakage-safe preprocessing, time-aware validation, baseline comparison and parameterized reporting | UCI Bike Sharing (CC BY 4.0) or a documented World Bank panel; Binti remains synthetic practice data |

### Portfolio projects

1. **[Urban Traffic Analysis](portfolio-project-1-urban-traffic-analysis/README.md)** — historical Kenya casualty records (2016–2017), 2019 county population, county boundaries, and an OpenStreetMap Nairobi network case study. A separately sourced KNBS national series (2021–2025; 2025 provisional) adds recent national context. These are different statistical units and periods and are deliberately not merged.
2. **[Climate Impact Assessment](portfolio-project-2-climate-impact-assessment/README.md)** — ERA5 daily precipitation and temperature for Kenya's 47 county centroids, with calendar-complete monthly aggregation, SPI-12 drought indicators, temperature trends, and heat-day indicators.

### Capstone (Weeks 14–16)

Choose a tier in [the capstone guide](capstone/README.md):

- **Tier A:** rigorous descriptive and inferential EDA using a public dataset.
- **Tier B:** statistical investigation with assumptions, effect sizes, regression diagnostics, and causal reasoning.
- **Tier C:** leakage-safe predictive modelling with a baseline, resampling, tuning, a one-time held-out evaluation, and model interpretation.

Use the tier-specific briefs and the [common rubric](capstone/RUBRIC.md). Capstone data can come from the verified source catalogue in `data/DATASETS.md`.

## Portfolio presentation format

Use the [portfolio showcase template](PORTFOLIO_TEMPLATE.md) for a consistent project README. It prompts learners to state the decision question, data provenance and licence, methods, reproducibility steps, evidence-backed findings, limitations and AI-use disclosure.

## Dataset selection and licensing

| Source | Suitable use | Licence / access rule |
|---|---|---|
| [World Bank Open Data](https://data.worldbank.org/) | Country-year development indicators; Kenya and East Africa comparisons | Public API, no key; generally CC BY 4.0, but verify the indicator/source terms |
| [KNBS](https://www.knbs.or.ke/) | Official Kenya statistics and national context | Publication-specific terms; the 2026 Economic Survey is CC BY-NC 4.0 and must not be used commercially |
| [Open-Meteo Historical API](https://open-meteo.com/en/docs/historical-weather-api) | Consistent ERA5 daily climate series | CC BY 4.0; attribute Open-Meteo and identify model/resolution |
| [UCI Bike Sharing](https://archive.ics.uci.edu/dataset/275/bike-sharing-dataset) | Real hourly demand prediction and time-series validation | CC BY 4.0; cite Fanaee-T (2013), DOI 10.24432/C5W894 |
| [Kaggle US Weather Events](https://www.kaggle.com/datasets/sobhanmoosavi/us-weather-events) | Large event-level EDA and data-engineering exercise (Mini-project 2) | CC BY-NC-SA 4.0; non-commercial only, attribution and share-alike conditions apply; US-only data |

### Kaggle acceptance checklist

Before using any Kaggle dataset in a course project, record its canonical dataset URL, owner, version or update date, stated licence, access date, data dictionary, provenance, and redistribution conditions. Prefer an explicit licence that permits the intended use and redistribution (for example, CC0 or CC BY where appropriate). A licence marked "Other" requires inspection of the actual terms; it is not automatically open. Do not commit Kaggle credentials, API tokens, or downloaded files whose terms prohibit redistribution.

The Kaggle US Weather Events dataset is included as an optional, non-commercial EDA source after its dataset page identified CC BY-NC-SA 4.0. The separate Kaggle road-accident competition dataset considered during this review was **not incorporated** because the available dataset description did not establish a verifiable reuse licence. This is an intentional provenance decision, not a technical limitation.

## Reproducibility requirements

Every project should include:

1. A focused decision question and a defined unit of analysis.
2. Data provenance: source, exact licence, access date, version, variables and transformations.
3. A data-quality audit and a documented cleaning log.
4. Relative paths, explicit dependencies, deterministic seeds where randomness is used, and a fresh-session run path.
5. A baseline or comparison that suits the question.
6. Appropriate validation, including time-based splits for temporal prediction.
7. Findings linked to generated outputs, uncertainty, and limitations.
8. A clear distinction between observed data, reanalysis/modelled data, and synthetic teaching data.

See [PROJECT_UPDATE_LOG.md](PROJECT_UPDATE_LOG.md) for the detailed project review, enhancements and source decisions.
