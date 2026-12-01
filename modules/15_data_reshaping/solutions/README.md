# Module 15 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Widen the population (Easy)

```r
library(tidyverse)

source(file.path("data", "gapminder", "load_data.R"))
gapminder <- tibble::as_tibble(gapminder) |>
  dplyr::mutate(
    country   = as.character(country),
    continent = as.character(continent)
  )

pop_wide <- gapminder |>
  dplyr::select(country, year, pop) |>
  tidyr::pivot_wider(
    names_from  = year,
    values_from = pop,
    names_glue  = "X{year}"
  )

nrow(pop_wide)
#> [1] 142

names(pop_wide)
#> "country", "X1952", "X1957", ... "X2007"
```

No grouping step is needed because gapminder is tidy: each country-year combination appears exactly once, so `country` alone is already a complete key, and every value has somewhere unique to go.

## Exercise 2 - Return to long form (Easy)

```r
pop_back <- pop_wide |>
  tidyr::pivot_longer(
    cols           = -country,
    names_to       = "year",
    names_prefix   = "X",
    values_to      = "pop",
    values_drop_na = TRUE
  ) |>
  dplyr::mutate(year = as.numeric(year))

stopifnot(
  nrow(pop_back) == 1704,
  sum(pop_back$pop) == sum(gapminder$pop)
)
```

The row count returns to 1704 and the sums match because the round trip moved every value without computing anything: gapminder has no missing values, so `values_drop_na` removed nothing, and the total population is a checksum that any lost or duplicated row would break.

## Exercise 3 - Split every submission id (Medium)

```r
library(readr)

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)

binti_ids <- binti |>
  tidyr::separate(
    submission_id,
    into   = c("org_prefix", "submission_number"),
    sep    = "-",
    remove = FALSE
  )

binti_ids |> dplyr::distinct(org_prefix)

max(as.numeric(binti_ids$submission_number))
```

The `submission_number` column stays zero-padded text because it is a character column: leading zeros are part of the label, not of a number, and `as.numeric()` drops them so the values can be compared and sorted numerically. Keep the padded text whenever the id will be displayed or joined, and convert only for arithmetic.

## Exercise 4 - Fill the enumerator grid (Medium)

```r
library(tidyverse)

visits <- tibble::tibble(
  county = c("Turkana", "Turkana", "Kilifi", "Garissa", "Garissa"),
  month  = c("2026-10", "2026-11", "2026-10", "2026-11", "2026-12"),
  visits = c(12, 8, 20, 6, 15)
)

visits_full <- visits |> tidyr::complete(county, month)
nrow(visits_full)
#> [1] 6   (2 counties x 3 months)

visits_filled <- visits_full |>
  dplyr::mutate(visits = tidyr::replace_na(visits, 0))

visits_filled |>
  dplyr::group_by(county) |>
  dplyr::summarise(total_visits = sum(visits), .groups = "drop")
#> Turkana 20, Kilifi 20, Garissa 21
```

The fill is honest because `complete()` created rows only for county-month combinations that the grid defines, and a month in which no visit was conducted truly has 0 visits - the blank is a structural absence, not an unknown measurement.

## Exercise 5 - ISO codes onto gapminder (Medium)

```r
iso3_lookup <- tibble::tribble(
  ~country,      ~iso3,
  "Kenya",       "KEN",
  "Uganda",      "UGA",
  "Tanzania",    "TZA",
  "Rwanda",      "RWA",
  "Burundi",     "BDI",
  "Ethiopia",    "ETH",
  "Somalia",     "SOM",
  "South Sudan", "SSD"
)

gap_ea <- gapminder |> dplyr::left_join(iso3_lookup, by = "country")

sum(is.na(gap_ea$iso3))
#> one NA per survey year for each unmatched country

gapminder |>
  dplyr::anti_join(iso3_lookup, by = "country") |>
  dplyr::distinct(country) |>
  nrow()
#> [1] 135   (142 gapminder countries minus the seven matched ones)
```

South Sudan appears in the lookup but has no gapminder rows because it became independent in 2011, after the gapminder window ends in 2007, so the join simply has nothing to match it against. A misspelled lookup name would behave the same way: its rows would never match, leaving `NA` codes for that country - which is exactly why the `anti_join()` check belongs before any joined analysis.

## Exercise 6 - A wide growth table (Hard)

```r
ea_wide <- gapminder |>
  dplyr::inner_join(iso3_lookup, by = "country") |>
  dplyr::select(country, year, gdpPercap) |>
  tidyr::pivot_wider(
    names_from  = year,
    values_from = gdpPercap,
    names_glue  = "X{year}"
  ) |>
  dplyr::mutate(growth = `X2007` / `X1952`) |>
  dplyr::arrange(dplyr::desc(growth))

ea_wide
```

The table has 7 rows, one per matched country, because `inner_join()` keeps only keys present on both sides and South Sudan is the one lookup country absent from gapminder. The ratio measures relative growth - how many times larger GDP per capita became - while a difference would measure absolute growth in dollars, and the two rankings can disagree.

## Exercise 7 - EAC versus the rest (Hard)

```r
eac_members <- tibble::tibble(
  country    = c("Kenya", "Uganda", "Tanzania", "Rwanda", "Burundi"),
  eac_member = TRUE
)

gap_eac <- gapminder |>
  dplyr::left_join(eac_members, by = "country") |>
  dplyr::mutate(eac_member = tidyr::replace_na(eac_member, FALSE))

eac_summary <- gap_eac |>
  dplyr::group_by(year, eac_member) |>
  dplyr::summarise(mean_life_exp = mean(lifeExp), .groups = "drop") |>
  tidyr::pivot_wider(names_from = eac_member, values_from = mean_life_exp)

eac_summary

stopifnot(
  nrow(eac_summary) == 12,
  sum(gap_eac$eac_member) == 60
)
```

The fill with `FALSE` is legitimate because the member table lists all EAC members exhaustively, so an unmatched country can only be a non-member - unlike a cash column, where a blank means unknown rather than zero. The summary has 12 rows (one per survey year) and 60 flagged rows (5 members x 12 years), and your written finding should read the `TRUE` and `FALSE` columns in 1952 and 2007 as two plain sentences.

## Where to go next

Tick Module 15 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 16.
