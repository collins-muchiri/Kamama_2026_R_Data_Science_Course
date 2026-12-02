# Data - Portfolio Project 1 (Urban Traffic Analysis)

Sources, licenses and column dictionaries for every input. Complies with the repository-wide policy in `data/README.md` (open licenses only; large files fetched by script, not committed).

## 1. Road accident casualty records (2016-2017)

- **File (fetched by `scripts/01_fetch_data.R`):** `raw/kenya-accidents-database.xlsx`
- **Source:** Kenya Road Accidents database, HDX (https://data.humdata.org/dataset/kenya-road-accidents-database)
- **License:** Creative Commons Attribution International (CC BY)
- **Shape:** one sheet per year (`2016`: 378 casualty rows; `2017`: 740 casualty rows). Each row is one casualty record, not one crash: no crash identifier column exists.

### Common columns (both sheets)

| Column | Meaning | Known quirks |
|---|---|---|
| `TIME 24 HOURS` | crash time as a 24h number, e.g. `630` = 06:30 | numeric; edge values parse to hour 0 |
| `BASE/SUB BASE` | reporting base station | not used in analysis |
| `COUNTY` | county name, uppercase | joined to boundaries by title-cased name |
| `ROAD` | road/corridor name, free text | e.g. `MOMBASA-NAIROBI` |
| `PLACE` | locality along the road | free text |
| `BRIEF ACCIDENT DETAILS` | free-text description | used for the derived crash typology |
| `GENDER` | `M` / `F` | |
| `AGE` | victim age | 2017 sheet contains letter values (e.g. `A`); parsed to numeric with `NA` |
| `CAUSE CODE` | integer code | **no published legend ships with the file**; not used - the typology comes from the description text instead |
| `VICTIM` | road-user role (e.g. `PEDESTRIAN`, `PASSENGER`, `M/CYCLIST`) | |
| `NO.` | row sequence | |
| `Date DD/MM/YYYY` | date column | mixed encodings: Excel dates and text; parsed with `dmy()` then `mdy()` fallback |

### 2017-only extras

- `MV INVOLVED` (vehicle registration/description) and `NAME OF VICTIM` are present in 2017 only; both are ignored to keep sheets comparable. `NAME OF VICTIM` is never published in outputs.
- Two unnamed trailing columns exist in 2017, one holding a second datetime whose role the source does not explain; treated as metadata and ignored. The 2016 trailing column contains a stray source comment.

## 2. County boundaries (admin level 1)

- **Files:** `raw/ken_admin_boundaries/ken_admin1.geojson` (plus sibling admin levels in the same zip)
- **Source:** Kenya - Subnational Administrative Boundaries (COD-AB), HDX (https://data.humdata.org/dataset/cod-ab-ken)
- **License:** Creative Commons Attribution for Intergovernmental Organisations (CC BY-IGO)
- **Shape:** 47 Polygon features; fields used: `adm1_name`, `adm1_pcode`, `area_sqkm`, `center_lat`, `center_lon`. Boundary validity date: 2019-10-31 (version v01).

## 3. County population (2019 census)

- **File:** `raw/ken_admpop_adm1_2019.csv`
- **Source:** Kenya - Subnational Population Statistics (COD-PS), HDX (https://data.humdata.org/dataset/cod-ps-ken)
- **License:** Creative Commons Attribution for Intergovernmental Organisations (CC BY-IGO)
- **Columns used:** `ADM1_NAME`, `ADM1_PCODE`, `T_TL` (total persons). 47 rows, one per county; the file also carries sex/age-band splits that this project does not use.

## 4. Nairobi road network (fetched, never committed)

- **File:** `raw/nairobi_roads_osm.gpkg` (written by `scripts/01_fetch_data.R`)
- **Source:** OpenStreetMap via the Overpass API through the `osmdata` package; bounding box 36.65E, 1.45S, 37.10E, 1.16N
- **License:** Open Database License (ODbL)
- **Fields kept:** `highway` (road class), `name`, `maxspeed`, `lanes`. Expected order of magnitude: 10^5 line features across the eleven retained classes.
