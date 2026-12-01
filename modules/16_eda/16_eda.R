# ============================================================
# Module 16 - Exploratory data analysis (EDA)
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

# ---- 2. The EDA workflow -------------------------------------
# Start with questions that name variables and a comparison. EDA is a
# loop: question, summarize or visualize, sharpen the question.
#
# Questions for gapminder:
# - Which continent contributes the most countries to the data?
# - How does life expectancy vary by continent in 2007?
# - How did each continent's population change between 1952 and 2007?
#
# Questions for the binti export (a synthetic survey created for this
# course):
# - What share of households received an early warning, by county?
# - Did warned households report less school disruption than unwarned ones?
# - How many days were households displaced?

# ---- 3. Load the data ----------------------------------------
# gapminder: 1704 rows x 6 columns, 142 countries, 5 continents, no NAs
source(file.path("data", "gapminder", "load_data.R"))
gapminder <- tibble::as_tibble(gapminder)

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)
#> the synthetic binti-rising export: 15 columns, five study counties

gap_2007 <- gapminder |> dplyr::filter(year == 2007)

# ---- 4. Variation: histograms --------------------------------
# geom_histogram() bins a variable and counts observations per bin.
# Look for typical values, unusual values, clusters, and missing
# values. Try more than one binwidth.
ggplot(gapminder, aes(x = lifeExp)) +
  geom_histogram(binwidth = 2)
#> the bulk of country-years sits between roughly 40 and 70 years, with
#> a thin left tail reaching below 35

ggplot(binti, aes(x = respondent_age)) +
  geom_histogram(binwidth = 5)
#> a console note about removed rows containing non-finite values:
#> ggplot2 drops the blank ages from the binning and tells you

# ---- 5. Unusual values, clusters, and missing values ---------
# Investigate unusual values in code instead of deleting on sight.
# gapminder's documented low point is Rwanda in 1992:
round(min(gapminder$lifeExp), 1)
#> [1] 23.6

# Missingness is a finding too. Count NAs per column BEFORE any summary:
tibble::tibble(
  column    = names(binti),
  n_missing = colSums(is.na(binti))
) |>
  dplyr::arrange(dplyr::desc(n_missing))
#> blanks concentrate in respondent_age, girls_enrolled, lead_time_hours,
#> cash_amount_kes and asset_loss_kes: skip logic and optional
#> questions, not data corruption (see Module 14)

# ---- 6. Covariation: grouped summaries and boxplots ----------
# A categorical and a numeric variable: summarise, then display.
gap_2007 |>
  dplyr::group_by(continent) |>
  dplyr::summarise(
    countries     = dplyr::n(),
    mean_life_exp = mean(lifeExp),
    .groups = "drop"
  )

ggplot(gap_2007, aes(x = continent, y = lifeExp)) +
  geom_boxplot()
#> five boxes: compare medians, spreads, and points beyond the whiskers

# The same pattern on binti, household size by county:
binti |>
  dplyr::group_by(county) |>
  dplyr::summarise(
    households          = dplyr::n(),
    mean_household_size = mean(household_size),
    .groups = "drop"
  )

ggplot(binti, aes(x = county, y = household_size)) +
  geom_boxplot()
#> one box per county; household sizes range from 3 to 10 in this export

# ---- 7. Covariation: scatterplots ----------------------------
# Two numeric variables. gdpPercap grows multiplicatively, so try a
# log axis and compare the two pictures.
ggplot(gap_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point()

ggplot(gap_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point() +
  scale_x_log10()
#> Finding: wealth and life expectancy rise together, and the log10
#> axis straightens the curve instead of crushing it at the left edge.

# Binti, among warned households only (their lead times ran 24-95
# hours; unwarned households have a valid blank, not a zero):
binti |>
  dplyr::filter(early_warning_received == "yes") |>
  ggplot(aes(x = lead_time_hours, y = displacement_days)) +
  geom_point()

# ---- 8. A structured tour of gapminder -----------------------
# Question 1: countries per continent. Count distinct pairs, not raw
# rows - each country appears once per survey year.
gapminder |>
  dplyr::distinct(country, continent) |>
  dplyr::count(continent, name = "countries", sort = TRUE)
#> Finding: 5 rows summing to 142 countries; Africa has the most, and
#> Oceania has just two: Australia and New Zealand.

# Question 2: life expectancy by continent in 2007.
gap_2007 |>
  dplyr::group_by(continent) |>
  dplyr::summarise(
    countries       = dplyr::n(),
    min_life_exp    = min(lifeExp),
    median_life_exp = median(lifeExp),
    max_life_exp    = max(lifeExp),
    .groups = "drop"
  )
#> Finding: Africa has the lowest median and the widest spread in 2007;
#> Oceania's two countries sit above every other continent's median.

# Question 3: the gdpPercap skew, and the log10 fix.
gap_2007 |>
  dplyr::summarise(
    mean_gdp_percap   = mean(gdpPercap),
    median_gdp_percap = median(gdpPercap)
  )
#> Finding: the mean sits well above the median - a strongly
#> right-skewed distribution pulled by a few very wealthy countries.

ggplot(gap_2007, aes(x = gdpPercap)) +
  geom_histogram(bins = 30) +
  scale_x_log10()
#> Finding: on the log10 scale the histogram becomes roughly symmetric.

# Question 4: population growth per continent, 1952 vs 2007. This
# reuses the Module 15 pivot on top of a grouped sum.
gapminder |>
  dplyr::filter(year %in% c(1952, 2007)) |>
  dplyr::group_by(continent, year) |>
  dplyr::summarise(total_pop = sum(pop), .groups = "drop") |>
  tidyr::pivot_wider(
    names_from  = year,
    values_from = total_pop,
    names_glue  = "pop_{year}"
  ) |>
  dplyr::mutate(growth_ratio = pop_2007 / pop_1952) |>
  dplyr::arrange(dplyr::desc(growth_ratio))
#> Finding: every continent's total population grew between 1952 and
#> 2007, and Asia holds the largest share in both years.

# ---- 9. The binti survey -------------------------------------
# NOTE: binti-rising is a synthetic export created for this course;
# every number below describes the export, not Kenya.

# County profile: one grouped summary, every statistic computed.
county_profile <- binti |>
  dplyr::group_by(county) |>
  dplyr::summarise(
    households              = dplyr::n(),
    mean_household_size     = mean(household_size),
    share_warned            = mean(early_warning_received == "yes"),
    share_cash              = mean(early_action_cash_received == "yes"),
    mean_displacement_days  = mean(displacement_days),
    .groups = "drop"
  )
county_profile
#> Finding: one profile per county; name the counties with the highest
#> and lowest warning share when you write the sentence.

# The warning question: school disruption by warning status.
binti |>
  dplyr::group_by(early_warning_received) |>
  dplyr::summarise(
    households             = dplyr::n(),
    share_school_disrupted = mean(school_disrupted == "yes"),
    .groups = "drop"
  )
#> Finding: compare the two shares, then answer in one sentence whether
#> warned households reported less school disruption in this export.

# ---- 10. Findings as sentences -------------------------------
# Close every EDA by turning the printed outputs into sentences:
#
# 1. Africa contributes the most gapminder countries; Oceania two.
# 2. In 2007, Africa's median life expectancy is the lowest and its
#    spread the widest; Oceania's two countries top every median.
# 3. gdpPercap is strongly right-skewed; the mean exceeds the median.
# 4. Every continent's population grew from 1952 to 2007; Asia largest.
#
# For binti, write the sentence only after reading the county profile
# and the warning table above. A finding you cannot phrase as a
# sentence is a finding you have not yet understood.

# Done. Tick Module 16 in PROGRESS.md and move to the exercises.
