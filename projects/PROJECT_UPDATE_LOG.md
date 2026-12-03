# Project Update Log - Real-Data and Applied-Methods Upgrade

**Repository:** `collins-muchiri/Kamama_2026_R_Data_Science_Course`  
**Scope:** `projects/`, project data catalogue and data policy  
**Review date:** 2026-12-02

## Evaluation summary

The project folder already contained two substantive real-data portfolio projects. The traffic analysis uses historical HDX casualty records, Kenya county population and boundaries, and OpenStreetMap. The climate assessment uses ERA5-derived daily precipitation for 47 Kenyan county centroids. The main gaps were recency in transport context, precipitation-only climate coverage, generic mini-project dataset choices, and more explicit dataset-level reuse checks.

## Detailed project updates

### Mini-project 1 - modular data transformation
- Promoted the existing World Bank Kenya fetcher as a real-data option, with Gapminder retained for offline work.
- Clarified that self-authored files are useful software fixtures but cannot support empirical population claims.
- Added input audit, provenance, exclusion accounting and source metadata requirements.

### Mini-project 2 - evidence-led EDA
- Added a World Bank Kenya indicator question as a real-data route.
- Retained Gapminder and Binti, explicitly labelled Binti as synthetic.
- Added requirements for coverage, missingness, regression diagnostics and non-causal interpretation.

### Mini-project 3 - time-aware predictive modelling
- Added UCI Bike Sharing (17,389 hourly observations, Capital Bikeshare, Washington, D.C., 2011-2012).
- Recorded CC BY 4.0 and citation: Fanaee-T (2013), DOI 10.24432/C5W894.
- Documented leakage: exclude `casual` and `registered` when predicting `cnt`; exclude `instant` as an identifier.
- Required chronological splits, a simple baseline and a clear same-hour versus ahead-of-time prediction definition.

### Portfolio project 1 - Urban Traffic Analysis
- Added a compact KNBS *Economic Survey 2026* Table 13.6(a), p.304 extract for national reported accidents and casualty counts, 2021-2025 (2025 provisional).
- Added a reconciliation gate and separate national trend figure.
- Kept the KNBS aggregate series analytically separate from HDX 2016-2017 casualty-level records.
- Strengthened the interpretation that casualty records per 100,000 population are not exposure-adjusted road-risk rates.
- Documented KNBS CC BY-NC 4.0 and attribution separately from the repository MIT code licence.

### Portfolio project 2 - Climate and Drought Intelligence
- Extended the fixed snapshot from 1980-2024 to 1980-2025.
- Added daily 2 m mean, maximum and minimum temperature alongside precipitation, with Open-Meteo model pinned to ERA5.
- Preserved every county-month on a continuous calendar before calculating rolling 12-month rainfall; gaps are not silently skipped.
- Changed completeness accounting to use non-missing daily observations, not row counts.
- Added annual temperature trends and a relative hot-day indicator (county/month 90th percentile in 1981-2010).
- Changed rainfall comparison periods to 1981-2010 versus 2016-2025 and documented all definitions and limitations.

## Source and licence decisions

| Source | Use | Licence / decision |
|---|---|---|
| World Bank Open Data | Kenya indicator time series for mini-projects 1-2 | Existing no-key API fetcher; generally CC BY 4.0; verify source terms |
| UCI Bike Sharing | Mini-project 3 | CC BY 4.0; cite Fanaee-T (2013), DOI 10.24432/C5W894 |
| KNBS Economic Survey 2026 | Five-year national traffic summary extract | CC BY-NC 4.0; 2025 provisional; non-commercial conditions apply |
| Open-Meteo Historical API (ERA5) | Daily precipitation and temperature | CC BY 4.0; model pinned explicitly |
| HDX COD-AB | County boundary geometry | CC BY-IGO per dataset metadata |
| Kaggle US Weather Events | Optional Mini-project 2 large-data EDA | CC BY-NC-SA 4.0; non-commercial academic/research use, attribution and share-alike required |

The Kaggle US Weather Events dataset was added as an optional Mini-project 2 source after its Kaggle page stated CC BY-NC-SA 4.0. It covers 8.6 million weather events in 49 U.S. states from 2016-2022 and is not Kenyan evidence. The separate Kaggle road-accident competition dataset was not imported because the retrieved material did not establish a verifiable reuse licence. Kaggle is a hosting platform, not a blanket licence. The credential-like string supplied with the task was not used; rotate it if it was an active API credential.

## Verification status and next work

- The compact KNBS table is designed to reconcile killed + seriously injured + slightly injured to persons killed or injured.
- The climate analysis applies 98% completeness checks and preserves calendar gaps.
- **The updated project pipelines have not been executed end-to-end in this authoring environment.** API retrieval, package installation, generated outputs and numerical findings remain to be verified with the documented commands in a clean R 4.3+ environment.
- Next improvements: validate ERA5 against station observations/NASA POWER, obtain current geocoded crash records and traffic-volume denominators, and add humidity/nighttime heat and population exposure for operational heat-risk work.
