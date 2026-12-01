# Module 16 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Overall survey profile (Easy)

```r
library(tidyverse)

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)

binti |>
  dplyr::summarise(
    households          = dplyr::n(),
    mean_household_size = mean(household_size),
    share_female        = mean(respondent_gender == "female"),
    mean_respondent_age = mean(respondent_age, na.rm = TRUE),
    n_missing_age       = sum(is.na(respondent_age))
  )
```

The row describes the whole export: every statistic is computed by the code above, so your finding should simply read the numbers aloud in one sentence, for example the mean household size and the share of female respondents. The missing-age count belongs next to the mean age because `na.rm = TRUE` silently excludes those rows; the mean is an average over complete ages only, and the reader cannot judge it without knowing how many were excluded.

## Exercise 2 - Countries per continent (Easy)

```r
source(file.path("data", "gapminder", "load_data.R"))
gapminder <- tibble::as_tibble(gapminder)

countries_by_continent <- gapminder |>
  dplyr::distinct(country, continent) |>
  dplyr::count(continent, name = "countries", sort = TRUE)

countries_by_continent

stopifnot(
  nrow(countries_by_continent) == 5,
  sum(countries_by_continent$countries) == 142
)
```

`distinct()` first, because counting raw rows would report each country twelve times, once per survey year. The table has one row per continent, the countries sum to gapminder's 142, and your finding should name Africa as the largest contributor and Oceania as the smallest, with just Australia and New Zealand.

## Exercise 3 - Life expectancy in 2007 (Medium)

```r
gap_2007 <- gapminder |> dplyr::filter(year == 2007)

life_exp_2007 <- gap_2007 |>
  dplyr::group_by(continent) |>
  dplyr::summarise(
    countries       = dplyr::n(),
    min_life_exp    = min(lifeExp),
    median_life_exp = median(lifeExp),
    max_life_exp    = max(lifeExp),
    .groups = "drop"
  )

life_exp_2007

ggplot(gap_2007, aes(x = continent, y = lifeExp)) +
  geom_boxplot()

stopifnot(nrow(life_exp_2007) == 5)
```

A correct finding reads: Africa has the lowest median life expectancy in 2007 and the widest spread, while Oceania's two countries sit above every other continent's median. The boxplot should show the same story visually - compare medians and the length of the boxes before you trust the table alone.

## Exercise 4 - The skew, quantified (Medium)

```r
gdp_skew_2007 <- gap_2007 |>
  dplyr::group_by(continent) |>
  dplyr::summarise(
    mean_gdp_percap   = mean(gdpPercap),
    median_gdp_percap = median(gdpPercap),
    .groups = "drop"
  ) |>
  dplyr::mutate(skew_ratio = mean_gdp_percap / median_gdp_percap) |>
  dplyr::arrange(dplyr::desc(skew_ratio))

gdp_skew_2007

ggplot(gap_2007, aes(x = gdpPercap)) +
  geom_histogram(bins = 30) +
  scale_x_log10()
```

Name the continent with the largest `skew_ratio` from your printed table - the code, not this text, decides which one it is. A ratio above 1 means the mean exceeds the median, the signature of a right-skewed distribution: a few very wealthy countries pull the mean up while the median stays where most countries are, and the log10 histogram turns the crowded left edge into a readable, roughly symmetric shape.

## Exercise 5 - Girls enrolled, carefully (Medium)

```r
enrolled_summary <- binti |>
  dplyr::summarise(
    n_missing         = sum(is.na(girls_enrolled)),
    mean_enrolled     = mean(girls_enrolled, na.rm = TRUE),
    share_any_enrolled = mean(girls_enrolled > 0, na.rm = TRUE)
  )

enrolled_summary

ggplot(binti, aes(x = girls_enrolled)) +
  geom_bar()

stopifnot(
  enrolled_summary$n_missing + sum(!is.na(binti$girls_enrolled)) ==
    nrow(binti)
)
```

The `stopifnot()` check confirms that every row is either observed or missing - a completeness audit in one line. Your finding reads the three numbers in one sentence, and the second sentence explains that the blanks are unknown counts (the question was not answered, as in Module 14), so they are excluded from the mean and the share rather than treated as zero enrolled girls.

## Exercise 6 - Your own two questions (Hard)

```r
# Question 1: does losing school materials differ by cash receipt status?
binti |>
  dplyr::group_by(early_action_cash_received) |>
  dplyr::summarise(
    households            = dplyr::n(),
    share_materials_lost  = mean(school_materials_lost == "yes"),
    .groups = "drop"
  )

# Question 2: how does displacement vary by county?
ggplot(binti, aes(x = county, y = displacement_days)) +
  geom_boxplot()

# Completeness guard implied by the shares above:
stopifnot(
  all(binti$school_materials_lost %in% c("yes", "no")),
  all(binti$displacement_days >= 0)
)
```

Each question names variables and a comparison before any code, the summary and the plot answer them, and each finding is one sentence reading its own printed output. The `stopifnot()` guards encode what the summaries assume: the yes/no column contains only yes and no, and displacement days are never negative. If either share or spread surprises you, that is the loop working - a sharper question for the next pass.

## Where to go next

Tick Module 16 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 17.
