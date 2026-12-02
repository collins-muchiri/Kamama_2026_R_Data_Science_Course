# Module 15 - Data reshaping: tidyr pivots and joins

**Estimated time:** 3-6 hours
**Prerequisites:** Module 14 (Data cleaning: missing values, duplicates, type coercion)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. State the three rules of tidy data and diagnose why a wide table breaks them.
2. Widen the gapminder table with `pivot_wider()` and work with the resulting backticked year columns.
3. Return a wide table to long form with `pivot_longer()`, using `names_prefix` and `values_drop_na`.
4. Split and combine columns with `separate()` and `unite()`.
5. Fill missing grid combinations with `complete()`, and choose between `drop_na()` and `replace_na()` with justification.
6. Build a lookup tibble and combine tables with `left_join()`, `anti_join()`, `inner_join()` and `full_join()`.
7. Flag East African Community members in gapminder with a join plus a justified `replace_na()`.

## 1. What tidy data means

Hadley Wickham's 2014 paper "Tidy Data" (Journal of Statistical Software) fixed a vocabulary that the tidyverse uses everywhere. A table is tidy when three rules hold: every column is a variable, every row is an observation, and every cell is a single value. gapminder is tidy: `country`, `continent`, `year`, `lifeExp`, `pop` and `gdpPercap` are variables; each row is one country in one survey year; each cell holds one value.

Real exports rarely arrive tidy. A common shape is one column per year, which breaks all three rules at once: the year is a variable but it has become part of the column names, and the values of one variable (`lifeExp`) are smeared across many columns. Neither shape is wrong in every setting - wide tables are comfortable for humans reading a report - but the tidyverse verbs you learned in Modules 10 to 14 all assume tidy input. Reshaping is the skill of moving between the two shapes on purpose:

```r
messy <- tibble::tibble(
  country = c("Kenya", "Uganda"),
  `2002`  = c(51, 48),
  `2007`  = c(54, 52)
)
messy
#> a country per row, one column per year: wide, not tidy

messy |>
  tidyr::pivot_longer(-country, names_to = "year", values_to = "life_exp_toy")
#> four rows: one per country-year combination - tidy
```

(The toy values above are invented for the demo; the real reshaping below uses gapminder.)

## 2. Load the data

This module uses both course datasets. Load gapminder with the course loader and standardize the text columns, then read the binti export the way Module 14 taught:

```r
library(tidyverse)

source(file.path("data", "gapminder", "load_data.R"))
gapminder <- tibble::as_tibble(gapminder) |>
  dplyr::mutate(
    country   = as.character(country),
    continent = as.character(continent)
  )
#> 1704 rows x 6 columns: country, continent, year, lifeExp, pop, gdpPercap
#> 142 countries, 5 continents, years 1952-2007 every 5 years, no NAs

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)
```

The `as.character()` calls guarantee the join keys are text on both sides of every join later in this module. If a loader ever hands you factors, mixing a factor key with a character key is the classic join error, and this one line prevents it.

## 3. pivot_wider: years become columns

Widen the life expectancy series so each survey year becomes a column. The `names_glue` argument adds an `X` prefix, which mimics what base R's `read.csv()` does to numeric headers such as `1952` - a shape you will meet constantly in downloaded data:

```r
gap_wide <- gapminder |>
  dplyr::select(country, continent, year, lifeExp) |>
  tidyr::pivot_wider(
    names_from  = year,
    values_from = lifeExp,
    names_glue  = "X{year}"
  )

nrow(gap_wide)
#> [1] 142   (one row per country)

names(gap_wide)
#> "country", "continent", "X1952", "X1957", ... "X2007"
```

The year columns are non-syntactic names, so referring to one requires backticks: `gap_wide$X2007` works, and inside dplyr you write `` `X2007` ``. Every country appears once because `country` and `continent` together form the key, and gapminder has exactly one row per country per year - that is why nothing is lost.

## 4. pivot_longer: back to tidy

Now reverse the trip. `names_prefix = "X"` strips the prefix you added, `values_drop_na = TRUE` drops cells that were missing, and the year becomes text that you convert back to numeric:

```r
gap_back <- gap_wide |>
  tidyr::pivot_longer(
    cols           = -c(country, continent),
    names_to       = "year",
    names_prefix   = "X",
    values_to      = "lifeExp",
    values_drop_na = TRUE
  ) |>
  dplyr::mutate(year = as.numeric(year))

nrow(gap_back)
#> [1] 1704   (gapminder has no missing values, so nothing was dropped)

round(gap_back |>
        dplyr::filter(country == "Rwanda", year == 1992) |>
        dplyr::pull(lifeExp), 1)
#> [1] 23.6
```

Prove the round trip lost nothing by comparing the reshaped values with the original, aligned on the same key:

```r
roundtrip <- gap_back |>
  dplyr::select(country, continent, year, lifeExp) |>
  dplyr::arrange(country, year)

original <- gapminder |>
  dplyr::select(country, continent, year, lifeExp) |>
  dplyr::arrange(country, year)

all(roundtrip$lifeExp == original$lifeExp)
#> [1] TRUE
```

`values_drop_na` earns its keep on sparse data, where whole country-year cells are missing:

```r
sparse_wide <- tibble::tibble(
  country = c("Kenya", "Uganda"),
  X2002   = c(51, NA),
  X2007   = c(54, 52)
)

sparse_wide |>
  tidyr::pivot_longer(
    -country,
    names_to       = "year",
    names_prefix   = "X",
    values_to      = "life_exp_toy",
    values_drop_na = TRUE
  )
#> 3 rows - the NA cell is dropped instead of returning as a row of NA
```

## 5. separate and unite

`separate()` splits one column into several, and `unite()` glues columns back together. Both appear constantly in cleanup work: ids arrive as compound codes, and report columns arrive pre-glued. A real example from the binti export is the submission id `BR-0146`, which packs an organization prefix and a zero-padded sequence number into one string:

```r
binti_ids <- binti |>
  tidyr::separate(
    submission_id,
    into   = c("org_prefix", "submission_number"),
    sep    = "-",
    remove = FALSE
  )

head(binti_ids |>
       dplyr::select(submission_id, org_prefix, submission_number))
#> org_prefix is "BR"; submission_number keeps the zero padding, e.g. "0146"
```

`remove = FALSE` keeps the original column, which is usually what you want while exploring. (Modern tidyr also offers `separate_wider_delim()` as the newer alternative; `separate()` remains in universal use in code you will read.) `unite()` is the reverse. Demonstrate on a small address table, then revert it:

```r
demo_addresses <- tibble::tibble(
  county = c("Tana River", "Turkana", "Kilifi"),
  ward   = c("Garsen", "Lodwar", "Malindi")
)

demo_united <- demo_addresses |>
  tidyr::unite("location", county, ward, sep = " / ")
demo_united

demo_united |>
  tidyr::separate(location, into = c("county", "ward"), sep = " / ")
#> the original three-row table, unchanged
```

## 6. complete(): filling a grid

Survey teams plan work on a grid - every county in every month - and a recording table only contains rows for visits that happened. `complete()` restores the full grid, creating the missing combinations as rows of `NA`:

```r
visits <- tibble::tibble(
  county = c("Turkana", "Turkana", "Kilifi", "Kilifi", "Garissa"),
  month  = c("2026-10", "2026-11", "2026-10", "2026-12", "2026-11"),
  visits = c(14, 9, 22, 18, 7)
)

visits_full <- visits |> tidyr::complete(county, month)

nrow(visits_full)
#> [1] 9   (the 3 x 3 grid of county-month combinations)
```

Here, filling the new `NA`s with `0` is honest, because the grid itself defines that the team conducted no visit in that county-month:

```r
visits_filled <- visits_full |>
  dplyr::mutate(visits = tidyr::replace_na(visits, 0))

sum(visits_filled$visits)
#> [1] 70   (14 + 9 + 22 + 18 + 7; structural blanks contribute a true 0)
```

## 7. drop_na() and replace_na(): two different fixes

Both functions remove missing values, and choosing between them is a data question, not a coding question. `drop_na()` removes rows; use it when an analysis genuinely needs complete cases on specific variables:

```r
n_binti <- nrow(binti)
n_age_complete <- nrow(tidyr::drop_na(binti, respondent_age))

n_binti - n_age_complete
#> the number of households with a blank age

n_age_complete
#> the rows an age analysis would keep
```

Dropping `drop_na()` with no column arguments at all would remove any row with any `NA` anywhere - far more rows, and information thrown away for no reason, so always name the columns you need complete. `replace_na()` fills cells instead of deleting rows, and it is only honest when the fill value is true. Contrast the two cases you have now seen: filling the `complete()` grid with `0` visits is true, while filling a blank `cash_amount_kes` with `0` would claim a household received cash worth nothing - in the binti export, that blank means no cash was received at all, so it stays `NA`.

## 8. Joins: left_join and anti_join

Joins combine two tables through matching key values. Build a real lookup table of ISO 3166-1 alpha-3 country codes for eight East African neighbors:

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

iso3_lookup |> dplyr::filter(country %in% gapminder$country)
#> seven of the eight rows match; South Sudan has no gapminder rows,
#> because it became independent in 2011 and gapminder ends in 2007
```

`left_join()` keeps every row of the left table and attaches matching columns from the right, filling `NA` where the right table has no match. Verify who matched with `anti_join()`, which returns the rows of the left table with no match at all - the workhorse for data-quality checks:

```r
gapminder |>
  dplyr::anti_join(iso3_lookup, by = "country") |>
  dplyr::distinct(country) |>
  nrow()
#> 142 minus the number of matched lookup countries (printed above)

sum(is.na(gap_ea$iso3))
#> twelve NAs per unmatched country: one per survey year
```

Run an `anti_join()` before every join you perform in real work; it answers "which keys am I about to lose or blank?" in one line.

## 9. inner_join, full_join, and flagging the EAC

`inner_join()` keeps only rows whose keys appear on both sides - rows without a partner vanish. `full_join()` keeps everything from both tables, padding either side with `NA`:

```r
gapminder |> dplyr::inner_join(iso3_lookup, by = "country") |> nrow()
#> twelve rows per matched country (seven matched countries)

gapminder |> dplyr::full_join(iso3_lookup, by = "country") |> nrow()
#> [1] 1705   (all 1704 gapminder rows plus one South Sudan row of NAs)
```

Now a real, verifiable membership table: the East African Community was founded by Kenya, Uganda and Tanzania, and Rwanda and Burundi joined in 2007. Left-join it onto gapminder; the resulting `NA` means "not a member", and here replacing it with `FALSE` is legitimate, because the member table lists all members exhaustively:

```r
eac_members <- tibble::tibble(
  country    = c("Kenya", "Uganda", "Tanzania", "Rwanda", "Burundi"),
  eac_member = TRUE
)

gap_eac <- gapminder |>
  dplyr::left_join(eac_members, by = "country") |>
  dplyr::mutate(eac_member = tidyr::replace_na(eac_member, FALSE))

sum(gap_eac$eac_member)
#> [1] 60   (5 EAC countries x 12 survey years each)
```

Compare the EAC with the rest of the world, using the pivot from Section 4 to put the two means side by side:

```r
gap_eac |>
  dplyr::group_by(year, eac_member) |>
  dplyr::summarise(mean_life_exp = mean(lifeExp), .groups = "drop") |>
  tidyr::pivot_wider(names_from = eac_member, values_from = mean_life_exp)
#> 12 rows: one per survey year, EAC mean beside the rest of the world
```

## Key Takeaways

- Tidy data means every column is a variable, every row is an observation, every cell is one value; tidyverse verbs assume it.
- `pivot_wider()` spreads rows into columns and `pivot_longer()` gathers them back; `names_prefix` and `names_glue` handle the `X1952`-style headers found in real downloads.
- `separate()` splits compound columns and `unite()` glues them; `complete()` restores missing grid combinations.
- `drop_na()` removes rows and `replace_na()` fills cells; the choice is a data question, and filling is only honest when the fill value is true.
- `left_join()` keeps all left rows, `anti_join()` finds unmatched keys before they hurt you, `inner_join()` keeps only matches, and `full_join()` keeps everything.
- A justified `replace_na(..., FALSE)` after an exhaustive membership lookup turns `NA` into a truthful flag.

## Checklist before Module 16

- [ ] I can state the three tidy-data rules and explain what breaks in a one-column-per-year table.
- [ ] I have widened gapminder to year columns and returned it to 1704 rows without losing a value.
- [ ] I can justify a `replace_na()` fill with the meaning of the blank, and I know when to `drop_na()` on named columns only.
- [ ] I can build a lookup tibble, `left_join()` it, and check for trouble with `anti_join()`.
- [ ] I can explain the difference between `inner_join()` and `full_join()` in terms of which rows survive.

**Next:** Module 16 - Exploratory data analysis (EDA), where tidy, clean tables are interrogated with questions, summaries and plots.

## Free YouTube video and hands-on practice

Open the [free Module 15 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-15-data-reshaping). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
