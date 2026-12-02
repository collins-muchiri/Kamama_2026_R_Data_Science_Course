# Module 16 - Exploratory data analysis (EDA)

**Estimated time:** 3-6 hours
**Prerequisites:** Module 15 (Data reshaping: tidyr pivots and joins)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain the EDA workflow: begin with questions, examine variation within variables, then covariation between variables.
2. Use `geom_histogram()` to study a single variable: typical values, unusual values, clusters and missing values.
3. Quantify covariation between a categorical and a numeric variable with `group_by()` plus `summarise()`, and display it with `geom_boxplot()`.
4. Use scatterplots and the log10 transformation to study two numeric variables.
5. Run a structured tour of gapminder: countries per continent, life expectancy in 2007, the `gdpPercap` skew, and population growth from 1952 to 2007.
6. Build a county profile table for the binti export and compare school disruption by early-warning status.
7. Record every finding as a one-sentence comment grounded in the printed output.

## 1. What EDA is and why it comes first

Exploratory data analysis is the systematic first pass over a dataset: you look before you model. John Tukey championed the idea in his 1977 book "Exploratory Data Analysis", and its core discipline survives unchanged - start with questions, examine how each variable varies on its own, then examine how variables vary together, and let what you see sharpen the next question. EDA is not a report stage to rush through; it is where you discover that a column has a second cluster, that a relationship is multiplicative rather than linear, or that missingness has a pattern that will break a naive analysis.

Two rules keep the work honest. First, every number you report must be computed by code you can re-run - after Module 14, nothing in your tables is hardcoded. Second, every finding is written down as a complete sentence tied to the output above it. A finding you cannot phrase as a sentence is usually a finding you have not actually understood.

## 2. Start with questions

EDA begins before any code, with questions that name variables and a comparison. Write them as comments at the top of your analysis script; they are the plan you will return to:

```r
# Questions for gapminder:
# - Which continent contributes the most countries to the data?
# - How does life expectancy vary by continent in 2007?
# - How did each continent's population change between 1952 and 2007?

# Questions for the binti export (a synthetic survey created for this course):
# - What share of households received an early warning, by county?
# - Did warned households report less school disruption than unwarned ones?
# - How many days were households displaced?
```

Each question above names its variables (`continent` and `country`; `county`, `early_warning_received`, `school_disrupted`) and a comparison. That precision is what separates an EDA from browsing.

## 3. Load the data

```r
library(tidyverse)

source(file.path("data", "gapminder", "load_data.R"))
gapminder <- tibble::as_tibble(gapminder)
#> 1704 rows x 6 columns, 142 countries, 5 continents, no NAs

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)
#> the synthetic binti-rising household export: 15 columns, five study
#> counties (Tana River, Turkana, Kilifi, Samburu, Garissa)

gap_2007 <- gapminder |> dplyr::filter(year == 2007)
```

## 4. Variation: histograms and what to look for

Variation is the tendency of a variable to take different values, and the histogram is its first picture. `geom_histogram()` bins the values and shows how many observations fall in each bin. Two decisions matter: the bin width, and what you do with `NA` values:

```r
ggplot(gapminder, aes(x = lifeExp)) +
  geom_histogram(binwidth = 2)
#> the bulk of country-years sits between roughly 40 and 70 years, with
#> a thin left tail reaching below 35

ggplot(binti, aes(x = respondent_age)) +
  geom_histogram(binwidth = 5)
#> a console note about removed rows containing non-finite values:
#> ggplot2 drops the blank ages from the binning and tells you
```

Read histograms for four things. Typical values: where the tall bars are. Unusual values: isolated bars at the edges, which are either data errors or genuinely extreme observations worth a second look. Clusters: several humps suggest the data mixes groups that deserve separate treatment. Missing values: ggplot2 removes `NA` from the binning with a console note, so the histogram tells you how many rows it silently excluded - but never let a plot be your only missingness check.

## 5. Unusual values, clusters, and missing values

Unusual values deserve code, not just squinting. gapminder's documented low point is Rwanda in 1992, at 23.6 years - a real historical catastrophe, not an error, which is exactly why unusual values must be investigated rather than deleted:

```r
round(min(gapminder$lifeExp), 1)
#> [1] 23.6

tibble::tibble(column = names(binti), n_missing = colSums(is.na(binti))) |>
  dplyr::arrange(dplyr::desc(n_missing))
#> blanks concentrate in respondent_age, girls_enrolled, lead_time_hours,
#> cash_amount_kes and asset_loss_kes: skip logic and optional
#> questions, not data corruption
```

The missing-value table above should always be run before any summary. You already know from Module 14 why those columns are blank: `lead_time_hours` is skip logic, `cash_amount_kes` and `asset_loss_kes` reflect non-recipients and non-reporters, and the blanks are valid missingness rather than corruption. Clustered variables, meanwhile, show up as multiple humps - a preview of the continent differences you will quantify in Section 8.

## 6. Covariation: grouped summaries and boxplots

Covariation is the tendency of two variables to vary together. For a categorical and a numeric variable, the grouped summary quantifies it and the boxplot displays it:

```r
gap_2007 |>
  dplyr::group_by(continent) |>
  dplyr::summarise(
    countries     = dplyr::n(),
    mean_life_exp = mean(lifeExp),
    .groups = "drop"
  )

ggplot(gap_2007, aes(x = continent, y = lifeExp)) +
  geom_boxplot()
#> five boxes: compare medians, spreads and individual points beyond
#> the whiskers
```

The same pattern answers the first binti question. A county profile table is a grouped summary with several statistics at once:

```r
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
```

## 7. Covariation: scatterplots

For two numeric variables, use `geom_point()`. The relationship between `gdpPercap` and `lifeExp` is the textbook case for a log axis, because wealth grows multiplicatively:

```r
ggplot(gap_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point()

ggplot(gap_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point() +
  scale_x_log10()
#> Finding: wealth and life expectancy rise together, and the log10
#> axis straightens the curve instead of crushing it at the left edge.
```

The binti export supports the same question among warned households, whose lead times were recorded between 24 and 95 hours:

```r
binti |>
  dplyr::filter(early_warning_received == "yes") |>
  ggplot(aes(x = lead_time_hours, y = displacement_days)) +
  geom_point()
#> filter first: unwarned households have no lead time, and their
#> blanks are valid missingness, not zero
```

## 8. A structured tour of gapminder

Work through these four questions in order; each produces a table and a one-sentence finding. First, how many countries per continent - `count()` on the distinct pairs, not on raw rows, since each country appears twelve times:

```r
gapminder |>
  dplyr::distinct(country, continent) |>
  dplyr::count(continent, name = "countries", sort = TRUE)
#> 5 rows summing to 142 countries; Africa has the most, and Oceania
#> has just two: Australia and New Zealand
```

Second, how did life expectancy vary by continent in 2007?

```r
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
```

Third, is `gdpPercap` skewed, and does a log10 axis fix the picture?

```r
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
```

Fourth, how did population grow per continent between 1952 and 2007? This combines Module 15's pivot with a grouped sum:

```r
gapminder |>
  dplyr::filter(year %in% c(1952, 2007)) |>
  dplyr::group_by(continent, year) |>
  dplyr::summarise(total_pop = sum(pop), .groups = "drop") |>
  tidyr::pivot_wider(
    names_from = year,
    values_from = total_pop,
    names_glue = "pop_{year}"
  ) |>
  dplyr::mutate(growth_ratio = pop_2007 / pop_1952) |>
  dplyr::arrange(dplyr::desc(growth_ratio))
#> Finding: every continent's total population grew between 1952 and
#> 2007, and Asia holds the largest share in both years.
```

## 9. The binti survey: county profiles and the warning question

Remember throughout that the binti-rising export is synthetic data created for this course: the numbers describe the export, not Kenya. Build the full county profile with one grouped summary, computing every statistic rather than copying it:

```r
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
```

Then the warning question, the export's central comparison - school disruption among households that were and were not warned:

```r
binti |>
  dplyr::group_by(early_warning_received) |>
  dplyr::summarise(
    households             = dplyr::n(),
    share_school_disrupted = mean(school_disrupted == "yes"),
    .groups = "drop"
  )
#> Finding: compare the two shares, then answer in one sentence whether
#> warned households reported less school disruption in this export.
```

## Key Takeaways

- EDA is a loop: questions first, then variation within variables, then covariation between them, with each result sharpening the next question.
- Read histograms for typical values, unusual values, clusters and missing values; the bin width changes the story, so try more than one.
- Unusual values must be investigated in code, not deleted on sight; some are errors, some are the most important rows in the data.
- Grouped summaries (`group_by()` + `summarise()`) quantify covariation; boxplots and scatterplots display it.
- Count missing values per column before any summary, and remember that ggplot2 drops `NA` from stats with only a console note.
- Every finding is one grounded sentence tied to printed output - and in the binti export, every number describes synthetic data.

## Checklist before Module 17

- [ ] I can write three EDA questions that each name variables and a comparison.
- [ ] I can produce a grouped summary and a matching boxplot for a categorical-numeric pair.
- [ ] I can explain what `binwidth` changes in a histogram and what ggplot2 does with `NA` values.
- [ ] I can quantify a skewed distribution with mean versus median and fix the picture with `scale_x_log10()`.
- [ ] My gapminder tour ends with four written findings, each one sentence tied to printed output.
- [ ] My binti county profile table computes every statistic with code.

**Next:** Module 17 - Data visualization I: ggplot2 fundamentals, where the summaries and comparisons from this module become properly labeled, faceted and saved figures.

## Free YouTube video and hands-on practice

Open the [free Module 16 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-16-exploratory-data-analysis). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
