# Gapminder: life expectancy, GDP per capita and population, 1952-2007

The course's primary real-world dataset. Every continent, 142 countries, 12 five-year steps from 1952 to 2007. Small enough to hold in your head, rich enough for cleaning, reshaping, EDA, regression and clustering.

| Property | Value |
| --- | --- |
| File | `gapminder_gapminder-org_2007.csv` |
| Rows x cols | 1704 x 6 |
| Source | gapminder.org data compiled by Jennifer Bryan, https://github.com/jennybc/gapminder (`inst/extdata/gapminder.tsv`) |
| License | Creative Commons Attribution 3.0 (CC-BY) |
| Original sources | gapminder.org; underlying figures from UN Population Division, WHO and the World Bank |
| Used in modules | 03, 05, 08, 12, 13, 15, 16, 17, 18, 19, 20, 21, 25, 26, 35 |

## Column dictionary

| Column | Type | Description |
| --- | --- | --- |
| `country` | character | 142 country names, one factor level per country |
| `continent` | character | Africa, Americas, Asia, Europe, Oceania |
| `year` | numeric | 1952, 1957, ..., 2007 (steps of 5) |
| `lifeExp` | numeric | life expectancy at birth, years |
| `pop` | numeric | population, absolute count |
| `gdpPercap` | numeric | GDP per capita in USD, adjusted for inflation (PPP-adjusted 2007 dollars) |

## Known quirks worth teaching

- `gdpPercap` spans three orders of magnitude: always consider `log10()` before correlations or regression.
- `pop` is absolute, not per million - values reach 1.3 billion (China).
- Country names are consistent across years; there are no missing values anywhere in the file.
- The data stop at 2007. For current figures use the World Bank API (Module 31).

## Canonical load

```r
gapminder <- readr::read_csv(here::here("data", "gapminder", "gapminder_gapminder-org_2007.csv"))
```

Or simply `source("data/gapminder/load_data.R")`. On first use, `load_data.R` fetches the file from the canonical source above and caches it in this folder, so the course works offline after the first run.
