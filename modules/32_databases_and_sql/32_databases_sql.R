# ============================================================
# Module 32 - Databases and SQL
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("DBI")       # run once, first time only
library(DBI)
# install.packages("RSQLite")   # run once, first time only
library(RSQLite)
# install.packages("dplyr")     # run once, first time only
library(dplyr)
# install.packages("dbplyr")    # run once, first time only
library(dbplyr)

# ---- 1. Why a database --------------------------------------

# Three limits of in-memory data frames:
#
# - MEMORY:   a data frame must fit in RAM at once; a database
#             queries data on disk and returns only the rows you
#             asked for
# - USERS:    a data frame belongs to one session; a database
#             serves many readers (and careful writers) at once
# - QUERIES:  SQL lets you state WHAT you want; the engine works
#             out HOW, often faster than pulling everything into
#             R and filtering by hand
#
# DBI is the interface R uses to talk to databases; RSQLite is
# the driver for SQLite, a full database engine stored in one
# file with no server to install. The same DBI code works with
# Postgres or DuckDB by swapping the driver.

source(file.path("data", "gapminder", "load_data.R"))

gapminder
#> 1704 rows x 6 columns: country, continent, year, lifeExp, pop,
#> gdpPercap; 142 countries across 5 continents; years 1952-2007
#> in steps of 5; no missing values

# ---- 2. Connect, write, list, read --------------------------

# ":memory:" means the database lives in RAM and vanishes when
# the connection closes - perfect for practice.

con <- dbConnect(RSQLite::SQLite(), ":memory:")

dbWriteTable(con, "gapminder", gapminder)

dbListTables(con)
#> "gapminder"

gap_from_db <- dbReadTable(con, "gapminder")

class(gap_from_db)   # "data.frame": a plain table came back
nrow(gap_from_db)    # 1704: the whole table crossed the connection

head(gap_from_db, 3)

# dbReadTable() copies the WHOLE table - fine here, wasteful for
# a real database. That is what SELECT is for, next.

# ---- 3. SELECT and WHERE ------------------------------------

# SELECT chooses columns, WHERE filters rows. SQL keywords are
# uppercase by convention; strings need single quotes.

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

dbGetQuery(con, "
  SELECT country, lifeExp, gdpPercap
  FROM gapminder
  WHERE continent = 'Africa' AND year = 2007
  ORDER BY lifeExp DESC
")
#> one row per African country for 2007, longest life expectancy
#> first (computed)

# ---- 4. GROUP BY with aggregates and HAVING -----------------

# GROUP BY collapses rows into groups; aggregates (COUNT, AVG,
# MAX) summarize each group. HAVING filters the GROUPS after
# aggregation, where WHERE cannot go.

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
#> the continents holding more than 20 countries; Oceania drops
#> out because it contributes only Australia and New Zealand

# ---- 5. ORDER BY and LIMIT ----------------------------------

# ORDER BY ... DESC sorts biggest-first; LIMIT keeps the first N
# rows of the sorted result. Together they answer every top-N
# question without pulling the full table.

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

# ---- 6. JOIN with a lookup table ----------------------------

# Real databases are relational: small lookup tables linked to
# big fact tables by a key. We add a five-country ISO3 lookup
# and join it inside the database - no dplyr needed.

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

# This is an INNER JOIN: only rows matching on both sides
# survive. A LEFT JOIN would keep every gapminder row and fill
# missing ISO3 codes with NULL - worth trying in the exercises.

# ---- 7. Parameterized queries and SQL injection -------------

# A parameter is sent to the driver SEPARATELY from the SQL
# text, so whatever the value contains stays a value.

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

# THE RULE: never build SQL with paste(). If user_input comes
# from a form and you write:
#
#   dbGetQuery(con, paste0(
#     "SELECT * FROM gapminder WHERE country = '", user_input, "'"
#   ))
#
# a user who types   Kenya'; DROP TABLE gapminder; --
# closes the string, adds a second statement, and comments out
# the rest. Parameters make that impossible: the hostile string
# would simply fail to match any country. This is not paranoia;
# it is the first rule of database security.

# ---- 8. dbplyr lazy tables ----------------------------------

# dbplyr runs dplyr verbs as SQL. Nothing is computed until
# collect(): the pipeline is a lazy plan, and R asks the engine
# for SQL when results are needed.

gap_db <- tbl(con, "gapminder")

gap_db
#> a lazy table: the source and column types, but no rows have
#> crossed the connection yet

kenya_lazy <- gap_db |>
  filter(country == "Kenya") |>
  select(year, lifeExp)

kenya_lazy |> show_query()
#> the generated SQL, with WHERE (`country` = 'Kenya') in it

kenya_check <- kenya_lazy |> collect()

class(kenya_check)   # a tibble: the query ran, the rows arrived
nrow(kenya_check)    # 12: identical to the dbGetQuery() result

gap_db |>
  group_by(continent) |>
  summarise(mean_life_exp = mean(lifeExp), .groups = "drop") |>
  show_query()
#> dbplyr translated the GROUP BY and AVG for you - read the SQL
#> it prints and compare it with section 4 by hand

# ---- 9. Disconnecting and file-backed SQLite ----------------

# Always close what you open:

dbDisconnect(con)
#> the in-memory database vanished with the connection

# For data that must survive the session, point the driver at a
# file instead of ":memory:". tempfile() gives a scratch path
# the operating system cleans up later; in a real project you
# would use a proper path such as file.path("data", "x.sqlite").

db_path <- tempfile(fileext = ".sqlite")
db_path
#> a path inside your temp directory (machine-dependent)

con_disk <- dbConnect(RSQLite::SQLite(), db_path)
dbWriteTable(con_disk, "gapminder", gapminder)
dbDisconnect(con_disk)

con_again <- dbConnect(RSQLite::SQLite(), db_path)
dbListTables(con_again)
#> "gapminder": a brand-new connection sees the stored table
nrow(dbReadTable(con_again, "gapminder"))
#> 1704
dbDisconnect(con_again)

file.size(db_path)
#> a real file on disk now (computed)

file.remove(db_path)
#> TRUE: tidy up the scratch file

# Beyond reading: dbExecute() runs statements that CHANGE a
# database (CREATE TABLE, INSERT, UPDATE, DELETE) and returns
# the number of rows affected.

# Done. Tick Module 32 in PROGRESS.md and move to the exercises.
