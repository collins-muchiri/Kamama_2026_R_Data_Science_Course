# Module 19 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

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

## Exercise 1 - Centers of the survey

```r
most_frequent <- function(x) {
  freq <- table(x)
  names(freq)[which.max(freq)]
}

mean(binti$respondent_age, na.rm = TRUE)
median(binti$respondent_age, na.rm = TRUE)
mean(binti$displacement_days, na.rm = TRUE)
median(binti$displacement_days, na.rm = TRUE)
most_frequent(binti$respondent_gender)
```

Read the four numbers from your console. Whenever the mean of a variable lands above its median, the distribution has a right tail of large values pulling the mean up; if the mean lands below the median, the skew is to the left. The mode is simply the value `table()` counts most often.

## Exercise 2 - Spread of lead time

```r
var(binti$lead_time_hours, na.rm = TRUE)
sd(binti$lead_time_hours, na.rm = TRUE)
IQR(binti$lead_time_hours, na.rm = TRUE)
mad(binti$lead_time_hours, na.rm = TRUE)
diff(range(binti$lead_time_hours, na.rm = TRUE))
```

If extreme outliers were present, report the IQR and the MAD: both are built from medians and quartiles, so a few extreme values move them only modestly, whereas the sd and variance square the deviations and inflate quickly.

## Exercise 3 - Position within the distribution

```r
quantile(binti$displacement_days, c(0.25, 0.5, 0.75, 0.95), na.rm = TRUE)

mean(binti$household_size <= 6, na.rm = TRUE) * 100
```

The `quantile()` call gives the displacement durations below which a quarter, half, three quarters, and 95 percent of households fall; the gap between the 25th and 75th percentiles is the IQR. The second line reports what percentage of households have six or fewer members, which places a specific household size inside the survey distribution.

## Exercise 4 - Grouped descriptive tables

```r
iris |>
  group_by(Species) |>
  summarise(across(
    c(Sepal.Length, Petal.Length),
    list(n = ~ n(), mean = ~ mean(.x), sd = ~ sd(.x))
  ))
# Sepal.Length means: setosa 5.006, versicolor 5.936, virginica 6.588
# Petal.Length means: setosa 1.46, versicolor 4.26, virginica 5.55

gap_2007 |>
  group_by(continent) |>
  summarise(
    n_countries   = n(),
    mean_lifeExp  = mean(lifeExp),
    median_lifeExp = median(lifeExp)
  )
```

Your sepal and petal means should match the documented values exactly, which is a useful check that the pipeline ran on all 150 rows (50 per species). In the gapminder table, a mean sitting above the median points to a right tail of long-lived countries within that continent; a mean below the median points to a left tail.

## Exercise 5 - z-scores

```r
binti_z <- binti |>
  mutate(
    displacement_z = (displacement_days - mean(displacement_days, na.rm = TRUE)) /
      sd(displacement_days, na.rm = TRUE)
  )

max(abs(binti_z$displacement_z), na.rm = TRUE)

binti_z |>
  filter(abs(displacement_z) > 3) |>
  select(submission_id, displacement_days, displacement_z) |>
  nrow()
```

The maximum absolute z-score shows how far the most extreme household sits from the mean in sd units, and the `nrow()` count shows whether any household crosses the 3-sd threshold. A z-score of +2 means the household experienced a displacement about two standard deviations longer than the average household in this survey.

## Exercise 6 - Contingency tables

```r
binti |>
  janitor::tabyl(county, early_action_cash_received) |>
  janitor::adorn_percentages("row") |>
  janitor::adorn_pct_formatting(digits = 1)

tab <- table(binti$early_action_cash_received, binti$county)
round(prop.table(tab, margin = 2) * 100, 1)
```

Both routes produce the same shares; `tabyl()` keeps the tidyverse output and adds counts conveniently, while `table()` plus `prop.table()` is the base R equivalent. Note the margin: here the base R table is transposed (outcome by county), so `margin = 2` gives percentages within each county column, matching `adorn_percentages("row")` on the county-by-outcome layout. The county-level share you flag is your own observation; naming it is the point of the exercise.

## Exercise 7 - Misleading descriptions

```r
incomes <- c(30, 34, 38, 40, 42, 44, 46, 50, 54, 62)
mean(incomes)      # 44
median(incomes)    # 43
sd(incomes)        # 9.31
IQR(incomes)       # 10.5

incomes_out <- c(incomes, 220)
mean(incomes_out)      # 60: up by 16 thousand, about 36 percent
median(incomes_out)    # 44: up by one thousand
sd(incomes_out)        # 53.83: more than five times larger
IQR(incomes_out)       # 13: grows only modestly

clinics <- data.frame(
  clinic    = c(rep("Clinic A", 100), rep("Clinic B", 100)),
  severity  = c(rep("Mild", 90), rep("Severe", 10),
                rep("Mild", 10), rep("Severe", 90)),
  recovered = c(rep(1, 85), rep(0, 5), rep(0, 10),
                rep(1, 10), rep(1, 30), rep(0, 60))
)

clinics |>
  group_by(clinic) |>
  summarise(recovery_rate = mean(recovered))
# Clinic A 0.85, Clinic B 0.40

clinics |>
  group_by(clinic, severity) |>
  summarise(recovery_rate = mean(recovered))
# Mild:   A 0.944, B 1.000  -> B better
# Severe: A 0.000, B 0.333  -> B better
```

The appended 220 moved the mean by 16 thousand (36 percent) and the sd by a factor of more than five, while the median moved one unit and the IQR stayed in the same range: the classic robustness contrast. The two clinic tables demonstrate Simpson's paradox: Clinic B recovers more patients within every severity stratum, yet Clinic A wins on the pooled rate because its caseload is dominated by mild cases. Your closing sentences should tie small samples (noisy averages), outliers (distorted means and sds), and aggregation (reversed group patterns) to situations from your own data work, such as reporting county averages from a handful of interviews.

## Where to go next

Tick Module 19 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 20.
