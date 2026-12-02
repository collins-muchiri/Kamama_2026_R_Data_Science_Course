# Projects

Portfolio-level work. Three kinds of projects live here:

## Mini-Projects (one per course phase)

Short, focused builds (1-2 days each) that consolidate a phase:

1. **Phase 1:** a well-organized multi-function script that processes a small text/data file.
2. **Phase 2:** an end-to-end EDA report (import, clean, visualize, summarize) rendered with R Markdown.
3. **Phase 3:** an automated pipeline that pulls data, trains a model and renders a parameterized report.

## Portfolio Projects (standalone, interview-grade)

Two larger builds that use big, openly licensed datasets - including geographical information - to answer real-world questions. Each ships a reproducible pipeline and states its limitations honestly:

1. **Portfolio Project 1 - Urban Traffic Analysis** (`portfolio-project-1-urban-traffic-analysis/`): Kenya road-safety intelligence from the national open crash database, joined to county boundaries and census population, with an OpenStreetMap network case study of Nairobi.
2. **Portfolio Project 2 - Climate Change Impact Assessment** (`portfolio-project-2-climate-impact-assessment/`): 45 years of daily precipitation for all 47 Kenyan county centroids, distilled into SPI-12 drought indices, rank-based trend tests and county-level maps.

Both follow the same rules as the capstone: real data, honest limitations, a pipeline that runs top to bottom from the README, and findings computed - not asserted.

## Capstone Project (Weeks 14-16)

The final deliverable of the course, designed to be portfolio-grade, published to **your own** GitHub repository. In v2.0 the capstone is **tiered** - choose one brief from `projects/capstone/`:

- **Tier A - Beginner EDA** (`projects/capstone/capstone-a-beginner.md`): a complete, honest exploratory analysis of one public dataset, with inferential statistics (Modules 19-21, 38 skills).
- **Tier B - Statistical investigation** (`projects/capstone/capstone-b-intermediate.md`): question-driven inference, a regression model with diagnostics, and an explicit causal-reasoning discussion (Modules 38-39 skills).
- **Tier C - End-to-end predictive modeling** (`projects/capstone/capstone-c-advanced.md`): full tidymodels pipeline with resampling, tuning, honest evaluation and interpretability (Modules 23-28 skills).

The common requirements, rubric weights per tier, grading bands and mandatory items (baseline comparison, limitations section, data-provenance statement, AI-use disclosure) are in `projects/capstone/RUBRIC.md`; the general brief and submission checklist are in `projects/capstone/README.md`. Track choice guidance lives in `docs/LEARNING_PATH.md`.
