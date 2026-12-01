# ============================================================
# Lab 05 - Reshape and join
# Course: Kamama_2026_R_Data_Science_Course
#
# Worked solution for lab-05-reshape-and-join. Run this file
# top to bottom. Expected outputs are shown as #> comments. A
# fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(tidyverse)

source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Go wide ----------------------------------------------
life_wide <- gapminder |>
  dplyr::select(country, continent, year, lifeExp) |>
  tidyr::pivot_wider(
    names_from = year,
    values_from = lifeExp,
    names_prefix = "yr"
  )

nrow(life_wide)
#> 142 (one row per country)
ncol(life_wide)
#> 14 (country, continent, and 12 survey-year columns)
names(life_wide)
#> "country" "continent" "yr1952" ... "yr2007"

# ---- 2. Go back ----------------------------------------------
life_long <- life_wide |>
  tidyr::pivot_longer(
    cols = dplyr::starts_with("yr"),
    names_to = "year",
    names_prefix = "yr",
    values_to = "lifeExp"
  ) |>
  dplyr::mutate(year = as.integer(year))

original <- gapminder |>
  dplyr::select(country, continent, year, lifeExp)

nrow(life_long |>
  dplyr::anti_join(original, by = c("country", "continent", "year", "lifeExp")))
#> 0
nrow(original |>
  dplyr::anti_join(life_long, by = c("country", "continent", "year", "lifeExp")))
#> 0 (the round trip recovered every original row; because the
#> values are only carried, never computed, nothing drifted)

# ---- 3. Two measures at once ---------------------------------
two_wide <- gapminder |>
  dplyr::select(country, year, lifeExp, gdpPercap) |>
  tidyr::pivot_wider(names_from = year, values_from = c(lifeExp, gdpPercap))

names(two_wide)
#> "country", then lifeExp_1952 ... lifeExp_2007, then
#> gdpPercap_1952 ... gdpPercap_2007

# ---- 4. Build the lookup -------------------------------------
east_africa <- tibble::tibble(
  country = c("Kenya", "Uganda", "Tanzania", "Rwanda", "Burundi"),
  iso3 = c("KEN", "UGA", "TZA", "RWA", "BDI")
)
east_africa

# ---- 5. Join -------------------------------------------------
gap_ea <- gapminder |> dplyr::left_join(east_africa, by = "country")

sum(!is.na(gap_ea$iso3))
#> 60 (5 countries x 12 survey years)
sum(is.na(gap_ea$iso3))
#> the remaining rows: countries outside the lookup, which is
#> exactly what left_join is supposed to produce

gap_ea |>
  dplyr::filter(!is.na(iso3)) |>
  dplyr::distinct(country, iso3)
#> five rows: Kenya-KEN, Uganda-UGA, Tanzania-TZA, Rwanda-RWA,
#> Burundi-BDI

# ---- 6. Audit with anti_join ---------------------------------
unmatched_gapminder <- gapminder |>
  dplyr::anti_join(east_africa, by = "country")
nrow(unmatched_gapminder)
#> 1644 (137 countries x 12 years: the rest of the world, which
#> the lookup deliberately does not cover)

unmatched_lookup <- east_africa |>
  dplyr::anti_join(gapminder, by = "country")
nrow(unmatched_lookup)
#> 0 (all five lookup countries exist in gapminder; a misspelled
#> name such as "Tansania" would appear here and ruin the join)

# ---- 7. A small payoff ---------------------------------------
gap_ea |>
  dplyr::filter(!is.na(iso3), year == 2007) |>
  dplyr::select(country, iso3, lifeExp, gdpPercap)
#> five rows, one per East African country, now carrying ISO3
#> codes ready for a shapefile or API join

# ---- Takeaways -----------------------------------------------
# Wide shapes serve spreadsheets and presentation tables; long
# shapes serve ggplot2 and models. Joins move keys between
# tables, and anti_join() in both directions is the audit that
# keeps them honest. Module 16 (EDA) builds directly on both.
