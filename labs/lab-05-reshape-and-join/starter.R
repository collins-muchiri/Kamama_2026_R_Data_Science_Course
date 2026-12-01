# ============================================================
# Lab 05 - Reshape and join
# Course: Kamama_2026_R_Data_Science_Course
#
# Replace every # TODO below with working code, then run the
# file top to bottom (Ctrl+Enter line by line, or select all
# and click Run). A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(tidyverse)

source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Go wide ----------------------------------------------

# TODO 1: select(country, continent, year, lifeExp) and
#         pivot_wider(names_from = year, values_from = lifeExp,
#         names_prefix = "yr") into life_wide; check nrow(),
#         ncol(), and names()

# ---- 2. Go back ----------------------------------------------

# TODO 2a: pivot_longer(cols = starts_with("yr"), names_to =
#          "year", names_prefix = "yr", values_to = "lifeExp")
#          and mutate(year = as.integer(year)) into life_long

# TODO 2b: prove the round trip: anti_join() life_long against
#          the original selection in BOTH directions; both
#          checks must print 0

# ---- 3. Two measures at once ---------------------------------

# TODO 3: pivot_wider(country x year) with values_from =
#         c(lifeExp, gdpPercap) into two_wide and print
#         names(two_wide)

# ---- 4. Build the lookup -------------------------------------

# TODO 4: create east_africa with tibble(country = ..., iso3 = ...)
#         for Kenya KEN, Uganda UGA, Tanzania TZA, Rwanda RWA,
#         Burundi BDI

# ---- 5. Join -------------------------------------------------

# TODO 5a: left_join(east_africa, by = "country") onto gapminder
#          into gap_ea

# TODO 5b: count the rows with an iso3 code and the rows with NA

# TODO 5c: print distinct(country, iso3) for the matched rows

# ---- 6. Audit ------------------------------------------------

# TODO 6a: anti_join(gapminder, east_africa, by = "country") and
#          count the rows

# TODO 6b: anti_join(east_africa, gapminder, by = "country") and
#          count; explain in a comment what a nonzero result
#          would mean

# TODO 6c: print the 2007 table for the five matched countries:
#          country, iso3, lifeExp, gdpPercap
