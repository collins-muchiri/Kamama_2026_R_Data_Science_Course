# ============================================================
# Module 15 - Data reshaping: tidyr pivots and joins
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# ---- 1. Packages ---------------------------------------------
# install.packages("tidyverse")  # run once, first time only

library(tidyverse)

# ---- 2. Load the data ----------------------------------------
# gapminder: 1704 rows x 6 columns, 142 countries, 5 continents,
# years 1952-2007 every 5 years, no missing values.
source(file.path("data", "gapminder", "load_data.R"))

gapminder <- tibble::as_tibble(gapminder) |>
  dplyr::mutate(
    country   = as.character(country),
    continent = as.character(continent)
  )
#> Join keys must be text on both sides; standardizing avoids the
#> classic factor-versus-character join error.

glimpse(gapminder)
#> 1704 rows x 6 columns: country, continent, year, lifeExp, pop, gdpPercap

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)

# ---- 3. Tidy data in one minute ------------------------------
# Tidy data: every column is a variable, every row an observation,
# every cell a single value. One column per year breaks all three.
# (Toy values, invented for the demo only.)
messy <- tibble::tibble(
  country = c("Kenya", "Uganda"),
  `2002`  = c(51, 48),
  `2007`  = c(54, 52)
)
messy

messy |>
  tidyr::pivot_longer(-country, names_to = "year", values_to = "life_exp_toy")
#> four rows: one per country-year combination - tidy

# ---- 4. pivot_wider: years become columns --------------------
# names_glue adds an X prefix, mimicking what base R's read.csv() does
# to numeric headers such as 1952 - a shape common in downloaded data.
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

# Non-syntactic names need backticks:
head(gap_wide$X2007)

# ---- 5. pivot_longer: back to tidy ---------------------------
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

# Prove the round trip lost nothing, aligned on the same key:
roundtrip <- gap_back |>
  dplyr::select(country, continent, year, lifeExp) |>
  dplyr::arrange(country, year)

original <- gapminder |>
  dplyr::select(country, continent, year, lifeExp) |>
  dplyr::arrange(country, year)

all(roundtrip$lifeExp == original$lifeExp)
#> [1] TRUE

# values_drop_na earns its keep on sparse data (toy values):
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

# ---- 6. separate and unite -----------------------------------
# A real compound column: submission ids pack a prefix and a
# zero-padded number into one string.
binti_ids <- binti |>
  tidyr::separate(
    submission_id,
    into   = c("org_prefix", "submission_number"),
    sep    = "-",
    remove = FALSE
  )

head(binti_ids |> dplyr::select(submission_id, org_prefix, submission_number))
#> org_prefix is "BR"; submission_number keeps the zero padding, e.g. "0146"

# unite() is the reverse. Demonstrate on a small address table:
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

# ---- 7. complete(): filling a grid ---------------------------
# A recording table only holds rows for visits that happened;
# complete() restores the full county-month grid.
visits <- tibble::tibble(
  county = c("Turkana", "Turkana", "Kilifi", "Kilifi", "Garissa"),
  month  = c("2026-10", "2026-11", "2026-10", "2026-12", "2026-11"),
  visits = c(14, 9, 22, 18, 7)
)

visits_full <- visits |> tidyr::complete(county, month)

nrow(visits_full)
#> [1] 9   (the 3 x 3 grid of county-month combinations)

# Here replace_na(..., 0) is honest: the grid defines that no visit
# happened in that county-month, so 0 is the true value.
visits_filled <- visits_full |>
  dplyr::mutate(visits = tidyr::replace_na(visits, 0))

sum(visits_filled$visits)
#> [1] 70   (14 + 9 + 22 + 18 + 7)

# ---- 8. drop_na() and replace_na(): two different fixes ------
# drop_na() removes rows; name the columns you need complete.
n_binti <- nrow(binti)
n_age_complete <- nrow(tidyr::drop_na(binti, respondent_age))

n_binti - n_age_complete
#> the number of households with a blank age

n_age_complete
#> the rows an age analysis would keep

# replace_na() fills cells; only honest when the fill value is true.
# Contrast: complete() blanks in the visits grid are truly 0 visits,
# while a blank cash_amount_kes in binti means no cash was received at
# all - filling it with 0 would claim a transfer of zero shillings.

# ---- 9. left_join and anti_join ------------------------------
# A real lookup table of ISO 3166-1 alpha-3 country codes:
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

# anti_join() returns left-table rows with no match: the data-quality
# workhorse. Run it before every join.
gapminder |>
  dplyr::anti_join(iso3_lookup, by = "country") |>
  dplyr::distinct(country) |>
  nrow()
#> 142 minus the number of matched lookup countries (printed above)

sum(is.na(gap_ea$iso3))
#> twelve NAs per unmatched country: one per survey year

# ---- 10. inner_join and full_join ----------------------------
gapminder |> dplyr::inner_join(iso3_lookup, by = "country") |> nrow()
#> twelve rows per matched country (seven matched countries)

gapminder |> dplyr::full_join(iso3_lookup, by = "country") |> nrow()
#> [1] 1705   (all 1704 gapminder rows plus one South Sudan row of NAs)

# ---- 11. Flag the East African Community ---------------------
# Verifiable membership: the EAC was founded by Kenya, Uganda and
# Tanzania; Rwanda and Burundi joined in 2007.
eac_members <- tibble::tibble(
  country    = c("Kenya", "Uganda", "Tanzania", "Rwanda", "Burundi"),
  eac_member = TRUE
)

gap_eac <- gapminder |>
  dplyr::left_join(eac_members, by = "country") |>
  dplyr::mutate(eac_member = tidyr::replace_na(eac_member, FALSE))
#> The member table is exhaustive, so NA can only mean "not a member";
#> here replace_na(..., FALSE) is legitimate.

sum(gap_eac$eac_member)
#> [1] 60   (5 EAC countries x 12 survey years each)

gap_eac |>
  dplyr::group_by(year, eac_member) |>
  dplyr::summarise(mean_life_exp = mean(lifeExp), .groups = "drop") |>
  tidyr::pivot_wider(names_from = eac_member, values_from = mean_life_exp)
#> 12 rows: one per survey year, EAC mean beside the rest of the world

# Done. Tick Module 15 in PROGRESS.md and move to the exercises.
