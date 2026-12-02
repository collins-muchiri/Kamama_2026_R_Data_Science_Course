# Module 32 - Databases and SQL from R

**Estimated time:** 3-6 hours
**Prerequisites:** Module 31 (Accessing APIs from R)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain the problems databases solve that data frames do not: memory limits, multiple users, and pushing queries to the data.
2. Connect R to SQLite with `dbConnect(RSQLite::SQLite(), ":memory:")`, write tables with `dbWriteTable()`, and read them back with `dbReadTable()`.
3. Write SELECT queries with WHERE filters, column aliases, and DISTINCT through `dbGetQuery()`.
4. Summarize with GROUP BY, COUNT, AVG, and HAVING, and answer top-N questions with ORDER BY ... DESC and LIMIT.
5. Join a small ISO3 lookup table inside SQL and explain when a join belongs in the database rather than in dplyr.
6. Use parameterized queries with `params = list()` and articulate the SQL-injection reason `paste()` must never build a query from user input.
7. Translate dplyr pipelines to SQL with dbplyr lazy tables (`tbl()`, `show_query()`, `collect()`) and close connections with `dbDisconnect()`.

## 1. Why a database at all

Three limits of in-memory data frames motivate everything in this module. Memory: a data frame must fit in RAM all at once, while a database queries data on disk and returns only the rows you asked for. Users: a data frame belongs to one R session, while a database serves many readers (and careful writers) at the same time. Queries: SQL lets you state WHAT you want, and the engine works out HOW - often faster than pulling everything into R and filtering by hand.

The bridge from R is DBI, the standard interface R uses to talk to databases, and RSQLite, the driver for SQLite: a complete database engine stored in a single file with no server to install. SQLite is the right first database for this course, and the DBI code you learn here transfers - point the same calls at Postgres or DuckDB by swapping the driver.

The running data is the gapminder panel you have used since Module 21, loaded exactly as before: `source(file.path("data", "gapminder", "load_data.R"))` gives a data frame of 1704 rows and 6 columns - country, continent, year, lifeExp, pop, gdpPercap - covering 142 countries across 5 continents for the years 1952-2007 in steps of 5.

## 2. Your first database: DBI and SQLite

```r
con <- dbConnect(RSQLite::SQLite(), ":memory:")

dbWriteTable(con, "gapminder", gapminder)

dbListTables(con)
#> "gapminder"

gap_from_db <- dbReadTable(con, "gapminder")

class(gap_from_db)   # "data.frame": a plain table came back
nrow(gap_from_db)    # 1704: the whole table crossed the connection
```

The `":memory:"` special path means the database lives in RAM and vanishes when the connection closes - perfect for practice. `dbWriteTable()` copies a data frame in, `dbListTables()` lists what exists, and `dbReadTable()` copies a whole table back out. That last function is deliberately wasteful for anything large; it is the baseline against which SELECT will look so good.

## 3. SELECT and WHERE

`SELECT` chooses columns, `WHERE` filters rows, and SQL keywords are uppercase by convention while table and column names are not. Queries run through `dbGetQuery()`, which sends the SQL and returns a data frame:

```r
kenya_df <- dbGetQuery(con, "
  SELECT country, year, lifeExp
  FROM gapminder
  WHERE country = 'Kenya'
  ORDER BY year
")

nrow(kenya_df)   # 12: one row per year, 1952-2007
head(kenya_df, 3)

dbGetQuery(con, "SELECT DISTINCT continent FROM gapminder ORDER BY continent")
#> 5 rows: Africa, Americas, Asia, Europe, Oceania
```

Note the single quotes around `'Kenya'` - SQL uses them for strings. The filter ran inside the database; only 12 rows crossed the connection, which is the whole economic argument for SQL.

## 4. GROUP BY, aggregates, and HAVING

`GROUP BY` collapses rows into groups, aggregate functions summarize each group, and `HAVING` filters the groups after aggregation - the filter WHERE cannot do, because WHERE runs before groups exist:

```r
dbGetQuery(con, "
  SELECT continent,
         COUNT(DISTINCT country) AS n_countries,
         AVG(lifeExp)            AS mean_life_exp,
         MAX(gdpPercap)          AS max_gdp_percap
  FROM gapminder
  WHERE year = 2007
  GROUP BY continent
  ORDER BY mean_life_exp DESC
")
#> 5 rows, one per continent (computed)

dbGetQuery(con, "
  SELECT continent, COUNT(DISTINCT country) AS n_countries
  FROM gapminder
  GROUP BY continent
  HAVING COUNT(DISTINCT country) > 20
  ORDER BY n_countries DESC
")
#> the continents holding more than 20 countries; Oceania drops out
#> because it contributes only Australia and New Zealand
```

`AS` names a computed column - the alias comes back as the data frame's column name. `COUNT(DISTINCT country)` counts countries rather than rows, a distinction that matters in a panel where each country appears 12 times.

## 5. ORDER BY ... DESC and LIMIT

Together, a sort and a row cap answer every "top N" question without ever moving the full table:

```r
dbGetQuery(con, "
  SELECT country, gdpPercap
  FROM gapminder
  WHERE year = 2007
  ORDER BY gdpPercap DESC
  LIMIT 5
")
#> the five highest incomes per person in 2007 (computed)

dbGetQuery(con, "
  SELECT country, lifeExp
  FROM gapminder
  WHERE year = 2007
  ORDER BY lifeExp ASC
  LIMIT 3
")
#> the three lowest 2007 life expectancies (computed)
```

In dplyr terms you wrote `arrange()` plus `slice_head()`; in SQL the engine can stop after N rows of a sorted stream, which is why LIMIT is cheap even on tables far larger than this one.

## 6. JOIN with a lookup table

Real databases are relational: small lookup tables linked to big fact tables by a key. We write a five-country ISO3 lookup and join it onto the main table inside the database - no dplyr required:

```r
iso3_lookup <- data.frame(
  country = c("Kenya", "Uganda", "Tanzania", "Rwanda", "Burundi"),
  iso3    = c("KEN",   "UGA",    "TZA",      "RWA",    "BDI")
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

east_africa_2007
#> 5 rows: each lookup country with its ISO3 code (computed)
```

`AS g` and `AS l` give the tables short aliases, and `ON` names the matching columns. This is an INNER JOIN: only rows that match on both sides survive. A LEFT JOIN would keep every gapminder row and fill missing ISO3 codes with NULL - a variant worth trying in the exercises when one side might not have a match.

## 7. Parameterized queries and the injection rule

A parameter is sent to the driver separately from the SQL text, so whatever the value contains stays a value:

```r
kenya_pop <- dbGetQuery(con, "
  SELECT year, pop
  FROM gapminder
  WHERE country = ?
", params = list("Kenya"))

nrow(kenya_pop)   # 12: the parameterized form of section 3

rwanda_1992 <- dbGetQuery(con, "
  SELECT country, year, lifeExp
  FROM gapminder
  WHERE country = ? AND year = ?
", params = list("Rwanda", 1992))

rwanda_1992
#> 1 row: Rwanda, 1992, lifeExp 23.6
```

Now the rule, stated once and never negotiable: never build SQL with `paste()`. If `user_input` arrives from a form and you write `paste0("SELECT * FROM gapminder WHERE country = '", user_input, "'")`, a user who types `Kenya'; DROP TABLE gapminder; --` closes the string, adds a second statement, and comments out the rest. Parameters make that impossible - the hostile string would simply fail to match any country. This is not paranoia; it is the first rule of database security, and the reason every query in a shiny app or parameterized report uses `params = list()`.

## 8. dbplyr: dplyr verbs that become SQL

dbplyr lets you keep writing dplyr against a database. Nothing is computed until you say so: the pipeline is a lazy plan, and R asks the engine for SQL only when results are needed:

```r
gap_db <- tbl(con, "gapminder")

gap_db
#> a lazy table: the source and column types, but no rows crossed
#> the connection yet

kenya_lazy <- gap_db |>
  filter(country == "Kenya") |>
  select(year, lifeExp)

kenya_lazy |> show_query()
#> the generated SQL, with WHERE (`country` = 'Kenya') in it

kenya_check <- kenya_lazy |> collect()

class(kenya_check)   # a tibble: the query ran, the rows arrived
nrow(kenya_check)    # 12: identical to the dbGetQuery() result
```

`show_query()` reveals the SQL your dplyr built - a great way to learn SQL by comparison - and `collect()` is the deliberate moment the data crosses the connection. Aggregations translate too: `group_by(continent) |> summarise(mean(lifeExp))` becomes a GROUP BY/AVG query, computed entirely inside the database.

## 9. Close connections; go file-backed

Always close what you open:

```r
dbDisconnect(con)
#> the in-memory database vanished with the connection
```

For data that must survive the session, point the driver at a file instead of `":memory:"`. `tempfile()` hands you a scratch path the operating system cleans up later - in real projects you would use a proper path such as `file.path("data", "survey.sqlite")`:

```r
db_path <- tempfile(fileext = ".sqlite")

con_disk <- dbConnect(RSQLite::SQLite(), db_path)
dbWriteTable(con_disk, "gapminder", gapminder)
dbDisconnect(con_disk)

con_again <- dbConnect(RSQLite::SQLite(), db_path)
dbListTables(con_again)
#> "gapminder": a brand-new connection sees the stored table
nrow(dbReadTable(con_again, "gapminder"))
#> 1704
dbDisconnect(con_again)

file.remove(db_path)   # TRUE: tidy up the scratch file
```

One closing vocabulary item: beyond reading, `dbExecute()` runs statements that change a database (CREATE TABLE, INSERT, UPDATE, DELETE) and returns the number of rows affected - the write-side twin of `dbGetQuery()`.

## Key Takeaways

- Databases answer three data-frame limits: memory (query on disk, return only what you asked for), users (one database serves many sessions), and declarative queries (you state WHAT, the engine works out HOW).
- DBI is the interface and RSQLite the driver; `dbConnect(RSQLite::SQLite(), ":memory:")` makes a throwaway practice database, and `dbDisconnect()` always ends it.
- `dbGetQuery()` returns a data frame; SELECT picks columns, WHERE filters rows, GROUP BY plus COUNT/AVG summarizes, HAVING filters groups, and ORDER BY ... DESC with LIMIT answers top-N questions cheaply.
- Lookups join inside the database with `JOIN ... ON`; INNER JOIN keeps matches only, LEFT JOIN keeps the left side and NULL-fills the rest.
- Parameterized queries (`params = list(...)`) keep values separate from SQL text; `paste()`-built SQL is the classic injection hole and is never acceptable.
- dbplyr runs dplyr verbs as SQL: `tbl()` makes a lazy table, `show_query()` reveals the translation, and `collect()` is the explicit moment data crosses the connection.

## Checklist before Module 33

- [ ] I can say, in one sentence each, what memory limits, multi-user access, and query pushdown buy you over in-memory data frames.
- [ ] I connected to an in-memory SQLite database, wrote the gapminder table, and read rows back with dbGetQuery().
- [ ] I wrote queries with WHERE, GROUP BY, HAVING, ORDER BY ... DESC, and LIMIT, and checked the results by hand.
- [ ] I joined the ISO3 lookup table inside SQL and used a parameterized query with `params = list()`.
- [ ] I built a dbplyr pipeline with `tbl()`, `show_query()`, and `collect()`, and disconnected cleanly with `dbDisconnect()`.
- [ ] I ran the exercises and checked my answers against the solutions.

**Next:** Module 33 - Git and GitHub best practices, where version control protects every script, template, and query you have written so far.

## Free YouTube video and hands-on practice

Open the [free Module 32 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-32-databases-and-sql). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
