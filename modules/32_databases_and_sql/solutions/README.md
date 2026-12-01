# Module 32 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Setup used by every solution:

```r
library(DBI)
library(RSQLite)

source(file.path("data", "gapminder", "load_data.R"))

con <- dbConnect(RSQLite::SQLite(), ":memory:")
dbWriteTable(con, "gapminder", gapminder)
```

## Exercise 1 - The five richest countries in 2007

```r
top5 <- dbGetQuery(con, "
  SELECT country, gdpPercap
  FROM gapminder
  WHERE year = 2007
  ORDER BY gdpPercap DESC
  LIMIT 5
")

top5
#> 5 rows, highest income per person first (computed)

top10 <- dbGetQuery(con, "
  SELECT country, gdpPercap
  FROM gapminder
  WHERE year = 2007
  ORDER BY gdpPercap DESC
  LIMIT 10
")

top5$country %in% top10$country[1:5]
#> all TRUE: the same five countries, in the same order

top5_named <- dbGetQuery(con, "
  SELECT country, gdpPercap AS income_per_person
  FROM gapminder
  WHERE year = 2007
  ORDER BY gdpPercap DESC
  LIMIT 5
")

names(top5_named)
#> "country" "income_per_person": the AS alias travels back
```

Explanation: `ORDER BY ... DESC` sorts biggest-first and `LIMIT` keeps only the first N rows, so the engine never returns more than you asked for; `AS` renames the computed column in the returned data frame.

## Exercise 2 - Mean life expectancy in Africa, year by year

```r
africa_by_year <- dbGetQuery(con, "
  SELECT year,
         AVG(lifeExp)   AS mean_life_exp,
         MAX(gdpPercap) AS max_gdp_percap
  FROM gapminder
  WHERE continent = 'Africa'
  GROUP BY year
  ORDER BY year
")

nrow(africa_by_year)
#> 12: 1952, 1957, ..., 2007 - one row per observation year

head(africa_by_year, 3)
tail(africa_by_year, 3)
```

Explanation: `WHERE` picks the African rows before any grouping, `GROUP BY year` collapses each year's rows into one group, and the aggregates summarize each group; adding `MAX(gdpPercap)` adds a column, not a row, so the row count stays at 12.

## Exercise 3 - Counting countries per continent with HAVING

```r
dbGetQuery(con, "
  SELECT continent, COUNT(DISTINCT country) AS n_countries
  FROM gapminder
  GROUP BY continent
  HAVING COUNT(DISTINCT country) > 10
  ORDER BY n_countries DESC
")
#> one row per continent that passes the 10-country test,
#> largest first; Oceania drops out because its only countries
#> in the table are Australia and New Zealand
```

Explanation: `WHERE` runs before the groups exist, so an aggregate such as `COUNT(DISTINCT country)` has nothing to count there; `HAVING` runs after the groups are built, which is exactly the filter this question needs.

## Exercise 4 - Joining the ISO3 lookup

```r
iso3_lookup <- data.frame(
  country = c("Kenya", "Uganda", "Tanzania", "Rwanda", "Burundi", "Ethiopia"),
  iso3    = c("KEN",   "UGA",    "TZA",      "RWA",    "BDI",    "ETH")
)

dbWriteTable(con, "iso3_lookup", iso3_lookup)

dbListTables(con)
#> "gapminder" "iso3_lookup"

east_africa_2007 <- dbGetQuery(con, "
  SELECT g.country, l.iso3, g.lifeExp, g.gdpPercap
  FROM gapminder AS g
  JOIN iso3_lookup AS l
    ON g.country = l.country
  WHERE g.year = 2007
  ORDER BY g.lifeExp DESC
")

nrow(east_africa_2007)
#> 6: every lookup country matched exactly once

missing_code <- dbGetQuery(con, "
  SELECT g.country, g.continent, g.lifeExp
  FROM gapminder AS g
  LEFT JOIN iso3_lookup AS l
    ON g.country = l.country
  WHERE g.year = 2007 AND l.iso3 IS NULL
")

nrow(missing_code)
#> 136: 142 countries minus the 6 with codes
```

Explanation: the INNER JOIN keeps only countries present in both tables; the LEFT JOIN keeps every gapminder row and fills the ISO3 column with NULL where no lookup row matches, so `l.iso3 IS NULL` selects exactly the countries the lookup does not cover.

## Exercise 5 - Parameterized queries

```r
my_country <- "Uganda"

pop_path <- dbGetQuery(con, "
  SELECT year, pop
  FROM gapminder
  WHERE country = ?
", params = list(my_country))

nrow(pop_path)
#> 12: every country has every observation year

one_row <- dbGetQuery(con, "
  SELECT country, year, lifeExp, pop, gdpPercap
  FROM gapminder
  WHERE country = ? AND year = ?
", params = list("Tanzania", 1972))

nrow(one_row)
#> 1: the panel is complete, so every country-year pair exists

# Answer to step 3: with paste0(), the typed text closes the
# string quote, adds a second statement such as DROP TABLE
# gapminder, and comments out the rest - the database could be
# destroyed. params = list() sends the text as a VALUE that
# simply fails to match any country, so hostile input can never
# become executable SQL.
```

Explanation: parameters travel separately from the SQL text, so the driver treats the input as data to compare, never as code to execute.

## Exercise 6 - From dplyr to dbplyr and back

```r
library(dplyr)
library(dbplyr)

gapminder |>
  filter(year == 2007) |>
  group_by(continent) |>
  summarise(mean_gdp = mean(gdpPercap), .groups = "drop")

gap_db <- tbl(con, "gapminder")

lazy_means <- gap_db |>
  filter(year == 2007) |>
  group_by(continent) |>
  summarise(mean_gdp = mean(gdpPercap), .groups = "drop")

lazy_means |> show_query()
#> the generated SQL, with WHERE year = 2007, GROUP BY continent
#> and AVG(gdpPercap) in it (exact text varies with dbplyr version)

sql_means <- dbGetQuery(con, "
  SELECT continent, AVG(gdpPercap) AS mean_gdp
  FROM gapminder
  WHERE year = 2007
  GROUP BY continent
")

comparison <- all.equal(
  dplyr::arrange(as.data.frame(collect(lazy_means)), continent),
  dplyr::arrange(sql_means, continent)
)

comparison
#> TRUE when both routes agree on all five continent means

dbDisconnect(con)
```

Explanation: the lazy pipeline computes nothing until `collect()`; `show_query()` reveals the SQL your dplyr built, and the hand-written `dbGetQuery()` should agree with it row for row once both results are sorted by continent.

## Where to go next

Tick Module 32 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 33.
