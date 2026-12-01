# Module 16 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis. Each exercise must end with at least one one-sentence written finding tied to the printed output.

## Exercise 1 - Overall survey profile (Easy)

1. Run the starter code to read the binti export.
2. Summarize the whole export in one row: `households = n()`, `mean_household_size`, `share_female = mean(respondent_gender == "female")`, `mean_respondent_age = mean(respondent_age, na.rm = TRUE)`, and `n_missing_age = sum(is.na(respondent_age))`.
3. Print the row.
4. Write a one-sentence finding, and state in a second sentence why the missing-age count belongs next to the mean age.

```r
library(tidyverse)

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  show_col_types = FALSE,
  progress = FALSE
)
```

## Exercise 2 - Countries per continent (Easy)

1. Load gapminder with the course loader and convert it with `tibble::as_tibble()`.
2. Build the countries-per-continent table: `distinct(country, continent)` then `count(continent, name = "countries", sort = TRUE)`.
3. Use `stopifnot()` to assert that the table has 5 rows and that `sum(countries)` equals 142.
4. Write a one-sentence finding naming the continents with the most and fewest countries.

## Exercise 3 - Life expectancy in 2007 (Medium)

1. Filter gapminder to 2007 and, per continent, summarize `countries = n()`, `min_life_exp = min(lifeExp)`, `median_life_exp = median(lifeExp)` and `max_life_exp = max(lifeExp)`.
2. Draw the matching `geom_boxplot()`.
3. Use `stopifnot()` to assert the summary has 5 rows.
4. Write a one-sentence finding naming the continent with the lowest median and the continent (or continents) whose countries sit above every other median.

## Exercise 4 - The skew, quantified (Medium)

1. On the 2007 rows, compute per continent: `mean_gdp_percap = mean(gdpPercap)`, `median_gdp_percap = median(gdpPercap)`, and `skew_ratio = mean_gdp_percap / median_gdp_percap`.
2. Arrange by `skew_ratio` in descending order.
3. Draw a histogram of `gdpPercap` for 2007 with `geom_histogram(bins = 30)` and add `scale_x_log10()`.
4. Write a one-sentence finding naming the continent with the largest `skew_ratio`, and a second sentence explaining what a ratio above 1 means for the shape of the distribution.

## Exercise 5 - Girls enrolled, carefully (Medium)

1. Compute in one summary: `n_missing = sum(is.na(girls_enrolled))`, `mean_enrolled = mean(girls_enrolled, na.rm = TRUE)`, and `share_any_enrolled = mean(girls_enrolled > 0, na.rm = TRUE)`.
2. Draw the distribution with `ggplot(binti, aes(x = girls_enrolled)) + geom_bar()`.
3. Use `stopifnot()` to assert that `n_missing` plus the number of observed values equals the total number of rows in the export.
4. Write a one-sentence finding, and a second sentence explaining why the blanks are unknown counts rather than zeros.

## Exercise 6 - Your own two questions (Hard)

1. Write two EDA questions about the binti export, each naming variables and a comparison. Good candidates: does the share of households losing school materials differ by cash receipt status? How does displacement vary by county?
2. For question one, produce a grouped summary with `group_by()` and `summarise()` that includes `households = n()` and at least one share or mean.
3. For question two, produce one boxplot or scatterplot with a `filter()` if any variable has structural blanks.
4. Write one one-sentence finding per question, each tied to its printed output, and remember the export is synthetic course data.
5. Use `stopifnot()` at least once to assert something your summaries imply (for example, that shares are between 0 and 1).
