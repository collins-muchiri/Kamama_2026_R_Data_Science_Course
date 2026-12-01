# Module 19 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(dplyr)
library(readr)
library(ggplot2)
library(janitor)

source(file.path("data", "gapminder", "load_data.R"))
binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
gap_2007 <- gapminder |> filter(year == 2007)
```

## Exercise 1 - Centers of the survey (Easy)

1. Compute the mean and median of `binti$respondent_age` and `binti$displacement_days`, using `na.rm = TRUE`.
2. For each variable, add a comment stating which measure is larger and what that suggests about the shape of the distribution.
3. Use the helper below to find the modal `respondent_gender`.

```r
most_frequent <- function(x) {
  freq <- table(x)
  names(freq)[which.max(freq)]
}
```

## Exercise 2 - Spread of lead time (Easy)

1. Compute `var()`, `sd()`, `IQR()`, `mad()`, and `diff(range())` of `binti$lead_time_hours` with `na.rm = TRUE`.
2. Add a comment: if lead times contained a few extreme outliers, which two of these five numbers would you report, and why?

## Exercise 3 - Position within the distribution (Medium)

1. Compute `quantile(binti$displacement_days, c(0.25, 0.5, 0.75, 0.95), na.rm = TRUE)`.
2. Compute the percentile of a household of size 6 with `mean(binti$household_size <= 6, na.rm = TRUE) * 100`.
3. Write two sentences of plain-language interpretation, one for each result.

## Exercise 4 - Grouped descriptive tables (Medium)

1. Using `iris`, group by `Species` and summarise `n`, the mean and sd of `Sepal.Length`, and the mean and sd of `Petal.Length` in one `summarise(across(...))` call with lambda formulas.
2. Confirm your output matches the documented species means: `Sepal.Length` 5.006, 5.936, 6.588 and `Petal.Length` 1.46, 4.26, 5.55 for setosa, versicolor, virginica.
3. Group `gap_2007` by `continent` and summarise `n_countries`, `mean_lifeExp`, and `median_lifeExp`.
4. Add one sentence: for which continents does the mean-versus-median gap suggest skew, and in which direction?

## Exercise 5 - z-scores (Medium)

1. Add a `displacement_z` column to `binti` with `mutate()`, computing the z-score manually: `(x - mean(x, na.rm = TRUE)) / sd(x, na.rm = TRUE)`.
2. Report the largest absolute z-score and the number of rows with `abs(displacement_z) > 3`.
3. Add a comment interpreting what a z-score of +2 would mean in plain language.

## Exercise 6 - Contingency tables (Medium)

1. Build `janitor::tabyl(binti, county, early_action_cash_received)` and pipe it through `adorn_percentages("row")` and `adorn_pct_formatting(digits = 1)`.
2. Rebuild the same table with base R: `table()` plus `prop.table(..., margin = 1)`, rounded to one decimal.
3. Confirm in a comment that the two approaches agree, and name one county-level share you find notable.

## Exercise 7 - Misleading descriptions (Hard)

1. Compute the mean, median, sd, and IQR of the vector below (monthly earnings in thousands of KES).
2. Append the value `220` to the vector and recompute all four statistics; add a comment quantifying how much each one moved.
3. Run the clinic dataset below, compute the overall recovery rate by clinic, then the recovery rate by clinic and severity, and name the phenomenon the two tables demonstrate.
4. Write 4-6 sentences connecting the three failure modes (small samples, outliers, aggregation) to examples from your own survey work.

```r
incomes <- c(30, 34, 38, 40, 42, 44, 46, 50, 54, 62)

clinics <- data.frame(
  clinic    = c(rep("Clinic A", 100), rep("Clinic B", 100)),
  severity  = c(rep("Mild", 90), rep("Severe", 10),
                rep("Mild", 10), rep("Severe", 90)),
  recovered = c(rep(1, 85), rep(0, 5), rep(0, 10),
                rep(1, 10), rep(1, 30), rep(0, 60))
)
```
