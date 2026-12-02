# Data - Portfolio Project 1 (Urban Traffic Analysis)

Sources, licences, file locations and column dictionaries for project inputs. Large downloads are fetched by script and are not committed.

## 1. Road accident casualty records (2016–2017)

- **File:** `raw/kenya-accidents-database.xlsx` (downloaded by `scripts/01_fetch_data.R`).
- **Source:** [Kenya Road Accidents database, HDX](https://data.humdata.org/dataset/kenya-road-accidents-database).
- **Licence:** CC BY as reported in the source dataset metadata; re-check the current HDX page before reuse.
- **Grain:** one row per casualty record, not one row per collision. No crash identifier is provided.

Common fields include `TIME 24 HOURS`, `COUNTY`, `ROAD`, `PLACE`, `BRIEF ACCIDENT DETAILS`, `GENDER`, `AGE`, `VICTIM`, and `Date DD/MM/YYYY`. Date formats are mixed; age has non-numeric entries; the cause-code integers have no accompanying legend in the source file. Victim names are not used in outputs.

## 2. County boundaries (admin level 1)

- **File:** `raw/ken_admin_boundaries/ken_admin1.geojson`.
- **Source:** [Kenya COD-AB, HDX](https://data.humdata.org/dataset/cod-ab-ken).
- **Licence:** CC BY-IGO, as reported by HDX.
- **Shape:** 47 county polygons; fields include `adm1_name`, `adm1_pcode`, `area_sqkm`, `center_lat`, `center_lon`.

## 3. County population (2019 census)

- **File:** `raw/ken_admpop_adm1_2019.csv`.
- **Source:** [Kenya COD-PS, HDX](https://data.humdata.org/dataset/cod-ps-ken).
- **Licence:** CC BY-IGO, as reported by HDX.
- **Fields used:** `ADM1_NAME`, `ADM1_PCODE`, `T_TL` (total population).
- **Interpretation:** a 2019 population denominator is used with 2016–2017 casualty counts; this is a crude population-normalised rate, not traffic exposure risk.

## 4. Nairobi road network

- **File:** `raw/nairobi_roads_osm.gpkg` (fetched by the OSM query).
- **Source:** [OpenStreetMap](https://www.openstreetmap.org/) via Overpass / `osmdata`.
- **Licence:** Open Database Licence (ODbL); provide attribution to OpenStreetMap contributors.
- **Fields kept:** `highway`, `name`, `maxspeed`, `lanes`, geometry. OSM tagging completeness varies.

## 5. KNBS national annual traffic summary (2021–2025)

- **File:** `reference/knbs_2026_economic_survey_traffic_summary.csv` (compact table transcription included in the repository).
- **Source:** Kenya National Bureau of Statistics (KNBS). (2026). *Economic Survey 2026*. Table 13.6(a), printed page 304. [Official PDF](https://www.knbs.or.ke/wp-content/uploads/2026/04/2026-Economic-Survey.pdf).
- **Original table source:** National Police Service, Traffic Department.
- **Licence:** Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0), as identified in the KNBS repository record. This is a non-commercial source extract; the course's MIT code licence does not override it. Review the [licence](https://creativecommons.org/licenses/by-nc/4.0/) and KNBS report terms before redistribution or commercial use.
- **Attribution:** "Source: Kenya National Bureau of Statistics (KNBS), Economic Survey 2026, Table 13.6(a), p.304; underlying source: National Police Service, Traffic Department."
- **Fields:** `year`, `reported_accidents`, `persons_killed_or_injured`, `killed`, `seriously_injured`, `slightly_injured`, `provisional`.
- **Coverage:** national annual totals, 2021–2025; 2025 is provisional.
- **Use:** a separate aggregate context series. Do not join it to the 2016–2017 casualty micro-records or allocate national totals to counties.
