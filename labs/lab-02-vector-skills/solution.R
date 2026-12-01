# ============================================================
# Lab 02 - Vector skills on real country data
# Course: Kamama_2026_R_Data_Science_Course
#
# Worked solution for lab-02-vector-skills. Run this file top
# to bottom. Expected outputs are shown as #> comments. A fresh
# session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Meet the frame ---------------------------------------
nrow(gapminder)
#> 1704
ncol(gapminder)
#> 6
names(gapminder)
#> "country" "continent" "year" "lifeExp" "pop" "gdpPercap"

any(is.na(gapminder))
#> FALSE (the loader verifies this: no missing values anywhere)

# ---- 2. Logical subsetting -----------------------------------
kenya_rows <- gapminder$country == "Kenya"
class(kenya_rows)
#> "logical"
sum(kenya_rows)
#> 12 (one row per survey year, 1952-2007)

kenya <- gapminder[kenya_rows, ]
nrow(kenya)
#> 12
range(kenya$year)
#> 1952 2007
mean(kenya$lifeExp)
#> Kenya's mean life expectancy across the 12 survey years
#> (computed, never memorized)

# The NA trap: a comparison with a missing value stays missing.
c("Kenya", NA) == "Kenya"
#> TRUE NA
# If the country column had contained NA, bracket indexing with
# that logical vector would have returned whole rows of NA.
# which() converts a logical vector to integer positions and
# drops the NAs, so it is the safe variant:
kenya <- gapminder[which(gapminder$country == "Kenya"), ]

# ---- 3. Record hunting ---------------------------------------
best <- which.max(gapminder$lifeExp)
gapminder[best, c("country", "year", "lifeExp")]
#> one row: the country and survey year with the highest recorded
#> life expectancy, with the value itself (all computed)

poorest <- which.min(gapminder$gdpPercap)
gapminder[poorest, c("country", "year", "gdpPercap")]
#> one row: the lowest GDP per capita in the data

# The 1992 minimum: subset first, hunt second.
y1992 <- gapminder[gapminder$year == 1992, ]
y1992$country[which.min(y1992$lifeExp)]
#> "Rwanda"
y1992$lifeExp[which.min(y1992$lifeExp)]
#> 23.6 (a value that reflects the years of the Rwandan genocide;
#> a reminder that record values deserve a second look, not just
#> a celebration)

# ---- 4. A log-scale column -----------------------------------
gapminder$log10_gdp <- log10(gapminder$gdpPercap)
range(gapminder$log10_gdp)
#> two finite values: the low end is the poorest country-years,
#> the high end the richest

# Why log10: incomes span orders of magnitude. On the log10
# scale a tenfold income gap becomes a difference of exactly 1,
# so "log10_gdp rises by 1" means "income multiplied by 10".
10^1
#> 10
10^0.3
#> roughly 2, so a 0.3 step on the log scale is about a doubling

# ---- 5. Growth 1952 vs 2007 per continent --------------------
g1952 <- gapminder[gapminder$year == 1952, ]
g2007 <- gapminder[gapminder$year == 2007, ]

mean_1952 <- tapply(g1952$lifeExp, g1952$continent, mean)
mean_2007 <- tapply(g2007$lifeExp, g2007$continent, mean)
mean_1952
#> five named values, one per continent
mean_2007
#> five named values, one per continent

life_gain <- round(mean_2007 - mean_1952, 1)
life_gain
#> five named gains, one per continent; every continent gained
#> ground between 1952 and 2007

# The same table through dplyr:
gapminder |>
  dplyr::filter(year %in% c(1952, 2007)) |>
  dplyr::group_by(continent, year) |>
  dplyr::summarize(mean_life_exp = mean(lifeExp), .groups = "drop")
#> a 10-row tibble (5 continents x 2 years) with the same means
#> as the tapply route

# Bonus: the same logic on income.
gdp_gain <- round(
  tapply(g2007$gdpPercap, g2007$continent, mean) -
    tapply(g1952$gdpPercap, g1952$continent, mean),
  0
)
gdp_gain
#> five named income gains, one per continent

# ---- Takeaways -----------------------------------------------
# Every column of a data frame is a vector, so everything you
# practice here - logical subsetting, which.max(), tapply() -
# scales straight up to the tidyverse tools in later modules.
# The NA trap and the log-scale habit return in labs 06 and 07.
