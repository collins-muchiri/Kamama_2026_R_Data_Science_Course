# Portfolio Project 1 - Urban Traffic Analysis

**Kenya road-safety intelligence built from open big data, with an OpenStreetMap network case study of Nairobi.**

## Project Overview

### The real-world problem

Road traffic injuries are a persistent public-health and planning problem in Kenya: national highways and dense urban streets produce casualties at rates that differ sharply across the 47 counties, and planners need spatial evidence rather than anecdotes. This project answers four concrete questions:

1. Where do crash casualties concentrate, and how does risk rank across counties once population size is accounted for?
2. Which roads and corridors recur most often in the national casualty record?
3. When are casualties most likely - by hour of day and by road-user type (pedestrian, passenger, motorcyclist)?
4. What does the Nairobi road network actually look like, as context for the roads the city planner reads about in the casualty tables?

### Data inputs (all openly licensed, all verified live sources)

| Input | Source | License | Role |
|---|---|---|---|
| Road accident casualty records, 2016-2017 (1,118 rows) | Kenya Road Accidents database on HDX | CC BY 4.0 | Outcome data |
| County boundaries, 47 polygons (COD-AB, admin level 1) | HDX | CC BY-IGO | Spatial framework |
| County population, 2019 census (COD-PS) | HDX | CC BY-IGO | Risk denominator |
| Nairobi road network (10^5-scale line features) | OpenStreetMap via `osmdata`/Overpass | ODbL | Network case study |

### Headline outputs

1. County choropleth: casualties per 100,000 residents, 2016-2017.
2. Top-15 high-casualty roads table and figure.
3. Hour-of-day x road-user-type casualty exposure profile.
4. Nairobi network map and length-by-road-class profile, with the county's most casualty-prone places listed.

### Honest limitations (stated up front)

- The crash database carries no GPS coordinates: casualties are joined to counties by name, not point-in-polygon. That constrains what can be claimed spatially.
- Each row is one casualty record. Without crash identifiers, row counts approximate casualty volume, not distinct crashes.
- Coverage is 2016-2017; results describe that period, not current traffic conditions.
- Cause codes appear as bare integers with no legend in the file, so the crash typology is derived from the free-text accident description.

## Technical Details

### Pipeline

```text
scripts/01_fetch_data.R        download + verify crash XLSX, boundaries, population;
                               extract the Nairobi road network from OSM (the big-data step)
scripts/02_clean_analyse.R     clean two differently-shaped sheets, derive crash typology,
                               join counties + population, build every analysis table
scripts/03_visualize_report.R  publish-ready figures + computed key findings
```

Folders: `data/raw/` (verified downloads, never committed), `data/tidy/` (analysis tables), `outputs/` (figures and findings). Every script runs top to bottom in a fresh session, uses relative paths only, and caches downloads so re-runs are cheap. Sanity gates (`stopifnot`) verify row counts and file sizes before any downstream step touches the data.

### Stack

`sf` (geometry, joins, projection to WGS84/UTM 37N), `osmdata` (live Overpass extraction), `readxl` (multi-sheet XLSX), `dplyr`, `stringr`, `lubridate`, `httr2` (HTTP with retries), `ggplot2` (viridis scales throughout).

### Reproduction

```r
install.packages(c("sf", "osmdata", "readxl", "httr2", "dplyr", "stringr", "lubridate", "ggplot2"))
# from this project folder:
source("scripts/01_fetch_data.R"); source("scripts/02_clean_analyse.R"); source("scripts/03_visualize_report.R")
```

Downloads take seconds; the Overpass query runs 2-6 minutes depending on network size. No simulated randomness exists anywhere in the pipeline, so results are deterministic given the same download dates.

### Data policy compliance

Follows the repository-wide policy in `data/README.md`: open licenses only, source + license + column dictionary recorded in this project's `data/README.md`, and the large network extract fetched by script rather than committed.

### Interview talking points

- Multi-source integration under real-world messiness: two XLSX sheets with different shapes, trailing unnamed columns, mixed date encodings, non-numeric age values.
- Normalization thinking: why per-capita rates reorder county rankings relative to raw counts, and which ranking answers which planning question.
- Big-data handling: streaming a live Overpass query and summarizing 10^5-scale vector features into decision-grade statistics.
- Spatial honesty: what name-based joins can and cannot claim versus point geocoding, and why the README says so explicitly.
