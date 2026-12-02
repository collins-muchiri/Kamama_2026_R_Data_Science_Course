# Portfolio Project 2 - Climate and Drought Intelligence for Kenya

**County-centroid climate analysis using a consistent ERA5 reanalysis series: 1980–2025 daily precipitation and temperature, SPI-12 drought metrics, temperature trends and reference-period hot-day indicators.**

## Decision questions

1. How has annual precipitation varied and trended across Kenya's 47 county centroids?
2. How frequently did valid 12-month periods meet the SPI-12 moderate drought threshold (<= -1) or severe threshold (<= -2)?
3. How do complete annual rainfall totals in 2016–2025 compare with the 1981–2010 reference period?
4. How has daily mean temperature changed, and how frequent were days whose maximum temperature exceeded a county- and calendar-month-specific 90th percentile threshold?

## Data inputs and provenance

| Input | Source | Coverage | Licence / notes |
|---|---|---|---|
| Daily precipitation and 2 m temperature | [Open-Meteo Historical Weather API](https://open-meteo.com/en/docs/historical-weather-api), model pinned to ERA5 | 1980-01-01 to 2025-12-31 at 47 county centroids | CC BY 4.0; attribute Open-Meteo and identify ERA5 |
| Kenya county boundaries | [HDX COD-AB](https://data.humdata.org/dataset/cod-ab-ken) | 47 county polygons | CC BY-IGO as reported by HDX |

The daily dataset is fetched and cached as `data/tidy/daily-climate-county-centroids_open-meteo-era5_1980-2025.csv`; it is not committed. The fetcher requests daily precipitation and mean/maximum/minimum 2 m temperature, sets `models=era5`, and uses the Africa/Nairobi timezone.

ERA5 is a reanalysis product at approximately 0.25 degrees (about 25 km), not a network of station observations. Model selection is pinned because Open-Meteo recommends using ERA5 or ERA5-Land consistently for multi-decadal climate analysis. See [Open-Meteo model and variable documentation](https://open-meteo.com/en/docs/historical-weather-api).

## Analytical methods

### Completeness and calendar integrity

- Daily precipitation and temperature are checked separately for missing values.
- A month contributes a precipitation total only when at least 98% of its daily precipitation values are present.
- The county-month series is completed against the full 1980–2025 calendar before rolling calculations. Missing months remain explicit missing values; the rolling 12-month window cannot skip across a gap.
- An annual total or mean is only reported when at least 98% of expected daily observations for that county-year are valid. Completeness counts use non-missing measurements, not merely row counts.

### Drought: SPI-12

Monthly rainfall is summed over contiguous 12-calendar-month windows. For each county and calendar end-month, a zero-inflated gamma distribution is fitted by method of moments. Zero rainfall values use a mixed cumulative distribution. Missing windows remain missing; groups with insufficient valid history or too few positive observations return NA.

SPI-12 <= -1 is treated as moderate-or-worse drought, and SPI-12 <= -2 as severe drought. SPI is precipitation-only; it does not directly measure soil moisture, crop losses, water access or household food insecurity.

### Temperature and hot-day indicators

- County annual mean temperature is calculated from valid daily 2 m mean temperature.
- A hot day is defined as daily maximum temperature exceeding the county's 90th percentile for the same calendar month during 1981–2010.
- Recent hot-day frequency is the average annual percentage of observed days exceeding that fixed threshold during 2016–2025.
- The q90 measure is a relative statistical indicator, not a health warning standard or universal physiological heat-stress threshold.

### Trend and reference comparisons

- Rainfall and temperature monotonic trends use Spearman rank correlation between year and annual values.
- Rainfall totals are compared between 1981–2010 (30-year reference) and 2016–2025 (recent 10-year period).
- County-wise p-values are exploratory; multiple-comparison adjustment and causal attribution are outside this project.

## Generated outputs

- `data/tidy/county_annual_climate.csv`
- `data/tidy/county_rainfall_trends.csv`
- `data/tidy/county_drought_metrics.csv`
- `data/tidy/county_baseline_vs_recent.csv`
- `data/tidy/spi12_monthly.csv`
- `data/tidy/county_temperature_trends.csv`
- `data/tidy/county_hot_day_trends.csv`
- `outputs/fig1_rainfall_trend_map.png` through `fig6_recent_hot_day_frequency_map.png`
- `outputs/key_findings.csv`

## Reproduction

Run from this project directory:

```r
install.packages(c("sf", "httr2", "dplyr", "tidyr", "zoo", "lubridate", "ggplot2"))
source("scripts/01_fetch_data.R")
source("scripts/02_analysis.R")
source("scripts/03_visualize_report.R")
```

The first fetch makes 47 API requests and may take several minutes. Subsequent runs reuse the cached CSV. To refresh the fixed snapshot, change `end_date` and update this README and provenance record; do not silently extend the range.

## Interpretation limits

- A centroid represents one grid-cell location, not climate conditions throughout an entire county. This is especially consequential for large and topographically diverse counties.
- ERA5 is gridded reanalysis. Validate important conclusions against Kenya Meteorological Department station data or an independent gridded product such as NASA POWER; differences between products are uncertainty, not a reason to select whichever result looks stronger.
- SPI is precipitation-only and its fitted reference distribution may be affected by non-stationarity and changes in rainfall seasonality.
- The q90 hot-day measure is relative to each county's calendar-month reference distribution. It is not an absolute heat-risk threshold and does not include humidity, exposure, vulnerability or nighttime recovery.
- County averages can conceal local extremes. Do not use these maps for household-level, clinical or operational allocation decisions without additional evidence.

## Attribution

Weather data by [Open-Meteo.com](https://open-meteo.com/), based on ERA5; county boundaries by HDX COD-AB. See [data/README.md](data/README.md) for exact licences and attributions.
