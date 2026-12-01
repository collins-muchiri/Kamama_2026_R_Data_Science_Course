# Module 32 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Setup - run this block once at the top of `exercises.R`; it recreates the lesson's in-memory database:

```r
library(DBI)
library(RSQLite)

source(file.path("data", "gapminder", "load_data.R"))

con <- dbConnect(RSQLite::SQLite(), ":memory:")
dbWriteTable(con, "gapminder", gapminder)

dbListTables(con)
#> "gapminder"
```

## Exercise 1 - The five richest countries in 2007 (Easy)

1. Write one `dbGetQuery()` call that returns `country` and `gdpPercap` for the year 2007, sorted from highest to lowest income per person, keeping only the first 5 rows.
2. Re-run the query with `LIMIT 10` and check that the five countries from step 1 still hold the first five positions.
3. Give the `gdpPercap` column the alias `AS income_per_person` and confirm the alias arrives as the column name of the returned data frame.

## Exercise 2 - Mean life expectancy in Africa, year by year (Medium)

1. Write a query that returns one row per year with the average `lifeExp` of the African countries observed in that year, aliased as `mean_life_exp`, ordered from 1952 to 2007.
2. Check that the result has 12 rows, one per observation year.
3. Extend the query with a second aliased aggregate, `MAX(gdpPercap) AS max_gdp_percap`, and think about why the row count does not change.

## Exercise 3 - Counting countries per continent with HAVING (Medium)

1. Write a query that counts the DISTINCT countries per continent across the whole table.
2. Add a `HAVING` clause so that only continents with more than 10 countries survive, ordered from most countries to fewest.
3. In a comment, explain why Oceania drops out, and why `WHERE COUNT(DISTINCT country) > 10` could never work even if its syntax were allowed.

## Exercise 4 - Joining the ISO3 lookup (Medium)

1. Build the lesson's `iso3_lookup` data frame and add a sixth row: Ethiopia with the ISO3 code "ETH". Write it to the database with `dbWriteTable()` and confirm it appears in `dbListTables(con)`.
2. INNER JOIN `gapminder` to `iso3_lookup` and return the ISO3 code, `lifeExp`, and `gdpPercap` for the year 2007, ordered by `lifeExp` from longest to shortest. Check that 6 rows come back.
3. Re-run the join as a LEFT JOIN filtered to `l.iso3 IS NULL` and `g.year = 2007`. Check that it returns 136 rows - the 2007 observations of every country that has no entry in the lookup.

## Exercise 5 - Parameterized queries (Easy)

1. Write a one-parameter query that returns `year` and `pop` for a country of your choice, passing the country name through `params = list()`.
2. Write a two-parameter query (country and year) that returns all three gapminder measurements for exactly one row, and check that it comes back with 1 row.
3. In a comment, answer in one or two sentences: if the same country filter were built with `paste0()` and a user typed `Kenya'; DROP TABLE gapminder; --`, what could the attacker achieve, and why does `params = list()` make it impossible?

## Exercise 6 - From dplyr to dbplyr and back (Hard)

1. Load `dplyr` and `dbplyr`, then start from this pipeline on the in-memory data frame:

```r
gapminder |>
  filter(year == 2007) |>
  group_by(continent) |>
  summarise(mean_gdp = mean(gdpPercap), .groups = "drop")
```

2. Build the lazy table with `gap_db <- tbl(con, "gapminder")`, translate the same pipeline to run against `gap_db`, and use `show_query()` to print the SQL that dbplyr generates.
3. Before reading the generated SQL too closely, write the equivalent query yourself with `dbGetQuery()`. Then `collect()` the lazy result and check that both routes return the same five continents with the same means - arrange both by `continent` first, because GROUP BY output order is not guaranteed.
4. Close the connection with `dbDisconnect()`.
