# Dataset Catalog - verified real-world sources

**Version:** 2.0 (2026 curriculum upgrade)
**Policy:** see `data/README.md` (open licenses only, no personal data, small committed files, fetch-by-script for large data)
**Regional priority:** Kenya and East Africa first, then global sources

---

## How to use this catalog

Two kinds of datasets serve the course:

1. **Committed in-repo datasets** (below) - always available offline, fully documented.
2. **External public sources** - never committed; fetched at runtime by scripts in `data/fetch_scripts/`, or downloaded manually following the notes here.

Every entry states: source, access route, license, freshness, limitations, and the course stages it fits. Licenses were recorded from the sources' own documentation at catalog time; **re-verify the license on the source page before redistributing data outside this course** - terms can change, and this catalog does not override the source.

---

## A. In-repo datasets

### gapminder (`data/gapminder/`)

- **Source:** jennybc/gapminder repository (dataset behind the `gapminder` R package), original data from gapminder.org.
- **License:** open (CC-BY-style attribution at source; see the dataset's own README).
- **Contents:** life expectancy, population, GDP per capita by country, 1952-2007.
- **Used by:** Stages 2-6 (import, cleaning, EDA, visualization, regression, ML) and labs 06/07.
- **Limitations:** ends in 2007; country-year granularity only; GDP in constant dollars.

### binti-rising (`data/binti-rising/`)

- **Source:** synthetic dataset authored for this course, formatted as a KoboToolbox CSV export; every value simulated, no personal data; real Kenyan county names used for realistic practice.
- **License:** course MIT.
- **Contents:** 5 counties x household survey: ages, household size, girls' schooling, flood early-warning receipt, displacement days, asset losses.
- **Used by:** Stages 1-8 cleaning/reshaping/visualization/modeling modules, labs 03/04/08/09, and Modules 38-39 inference and causality exercises.
- **Limitations:** synthetic by design - safe to share, never evidence about real households. The dataset README states this loudly, and every module using it must keep that framing.

---

## B. External public sources (verified access routes)

### 1. World Bank Open Data (Kenya priority) - Stage 4/5 capstone-grade series

- **What:** country-year indicators: `SP.DYN.LE00.IN` life expectancy, `NY.GDP.PCAP.CD` GDP per capita (current US$), `SP.POP.TOTL` population, `SH.DYN.MORT` under-5 mortality, `SL.UEM.TOTL.ZS` unemployment.
- **Access:** REST API v2 `https://api.worldbank.org/v2/country/KEN/indicator/<CODE>?format=json&per_page=200` (no key needed); also the `WDI` R package.
- **License:** Creative Commons Attribution 4.0 (CC-BY 4.0) per the World Bank Terms of Use.
- **Freshness:** annual series, updated on a rolling calendar.
- **Limitations:** indicator methodology revisions; some series have gaps; current-dollar GDP is inflation-sensitive.
- **Course fit:** Stage 4-5 time trends and inference; Stage 7 API module practice; capstone Tier B.
- **Fetcher:** `data/fetch_scripts/fetch_worldbank_kenya.R` (jsonlite, caches to a git-ignored cache folder).

### 2. WHO Global Health Observatory - public health questions

- **What:** global indicators via the GHO OData API: `https://ghoapi.azureedge.net/api/Indicator` (catalog), then per-indicator query endpoints (pattern: `/api/<INDICATOR_CODE>`); country metadata at `/api/DIM_COUNTRY`.
- **License:** WHO data are generally available for reuse with attribution under WHO terms - **read the terms page on who.int before redistribution**.
- **Freshness:** rolling updates per indicator.
- **Limitations:** indicator codes change; country coverage varies; metadata quality varies by series.
- **Course fit:** Stage 7 API module; capstone Tier B/C health topics (immunization, mortality).

### 3. UNHCR Refugee Data API + HDX - humanitarian and displacement

- **What:** UNHCR population statistics (refugees, IDPs, asylum-seekers by country/year) via `https://api.unhcr.org/` endpoints; broader humanitarian datasets via the Humanitarian Data Exchange `https://data.humdata.org/` (search "Kenya").
- **License:** UNHCR data mostly CC-BY 4.0; **HDX datasets are per-dataset licensed (CC0/CC-BY common) - the license is stated on each dataset page and must be recorded before use.**
- **Freshness:** annual statistical releases; HDX varies.
- **Limitations:** operational reporting gaps; definition changes over time (e.g., IDP counting).
- **Course fit:** capstone Tier B/C humanitarian analysis; Stage 7 API practice.

### 4. NASA POWER - climate/environment point data

- **What:** daily/monthly/annual agro-climate variables for any lat/lon point, e.g. precipitation (`PRECTOTCORR`), temperature (`T2M`) via `https://power.larc.nasa.gov/api/v1/` (parameters documented at the POWER Data Access site).
- **License:** U.S. government work - public domain.
- **Freshness:** updates with roughly a day's lag.
- **Limitations:** gridded reanalysis, not station measurements - exposure to model error; validate against known local events before claiming anything.
- **Course fit:** Stage 7 API module (point queries); capstone Tier C climate features. Complements the climate portfolio project (ERA5 via Copernicus CDS, which requires free registration and follows the Copernicus license).

### 5. KNBS - Kenya National Bureau of Statistics

- **What:** official Kenyan statistics: census volumes, Economic Survey, Statistical Abstract, county-level publications at `https://www.knbs.or.ke/`.
- **License:** releases are publicly accessible for reuse with attribution; **terms are stated per publication - record the exact terms in your project README before use.** No bulk API.
- **Freshness:** per-publication cycle (annual/decennial).
- **Limitations:** PDF-first distribution (extraction practice is itself a good exercise); methodology notes must be read per release.
- **Course fit:** Stage 2 import practice (PDF table extraction); capstone Tier A/B county comparisons.

### 6. openAfrica - East African open data portal

- **What:** CKAN catalog of East African open datasets at `https://open.africa/` (transport, health, budget files; Kenya well represented).
- **License:** per-dataset - the license tag on each dataset page is binding; prefer CC-BY/CC0.
- **Course fit:** Stage 8 capstone data discovery; Stage 2/3 practice on unfamiliar files.

### 7. UCI Machine Learning Repository - Stage 6 classics

- **What:** benchmark ML datasets (iris is built into R and used by Module 23; UCI hosts many more at `https://archive.ics.uci.edu/`).
- **License:** per-dataset, predominantly open research licenses - check each dataset's page.
- **Course fit:** Stage 6 classification/clustering exercises beyond the in-repo data.

---

## C. Rules for adding a source to this catalog

1. Verify the license on the source's own page (not a third-party summary) and quote it in the entry.
2. Confirm the access route works (API response shape or download URL) and record it precisely.
3. State limitations honestly: what the data cannot answer is part of the documentation.
4. Add a fetch script under `data/fetch_scripts/` for anything a module uses programmatically; the script must cache to a git-ignored folder and never commit raw downloads.
5. Update this catalog in the same PR as the module that introduces the source.
