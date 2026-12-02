# Module 19 - Descriptive statistics and distributions

**Estimated time:** 3-6 hours
**Prerequisites:** Module 18 (Data visualization II: customization and multi-panel figures)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Compute and interpret measures of center (mean and median) and identify the mode as the most frequent value.
2. Quantify spread with `sd()`, `var()`, `IQR()`, `mad()`, and `range()`, and choose the right measure for the data at hand.
3. Locate values within a distribution using `quantile()` and percentiles.
4. Judge distribution shape from histograms and the mean-versus-median heuristic.
5. Explain why a single outlier inflates the mean and the standard deviation, and defend robust alternatives such as the median, IQR, and MAD.
6. Standardize variables with the coefficient of variation and manually computed z-scores.
7. Produce grouped descriptive tables with `dplyr::summarise()` and `across()`, contingency tables with `table()`, `prop.table()`, and `janitor::tabyl()`, and describe three ways descriptive numbers mislead (small samples, outliers, aggregation).

## 1. Setup: packages and data

Numbers summarize; distributions explain. This module pairs every summary statistic with the distribution it compresses, using three datasets: `iris` (150 rows, 3 species of 50 flowers each, built into R), the `gapminder` country-year data frame (1704 rows, 142 countries, 5 continents, no missing values), and the binti-rising synthetic household survey created for this course.

```r
# install.packages("dplyr")      # installed in earlier modules
library(dplyr)
# install.packages("readr")
library(readr)
# install.packages("ggplot2")
library(ggplot2)
# install.packages("janitor")
library(janitor)

source(file.path("data", "gapminder", "load_data.R"))
binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

dim(iris)                # 150 5
gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)           # 142, one row per country
```

## 2. Measures of center: mean, median, and the mode

The mean adds everything and divides; the median is the middle value of the sorted data. They agree when a distribution is symmetric and disagree when it is skewed, which is exactly why you should compute both.

```r
ages <- c(19, 20, 21, 21, 22, 23, 24, 25, 26, 27)
mean(ages)      # 22.8
median(ages)    # 22.5
```

The mode is the most frequent value. R has a trap here: the base function `mode()` reports the storage type of an object, not the statistical mode. There is no built-in statistical mode, so we write a three-line helper with `table()`.

```r
mode(ages)      # "numeric": the storage type, not the statistical mode

most_frequent <- function(x) {
  freq <- table(x)
  names(freq)[which.max(freq)]
}

most_frequent(c("matatu", "boda", "matatu", "bus", "matatu"))  # "matatu"
most_frequent(binti$respondent_gender)  # the modal gender in the survey
```

The mode is mainly useful for categorical data, where a mean is meaningless; for numeric data the mean and median carry most of the story.

## 3. Spread and position: sd, IQR, mad, quantiles, percentiles

Two distributions can share a center and differ completely in how spread out they are. The variance `var()` is the average squared distance from the mean; the standard deviation `sd()` is its square root, in the original units. Both are pulled by outliers. The interquartile range `IQR()` is the distance between the 25th and 75th percentiles; the median absolute deviation `mad()` is scaled so it approximates an sd for symmetric data, but it is computed from medians, so outliers barely move it.

```r
x <- c(2, 4, 6, 8, 10)
var(x)            # 10
sd(x)             # 3.162 (square root of the variance)
IQR(x)            # 4
mad(x)            # 2.965 (median absolute deviation, scaled like an sd)
range(x)          # 2 10
diff(range(x))    # 8, the full width of the data
```

Position statistics locate a value inside the distribution. `quantile()` returns the values below which a given share of the data falls; the percentile of a value is the share of the data at or below it.

```r
quantile(x)                       # 0%, 25%, 50%, 75%, 100%
quantile(x, 0.9)                  # 9.2: 90% of the values sit at or below 9.2
mean(x <= 6) * 100                # 60: the value 6 sits at the 60th percentile

# Position within survey data
quantile(binti$displacement_days, c(0.25, 0.5, 0.75, 0.9), na.rm = TRUE)
mean(binti$household_size <= 6, na.rm = TRUE) * 100  # percentile of a size-6 household
```

Reporting habit: give the median and IQR for skewed data, the mean and sd for symmetric data, and always give the quartiles when a policy question depends on where households sit in the distribution.

## 4. Shape: skewness and the mean-versus-median heuristic

Shape tells you which summary numbers to trust. The fastest formal check is the histogram; the fastest numeric check is comparing the mean with the median. When the mean is above the median, a tail of large values is pulling it up: right skew. When the mean is below the median, a tail of small values pulls it down: left skew. This course deliberately relies on that heuristic and on histograms rather than installing a skewness package; the heuristic catches almost everything that matters in practice.

```r
# Right skew: a long tail of large values pulls the mean above the median
right_skew <- c(1, 1, 2, 2, 2, 3, 3, 4, 5, 6, 12)
mean(right_skew)     # 3.73
median(right_skew)   # 3

# Left skew: a long tail of small values pulls the mean below the median
left_skew <- c(1, 5, 6, 7, 8, 8, 9, 9, 9)
mean(left_skew)      # 6.89
median(left_skew)    # 8
```

```r
hist(binti$displacement_days, main = "Displacement days",
     xlab = "Days", col = "#3A86FF")

ggplot(binti, aes(displacement_days)) +
  geom_histogram(binwidth = 5, fill = "#3A86FF", color = "white") +
  labs(x = "Displacement days", y = "Households")

# Money-like variables are typically right-skewed; a log10 axis fixes the view
ggplot(binti |> filter(asset_loss_kes > 0), aes(asset_loss_kes)) +
  geom_histogram(bins = 25, fill = "#FF006E", color = "white") +
  scale_x_log10() +
  labs(x = "Asset loss (KES, log10 scale)", y = "Households")

# The same story in gapminder's 2007 income distribution
ggplot(gap_2007, aes(gdpPercap)) +
  geom_histogram(bins = 25, fill = "#3A86FF", color = "white") +
  scale_x_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Countries")
```

A right-skewed variable that straightens out under `scale_x_log10()` is a strong hint that the logarithm, not the raw value, is the natural scale for analysis.

## 5. Outliers and robust measures

One extreme value can rewrite the mean and the standard deviation while the median barely moves. This is the single most practical reason to compute both.

```r
incomes <- c(30, 34, 38, 40, 42, 44, 46, 50, 54, 62)   # thousands of KES
mean(incomes)      # 44
median(incomes)    # 43
sd(incomes)        # 9.52
IQR(incomes)       # 10.5

incomes_out <- c(incomes, 220)   # one unusually high earner joins the group
mean(incomes_out)     # 60: dragged up by 16 thousand
median(incomes_out)   # 44: moves by one thousand
sd(incomes_out)       # 53.83: more than five times larger
IQR(incomes_out)      # 13: grows only modestly
```

The mean jumped 36 percent and the sd more than quintupled; the median moved one unit and the IQR stayed in the same territory. That asymmetry is the definition of a robust statistic. The same comparison on survey data:

```r
binti |>
  summarise(
    mean_days   = mean(displacement_days, na.rm = TRUE),
    median_days = median(displacement_days, na.rm = TRUE),
    sd_days     = sd(displacement_days, na.rm = TRUE),
    iqr_days    = IQR(displacement_days, na.rm = TRUE),
    mad_days    = mad(displacement_days, na.rm = TRUE)
  )
```

When the mean and median disagree by a lot, report the median, look for the outliers, and investigate them as data points of interest rather than deleting them silently.

## 6. Standardizing: coefficient of variation and z-scores

Raw spread is hard to compare across variables measured in different units. The coefficient of variation expresses the sd as a fraction of the mean, so it is unit-free. The z-score expresses a single value as a number of standard deviations from the mean, which puts all variables on one comparable scale.

```r
cv <- function(x, na.rm = TRUE) {
  sd(x, na.rm = na.rm) / mean(x, na.rm = na.rm)
}

x <- c(2, 4, 6, 8, 10)
cv(x) * 100    # 52.7: the sd is about 53 percent of the mean

# Which survey variable is more variable, relative to its typical size?
binti |>
  summarise(
    cv_age  = cv(respondent_age) * 100,
    cv_cash = cv(cash_amount_kes) * 100
  )
```

```r
scores <- c(55, 60, 65, 70, 75)
mean(scores)    # 65
sd(scores)      # 7.906

z_scores <- (scores - mean(scores)) / sd(scores)
round(z_scores, 3)   # -1.265 -0.632 0.000 0.632 1.265

# z-scores across the whole survey
binti_z <- binti |>
  mutate(
    displacement_z = (displacement_days - mean(displacement_days, na.rm = TRUE)) /
      sd(displacement_days, na.rm = TRUE)
  )

binti_z |>
  filter(abs(displacement_z) > 3) |>
  select(submission_id, displacement_days, displacement_z)
# any households more than 3 sd from the mean, if there are any
```

A z-score above roughly 2 or below roughly -2 deserves a second look; beyond 3 is unusual in any dataset of moderate size.

## 7. Grouped descriptive tables with summarise() and across()

Descriptive statistics become useful when computed by group. `dplyr::summarise()` collapses each group to one row; `across()` applies a set of functions to a set of columns at once, with lambda formulas (`~ mean(.x, na.rm = TRUE)`) handling missing values cleanly.

```r
iris |>
  group_by(Species) |>
  summarise(
    n = n(),
    mean_sepal = mean(Sepal.Length),
    mean_petal = mean(Petal.Length)
  )
# setosa:     sepal 5.006, petal 1.46
# versicolor: sepal 5.936, petal 4.26
# virginica:  sepal 6.588, petal 5.55

# across() computes many summaries over many columns
iris |>
  group_by(Species) |>
  summarise(across(
    c(Sepal.Length, Sepal.Width, Petal.Length, Petal.Width),
    list(mean = ~ mean(.x), sd = ~ sd(.x))
  ))

# Life expectancy by continent in 2007
gap_2007 |>
  group_by(continent) |>
  summarise(
    n_countries  = n(),
    mean_life    = mean(lifeExp),
    median_life  = median(lifeExp),
    min_life     = min(lifeExp),
    max_life     = max(lifeExp)
  )

# A survey table: NA-safe means and medians per county
binti |>
  group_by(county) |>
  summarise(across(
    c(household_size, displacement_days, cash_amount_kes),
    list(mean = ~ mean(.x, na.rm = TRUE),
         median = ~ median(.x, na.rm = TRUE))
  ))
```

Reading these tables is where Module 18 pays off: mean far above median signals a skewed group, and a small `n_countries` signals that the group average rests on little evidence.

## 8. Contingency tables: table(), prop.table(), and janitor::tabyl

When both variables are categorical, cross-tabulation replaces the mean. Base R's `table()` counts every combination; `prop.table()` converts counts to shares, with `margin = 1` giving row percentages and `margin = 2` column percentages. The janitor package's `tabyl()` does the same job with tidyverse output and friendlier printing.

```r
tab <- table(binti$early_warning_received, binti$school_disrupted)
tab                                        # counts
prop.table(tab)                            # cell shares of the whole table
round(prop.table(tab, margin = 1) * 100, 1)  # row percentages

binti |> janitor::tabyl(county, school_disrupted)

binti |>
  janitor::tabyl(county, school_disrupted) |>
  janitor::adorn_percentages("row") |>
  janitor::adorn_pct_formatting(digits = 1) |>
  janitor::adorn_ns()
```

Row percentages answer "within each row group, how are outcomes split?"; always decide deliberately between row and column percentages, because they answer different questions.

## 9. How descriptive numbers mislead

Three recurring traps deserve names. Small samples swing wildly: with 5 observations, one odd household reshapes the average. Outliers, covered in Section 5, pull means and sds while medians sit still. Aggregation can reverse a pattern entirely: a trend visible in every subgroup can disappear or flip when the groups are pooled, the phenomenon known as Simpson's paradox.

```r
# (a) Small samples swing wildly
set.seed(42)
small_n <- replicate(1000, mean(rnorm(5, mean = 170, sd = 10)))
large_n <- replicate(1000, mean(rnorm(500, mean = 170, sd = 10)))
sd(small_n)    # about 4.47 (theory: 10 / sqrt(5))
sd(large_n)    # about 0.45 (theory: 10 / sqrt(500))
# the same population, but a 5-person sample average is ten times noisier

# (b) One outlier drags the mean: see Section 5 for the full arithmetic

# (c) Aggregation can reverse a pattern: Simpson's paradox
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
# Clinic A 0.85 versus Clinic B 0.40: A looks better overall

clinics |>
  group_by(clinic, severity) |>
  summarise(recovery_rate = mean(recovered))
# Mild cases:   A 0.944 versus B 1.000 -> B is better
# Severe cases: A 0.000 versus B 0.333 -> B is better
# A only "wins" overall because it treated far more mild cases
```

The defense against all three traps is the same: look at the distribution and the group structure before trusting any single number, and report the group sizes alongside every group average.

## Key Takeaways

- Compute the mean and the median together; their gap is a free skewness diagnostic, and the median is the safer headline number for skewed data.
- `sd()` and `var()` describe symmetric data; `IQR()` and `mad()` are the robust alternatives that outliers cannot easily move.
- Quantiles and percentiles locate households within a distribution and often answer policy questions more directly than averages.
- The coefficient of variation and z-scores put differently scaled variables on one comparable footing.
- `summarise()` with `across()` produces grouped descriptive tables in one pipeline; always carry `n` (or `n_distinct()`) alongside group means.
- Small samples, outliers, and aggregation (Simpson's paradox) are the three standard ways a correct calculation delivers a wrong impression.

## Checklist before Module 20

- [ ] I can compute and interpret the mean, median, sd, IQR, MAD, and range, and say when each is appropriate.
- [ ] I can locate a value with `quantile()` and compute its percentile by hand with `mean(x <= v)`.
- [ ] I can judge the shape of a distribution from a histogram and from the mean-versus-median gap.
- [ ] I demonstrated, with my own vectors, how one outlier moves the mean and sd but not the median and IQR.
- [ ] I produced grouped tables with `summarise()` plus `across()` and contingency tables with `table()`, `prop.table()`, and `janitor::tabyl()`.
- [ ] I can explain Simpson's paradox in one sentence using the clinic example.

**Next:** Module 20 - Correlation analysis, where the distributions you can now describe start moving together, and you learn to measure how.

## Free YouTube video and hands-on practice

Open the [free Module 19 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-19-descriptive-statistics). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
