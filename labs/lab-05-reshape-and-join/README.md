# Lab 05 - Reshape and join

Supports Module 15 (data reshaping with tidyr and joins with dplyr).
Estimated time: 60-90 minutes.

## The story

A ministry analyst sends you a spreadsheet-shaped request: "put every year in
its own column". You will comply (and then undo it), because wide and long
shapes each serve different tools. Then you will attach ISO3 country codes to
gapminder with a lookup table you build yourself, and audit the join from
both directions with `anti_join()` - the habit that catches silent join
errors before they become silent wrong answers.

## What you will practice

- `pivot_wider()` with `names_from`, `values_from`, and `names_prefix`
- `pivot_longer()` to return to tidy form, with a round-trip proof
- Building a lookup tibble by hand
- `left_join()` keyed on country
- `anti_join()` in both directions to audit key coverage

## The data

Load gapminder with `source(file.path("data", "gapminder", "load_data.R"))`
from the course project root. The frame has 1704 rows by 6 columns, 142
countries, 5 continents, and survey years 1952-2007 in steps of 5 years, with
no missing values. Your lookup table covers five East African countries:
Kenya (KEN), Uganda (UGA), Tanzania (TZA), Rwanda (RWA), Burundi (BDI).

## Tasks

1. **Go wide.** Select `country`, `continent`, `year`, and `lifeExp`, then
   `pivot_wider()` with `names_from = year`, `values_from = lifeExp`, and
   `names_prefix = "yr"`. Confirm the result has one row per country (142)
   and 12 year columns.
2. **Go back.** `pivot_longer()` the yr columns with `names_prefix = "yr"`,
   `names_to = "year"`, `values_to = "lifeExp"`, and convert `year` to
   integer. Prove the round trip: `anti_join()` the long result against the
   original selection in both directions; both checks must return 0 rows.
3. **Two measures at once.** `pivot_wider()` country by year with
   `values_from = c(lifeExp, gdpPercap)`. Print `names()` and notice the
   name pattern: `lifeExp_1952`, `gdpPercap_1952`, and so on.
4. **Build the lookup.** Create a tibble with `country` and `iso3` columns
   for the five countries listed above.
5. **Join.** `left_join()` the lookup onto gapminder by `country`. Count how
   many rows carry an iso3 code and how many are NA (that second count is
   the rest of the world - expected and harmless). Print the distinct
   country-iso3 pairs.
6. **Audit.** Run `anti_join()` in both directions: gapminder rows whose
   country is not in the lookup (most of the data), and lookup rows with no
   gapminder match (must be 0 - a misspelled country name would appear
   here). Finish with a small 2007 table for the five matched countries:
   `country`, `iso3`, `lifeExp`, `gdpPercap`.

## Hints

- Module 15's pivot sections show `names_from`/`values_from` and the
  round-trip verification pattern used in task 2.
- In `pivot_longer()`, `names_prefix = "yr"` strips the prefix from the
  column names before they land in the `year` column.
- Module 15 also covers the join family: keep `left_join()`,
  `inner_join()`, and `anti_join()` straight by asking which rows survive.

## Starter and solution

Work through the numbered `# TODO` markers in `starter.R` top to bottom.
Open `solution.R` only after you have attempted the step, and compare with
the `#>` comments, which show the expected printed output.

## Expected output

- A wide table with exactly one row per country and one yr column per
  survey year.
- A round trip whose two `anti_join()` checks both print 0.
- A two-measure wide table whose names embed the year.
- A joined frame where `iso3` is filled for the five East African countries
  and NA elsewhere; the distinct pairs show all five codes.
- A two-direction audit: many unmatched gapminder rows (the rest of the
  world) and zero unmatched lookup rows.
- A five-row 2007 summary for the matched East African countries, ready for
  a shapefile or API join.

## Self-check questions

1. What do `names_from` and `values_from` each contribute in
   `pivot_wider()`, and what happens when the key combination is not
   unique?
2. Why does the wide table end up with exactly one row per country here?
3. What is the difference between `left_join()`, `inner_join()`, and
   `anti_join()` in terms of which rows survive?
4. Why audit a join with `anti_join()` in both directions instead of
   trusting the row count?
