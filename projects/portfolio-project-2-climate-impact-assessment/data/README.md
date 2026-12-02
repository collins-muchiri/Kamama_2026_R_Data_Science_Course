# Data - Portfolio Project 2 (Climate and Drought Intelligence)

This file records source, licence, fields, transformations and limitations. Large climate files are fetched and cached locally; do not commit the full daily extract.

## 1. Daily ERA5 climate data, 1980–2025, county centroids

- **Runtime file:** `data/tidy/daily-climate-county-centroids_open-meteo-era5_1980-2025.csv`.
- **Source:** [Open-Meteo Historical Weather API](https://open-meteo.com/en/docs/historical-weather-api), endpoint `https://archive-api.open-meteo.com/v1/archive`.
- **Model:** explicitly pinned to `era5`; do not use the API's default Best Match when constructing a multi-decadal trend series.
- **Licence:** CC BY 4.0; attribute "Weather data by Open-Meteo.com" and identify ERA5.
- **Coverage:** 1980-01-01 through 2025-12-31; 47 county centroid points; one row per county-day (expected 16,802 dates x 47 = 789,694 rows).
- **Timezone:** `Africa/Nairobi`.
- **Fields:** `county`, `adm1_pcode`, `date`, `precip_mm` (daily precipitation sum, mm), `temp_mean_c`, `temp_max_c`, and `temp_min_c` (daily 2 m temperatures, degrees Celsius).
- **Spatial support:** the boundary file's centre coordinates; missing coordinates fall back to a centroid calculated in projected UTM 37N then transformed to WGS84.

The fetcher checks date coverage and caches the response. A newly downloaded snapshot must be accompanied by an updated retrieval/end-date record and regenerated analysis.

## 2. County boundaries (admin level 1)

- **File:** `data/raw/ken_admin_boundaries/ken_admin1.geojson`.
- **Source:** [Kenya Subnational Administrative Boundaries (COD-AB), HDX](https://data.humdata.org/dataset/cod-ab-ken).
- **Licence:** CC BY-IGO as reported by the dataset page.
- **Fields:** `adm1_name`, `adm1_pcode`, `center_lat`, `center_lon`; geometry is used for maps.
- **Limitations:** a centroid is a simplified point representation and cannot describe within-county climate gradients.

## 3. Generated outputs

| Output | Grain | Definition |
|---|---|---|
| `county_annual_climate.csv` | county-year | Annual precipitation/temperature summaries with valid-day counts and 98% completeness gate |
| `county_rainfall_trends.csv` | county | Spearman trend for complete annual precipitation totals |
| `county_drought_metrics.csv` | county | Share of valid SPI-12 months <= -1 and count <= -2 |
| `county_baseline_vs_recent.csv` | county | Annual precipitation mean: 2016–2025 versus 1981–2010 |
| `spi12_monthly.csv` | county-month | Monthly total, rolling 12-calendar-month sum and SPI-12; gaps remain NA |
| `county_temperature_trends.csv` | county | Annual mean temperature trend and 2016–2025 versus 1981–2010 difference |
| `county_hot_day_trends.csv` | county | Mean 2016–2025 share of days above county/month q90 calculated for 1981–2010 |

## 4. Interpretation and validation

ERA5 is reanalysis, not station data. A county centroid represents the nearby grid cell, not every part of the county. Cross-check major findings with Kenya Meteorological Department station observations where accessible and compare against [NASA POWER](https://power.larc.nasa.gov/) as a sensitivity analysis. Do not splice products into one uninterrupted series without a documented harmonisation method.
