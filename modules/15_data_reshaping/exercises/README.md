# Module 15 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Widen the population (Easy)

1. Load gapminder with the course loader and standardize the text columns as in the lesson.
2. Build `pop_wide`: `select(country, year, pop)`, then `pivot_wider()` with `names_from = year`, `values_from = pop`, and `names_glue = "X{year}"`.
3. Print `nrow(pop_wide)` and `names(pop_wide)`.
4. In one sentence: why does every country get exactly one row, with no grouping step needed?

## Exercise 2 - Return to long form (Easy)

1. Return `pop_wide` from Exercise 1 to long form with `pivot_longer()`: use `cols = -country`, `names_to = "year"`, `names_prefix = "X"`, `values_to = "pop"`, and `values_drop_na = TRUE`.
2. Convert `year` to numeric.
3. Use `stopifnot()` to assert that the result has exactly 1704 rows and that `sum(pop)` equals `sum(gapminder$pop)`.
4. In one sentence: why can you compare the two sums as a completeness check here?

## Exercise 3 - Split every submission id (Medium)

1. Read the binti export and `separate()` `submission_id` into `org_prefix` and `submission_number` with `sep = "-"` and `remove = FALSE`.
2. Print `distinct(org_prefix)` and, in one sentence, report what the prefixes tell you about the export's id scheme.
3. Compute the largest submission number with `max(as.numeric(submission_number))`.
4. Explain in one sentence why the number stays zero-padded as text, and what converting it with `as.numeric()` changes.

## Exercise 4 - Fill the enumerator grid (Medium)

1. Run the starter code below.
2. Use `complete(county, month)` to restore the full grid and print `nrow()` - how many rows does the 2 x 3 grid have?
3. Fill the new blanks with `replace_na(visits, 0)` and justify the fill in one sentence.
4. Compute total visits per county with `group_by()` and `summarise()`, and print it.

```r
library(tidyverse)

visits <- tibble::tibble(
  county = c("Turkana", "Turkana", "Kilifi", "Garissa", "Garissa"),
  month  = c("2026-10", "2026-11", "2026-10", "2026-11", "2026-12"),
  visits = c(12, 8, 20, 6, 15)
)
```

## Exercise 5 - ISO codes onto gapminder (Medium)

1. Rebuild the `iso3_lookup` tibble from the lesson (Kenya KEN, Uganda UGA, Tanzania TZA, Rwanda RWA, Burundi BDI, Ethiopia ETH, Somalia SOM, South Sudan SSD).
2. `left_join()` it onto gapminder and compute `sum(is.na(iso3))`.
3. Use `anti_join()` and `distinct(country)` to list the countries with no code, and state in one sentence why South Sudan appears in the lookup but has no gapminder rows.
4. In one sentence: what would happen to the `iso3` column of the joined table if a lookup country name were misspelled?

## Exercise 6 - A wide growth table (Hard)

1. `inner_join()` gapminder with `iso3_lookup` so only matched countries remain, then `select(country, year, gdpPercap)`.
2. Widen with `pivot_wider(names_from = year, values_from = gdpPercap, names_glue = "X{year}")`.
3. Add `growth = X2007 / X1952` and arrange by `growth` in descending order.
4. Print the table: how many rows does it have, and why?
5. In one sentence, name the kind of multiple a ratio like `X2007 / X1952` measures, compared with a difference.

## Exercise 7 - EAC versus the rest (Hard)

1. Build `eac_members` exactly as in the lesson: Kenya, Uganda, Tanzania, Rwanda, Burundi with `eac_member = TRUE`.
2. `left_join()` it onto gapminder and turn `NA` into `FALSE` with `replace_na()`. Justify the fill in one sentence.
3. Compute `mean(lifeExp)` per `year` per `eac_member`, and pivot it so each year is one row with two columns: `TRUE` and `FALSE`.
4. Use `stopifnot()` to assert the summary has 12 rows and that `sum(eac_member)` on the joined table equals `60`.
5. Write a one-sentence finding comparing the two columns in the earliest survey year with the latest.
