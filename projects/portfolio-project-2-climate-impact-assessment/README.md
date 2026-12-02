# Portfolio Project 2 - Climate Change Impact Assessment

**45 years of daily precipitation across Kenya's 47 counties, distilled into drought indices, rank-based trend tests and county-level maps for climate adaptation planning.**

## Project Overview

### The real-world problem

Kenya's economy and food security track its rainfall. Drought cycles hit the arid and semi-arid lands (ASAL) repeatedly, and county governments plus agencies such as NDMA need local, quantified evidence of long-term change - not a national average. This project builds that evidence base from open data and answers four questions:

1. Is annual rainfall trending up or down in each county, and is the trend statistically supported?
2. How often does each county enter drought conditions (12-month SPI at or below -1, and severe at -2)?
3. How does the recent decade (2015-2024) compare against the 1980-1999 baseline?
4. Where are the drought-prone counties on the map, for adaptation prioritisation?

### Data inputs (all openly licensed, all verified live sources)

| Input | Source | License | Role |
|---|---|---|---|
| Daily precipitation, 1980-2024, 47 county centroids (772,539 rows) | Open-Meteo ERA5 archive API | CC BY 4.0 | Climate observations |
| County boundaries, 47 polygons (COD-AB, admin level 1) | HDX | CC BY-IGO | Spatial framework + centroids |

### Headline outputs

1. County choropleth: Spearman rank trend of annual rainfall, 1980-2024.
2. County choropleth: share of scored months in moderate drought (SPI-12 <= -1).
3. Baseline vs recent-decade change map (percent difference in mean annual rainfall).
4. Twelve-month rolling rainfall series for selected ASAL counties (Turkana, Marsabit, Garissa, Kitui, Makueni) against highland references (Nyeri, Kiambu).
5. A computed key-findings table: strongest drying, strongest wetting, most drought-prone, largest baseline-to-recent decline.

### Honest limitations (stated up front)

- ERA5 reanalysis estimates weather from physical models; it is not station gauge data. County-level conclusions should be cross-checked against national weather-service station records before policy use.
- Each county is represented by its centroid; large counties (Turkana is Kenya's largest by area) contain several microclimates, so the centroid abstraction smooths real internal gradients.
- SPI assumes the fitted distribution is stationary; a shifting mean slowly moves the index baseline, which is why trend tests and baseline comparisons accompany it rather than being replaced by it.
- Centroid coordinates come from the boundary file's own centre fields, with a geometric-centroid fallback for any missing values.

## Technical Details

### Pipeline

```text
scripts/01_fetch_data.R       download + verify county boundaries; fetch 45 years of
                              daily precipitation for 47 centroids from Open-Meteo (cached)
scripts/02_analysis.R         monthly aggregation with completeness checks, SPI-12 via
                              zero-inflated gamma (method of moments), Spearman trend
                              tests, drought frequency, baseline vs recent comparison
scripts/03_visualize_report.R county choropleths, drought series, computed key findings
```

Folders: `data/raw/` (boundary download, never committed), `data/tidy/` (fetched climate CSV + analysis tables), `outputs/` (figures and findings). Every script runs top to bottom in a fresh session with relative paths. The precipitation fetch is cached: 47 HTTP requests spaced 0.6 s apart, roughly 5 minutes on first run; re-runs reuse the CSV and skip the network entirely.

### Methods, briefly

- **SPI-12.** For each county, monthly precipitation is accumulated into 12-month rolling sums (`zoo::rollsumr`). For each end-month (January..December), a gamma distribution is fitted by method of moments to non-zero values; zeros are handled with the standard mixed CDF (q + (1 - q) * pgamma), and SPI is the normal quantile of that CDF. Groups with fewer than 20 years or fewer than 5 non-zero years return NA rather than a misleading fit.
- **Trend test.** Spearman rank correlation between year and annual rainfall per county (robust to skew and outliers), reported with its p-value; years with fewer than 360 observed days are excluded.
- **Drought frequency.** Percentage of scored months at SPI-12 <= -1 (moderate or worse) and count of months at <= -2 (severe or worse).
- **Baseline comparison.** Mean annual rainfall 1980-1999 vs 2015-2024, expressed as percent change.

### Stack

`sf` (geometry, centroids, projection), `httr2` (HTTP with retries), `dplyr`/`tidyr`/`lubridate` (wrangling), `zoo` (rolling sums), `ggplot2` (viridis scales throughout).

### Reproduction

```r
install.packages(c("sf", "httr2", "dplyr", "tidyr", "zoo", "lubridate", "ggplot2"))
# from this project folder:
source("scripts/01_fetch_data.R"); source("scripts/02_analysis.R"); source("scripts/03_visualize_report.R")
```

No simulated randomness anywhere in the pipeline; results are deterministic given the same fetch date.

### Data policy compliance

Follows the repository-wide policy in `data/README.md`: open licenses only, sources documented in this project's `data/README.md`, and the ~40 MB climate extract generated by script rather than committed.

### Interview talking points

- Turning a plain REST API into a 770,000-row analytical dataset with caching, retry logic and per-county completeness validation.
- Implementing SPI-12 from first principles - mixed zero-inflated gamma, method-of-moments fit, per-end-month calibration - instead of treating it as a black box.
- Choosing rank-based statistics for skewed rainfall data, and defending that choice.
- Honest spatial reasoning: what a centroid can and cannot represent for a county the size of Turkana.
