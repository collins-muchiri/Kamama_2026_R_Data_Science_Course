# Portfolio Project 1 - Urban Traffic Analysis

**Kenya road-safety intelligence: historical casualty micro-records, a recent official national trend, county context, and an OpenStreetMap Nairobi network case study.**

## Decision questions

1. How were casualty records distributed across counties in the 2016-2017 HDX source period?
2. Which road names, road-user roles and times appear most frequently in those records?
3. How did the official national counts of reported accidents and people killed or injured change from 2021 to 2025?
4. What does the mapped Nairobi road network look like by OSM road class?

## Data inputs

| Input | Source | Period / grain | Licence | Role |
|---|---|---|---|---|
| Road accident casualty records | [HDX Kenya Road Accidents database](https://data.humdata.org/dataset/kenya-road-accidents-database) | 2016-2017; one row per casualty record | CC BY (verify current source page) | Historical record-level analysis |
| County boundaries | [HDX COD-AB](https://data.humdata.org/dataset/cod-ab-ken) | 47 county polygons | CC BY-IGO | Geographic context |
| County population | [HDX COD-PS](https://data.humdata.org/dataset/cod-ps-ken) | 2019 county population | CC BY-IGO | Population denominator |
| Nairobi road network | [OpenStreetMap](https://www.openstreetmap.org/) via Overpass | OSM road features | ODbL | Network structure case study |
| National annual road traffic summary | [KNBS Economic Survey 2026](https://www.knbs.or.ke/wp-content/uploads/2026/04/2026-Economic-Survey.pdf) | 2021-2025; national annual aggregates | CC BY-NC 4.0 | Recent official context, Table 13.6(a), p.304 |

The compact KNBS summary is stored in `data/reference/knbs_2026_economic_survey_traffic_summary.csv` with its source, page, attribution and licence recorded in `data/README.md`. The 2025 values are provisional.

## Analytical design and separation of sources

The historical HDX file is a casualty-level dataset: each row represents a person recorded as a casualty, not necessarily one unique crash. It does not provide a reliable crash identifier or coordinates. County rates are casualty-record counts divided by 2019 population, multiplied by 100,000. They are **not** exposure-adjusted road-risk rates and do not account for vehicle-kilometres, traffic volume, reporting differences or population change.

The KNBS table is a national annual aggregate for 2021-2025. It is not at the same unit of analysis or period as the HDX casualty micro-records. The two sources are therefore analysed separately: the national trend is not joined to the 2016-2017 file or disaggregated by county.

## Outputs

- County-level historical casualty record rate per 100,000 residents (2016-2017).
- Top roads by historical casualty-record count.
- Hour-of-day profile by recorded road-user category.
- Nairobi OSM road length by road class.
- National annual trend in reported accidents, persons killed, seriously injured and slightly injured (2021-2025), with the provisional year identified.
- A generated `outputs/key_findings.csv` file, computed by scripts.

## Reproduction

Run from this project directory:

```r
install.packages(c("sf", "osmdata", "readxl", "httr2", "dplyr",
                   "stringr", "lubridate", "tidyr", "ggplot2"))
source("scripts/01_fetch_data.R")
source("scripts/02_clean_analyse.R")
source("scripts/03_visualize_report.R")
```

Large HDX and OSM inputs are fetched and cached under `data/raw/`; do not commit them. The small KNBS summary is included as a compact, attributed reference extract. The KNBS source is CC BY-NC 4.0 and is not covered by the course's MIT code licence.

## Limitations and responsible interpretation

- HDX crash records cover 2016-2017; they do not describe present-day traffic conditions.
- Records count casualties, not distinct crashes. A single crash may produce multiple casualty rows.
- County joins are based on text names; records that do not match are reported and excluded from population rates.
- The county denominator is the 2019 census population; the resulting rate is a crude historical population rate, not a road-exposure risk estimate.
- The source lacks coordinates, so county-level maps are choropleths of aggregated records, not point-density or road-segment crash maps.
- KNBS national totals are a separate series, and 2025 is provisional. National totals cannot be allocated to counties using this dataset.
- OSM completeness and feature tagging vary; the downloaded road network is not a validated crash-risk model.
- Correlation and descriptive patterns do not establish causes. Policy or engineering intervention decisions require current police, health, road-authority and exposure data.

## Interview talking points

- Joining historical casualty records to county boundaries and population with transparent unit-of-analysis caveats.
- Distinguishing casualty counts, population-normalised rates and exposure-adjusted risk.
- Comparing a historical micro-record source with a recent official aggregate without making an invalid join.
- Building a cached, reproducible OSM network extraction and reporting its coverage limitations.
