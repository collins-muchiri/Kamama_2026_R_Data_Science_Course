# Lab 02 - Vector skills on real country data

Supports Module 03 (vectors and vectorized operations). Estimated time:
60-75 minutes.

## The story

The gapminder data frame is loaded by the course loader: 1704 rows by 6
columns, 142 countries, 5 continents, one row per country per survey year
from 1952 to 2007 in steps of 5 years, and no missing values anywhere. Under
its data-frame packaging, every column is a plain vector, and this lab makes
you work those vectors directly: logical subsetting, record hunting, a log
transform, and per-group summaries with `tapply()`.

## What you will practice

- Sourcing the course data loader from the project root
- Logical subsetting with `==` and `%in%`, and the NA trap in comparisons
- `which.max()` / `which.min()` record hunting, then indexing back into the
  frame
- `log10()` for variables that span orders of magnitude
- `tapply()` and grouped dplyr as two routes to the same per-continent table

## The data

Load gapminder with:

```r
source(file.path("data", "gapminder", "load_data.R"))
```

It must run from the course project root. The frame `gapminder` then has the
columns `country`, `continent`, `year`, `lifeExp`, `pop`, `gdpPercap`. Two
anchor facts you may use to check your subsetting: Kenya appears exactly 12
times (once per survey year), and Rwanda's 1992 life expectancy is 23.6.

## Tasks

1. **Meet the frame.** Confirm the dimensions and column names with `nrow()`,
   `ncol()`, and `names()`, then run `any(is.na(gapminder))` and note the
   result in a comment.
2. **Logical subsetting.** Build the logical vector
   `gapminder$country == "Kenya"`, count its `TRUE` values, and extract the
   Kenya rows with bracket indexing (remember the comma). Compute Kenya's
   mean `lifeExp` and its year range. Then predict in a comment what
   `c("Kenya", NA) == "Kenya"` returns, run it, and check yourself.
3. **Record hunting.** Use `which.max(gapminder$lifeExp)` to find the row
   with the highest life expectancy anywhere in the data, then use that index
   to print the country, year, and value. Repeat with `which.min()` on
   `gdpPercap`. Finally, subset `year == 1992`, run `which.min()` on that
   `lifeExp`, and confirm the country is Rwanda with 23.6 years.
4. **A log-scale column.** Add a `log10_gdp` column with
   `log10(gdpPercap)`, print its `range()`, and explain in a comment what a
   difference of 1 on the log10 scale means for the underlying income.
5. **Growth 1952 vs 2007 per continent.** Subset the 1952 and 2007 rows into
   two frames. Use `tapply()` to compute mean `lifeExp` per continent in each
   year, subtract, and round to one decimal. Then produce the same table with
   dplyr: `filter(year %in% c(1952, 2007))`, `group_by(continent, year)`,
   `summarize()`. If you want a bonus round, repeat the step for mean
   `gdpPercap`.

## Hints

- Module 03's sections on logical subsetting and `which.max()` map directly
  onto tasks 2 and 3.
- For the 1992 check, subset first, hunt second: `which.min()` must run on
  the 1992 rows only.
- `tapply(X, INDEX, FUN)` takes the values, the groups, and the function;
  Module 03 shows it beside `aggregate()` and grouped dplyr.

## Starter and solution

Work through the numbered `# TODO` markers in `starter.R` top to bottom.
Open `solution.R` only after you have attempted the step, and compare with
the `#>` comments, which show the expected printed output.

## Expected output

- A confirmation that the loaded frame has 1704 rows, 6 columns, and the six
  expected column names, plus `any(is.na(gapminder))` returning `FALSE`.
- A Kenya sub-frame with exactly 12 rows (verify with `nrow()`), spanning
  1952 to 2007.
- Record-hunting lines that print a country name, a year, and a value, all
  read off the data at run time rather than typed from memory.
- A 1992 minimum check whose printed country is Rwanda with lifeExp 23.6.
- A new `log10_gdp` column whose range holds two finite, sensible values.
- Two per-continent tables (the `tapply()` route and the dplyr route) with
  five values each, whose differences match between the two routes.

## Self-check questions

1. In `gapminder[kenya_rows, ]`, what does the comma do, and what would R
   return if you left it out?
2. What does `which.max()` return - a value or a position - and how do you
   use that result to retrieve the corresponding country?
3. Why does `c("Kenya", NA) == "Kenya"` return `c(TRUE, NA)`, and why does
   that matter inside square brackets?
4. `tapply()` takes three key arguments. What is each one for, and what
   shape is the result?
