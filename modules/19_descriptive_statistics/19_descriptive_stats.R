# ============================================================
# Module 19 - Descriptive statistics and distributions
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("dplyr")       # run once, first time only
library(dplyr)
# install.packages("readr")       # run once, first time only
library(readr)
# install.packages("ggplot2")     # run once, first time only
library(ggplot2)
# install.packages("janitor")     # run once, first time only
library(janitor)

# ---- 1. Setup: packages and data --------------------------

source(file.path("data", "gapminder", "load_data.R"))
binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

dim(iris)       # 150 5: 3 species, 50 flowers each
gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)  # 142: one row per country

# ---- 2. Measures of center: mean, median, and the mode ----

ages <- c(19, 20, 21, 21, 22, 23, 24, 25, 26, 27)
mean(ages)      # 22.8
median(ages)    # 22.5

# Careful: mode() in base R reports the storage type, not the
# statistical mode
mode(ages)      # "numeric"

most_frequent <- function(x) {
  freq <- table(x)
  names(freq)[which.max(freq)]
}

most_frequent(c("matatu", "boda", "matatu", "bus", "matatu"))  # "matatu"
most_frequent(binti$respondent_gender)  # modal gender in the survey

# Center of two survey variables
mean(binti$respondent_age, na.rm = TRUE)
median(binti$respondent_age, na.rm = TRUE)
mean(binti$displacement_days, na.rm = TRUE)
median(binti$displacement_days, na.rm = TRUE)

# ---- 3. Spread and position -------------------------------

x <- c(2, 4, 6, 8, 10)
var(x)            # 10
sd(x)             # 3.162 (square root of the variance)
IQR(x)            # 4
mad(x)            # 2.965 (median absolute deviation, scaled like an sd)
range(x)          # 2 10
diff(range(x))    # 8, the full width of the data

quantile(x)                       # 0%, 25%, 50%, 75%, 100%
quantile(x, 0.9)                  # 9.2: 90% of values sit at or below it
mean(x <= 6) * 100                # 60: the value 6 sits at the 60th percentile

# Position within survey data
quantile(binti$displacement_days, c(0.25, 0.5, 0.75, 0.9), na.rm = TRUE)
mean(binti$household_size <= 6, na.rm = TRUE) * 100  # percentile of size-6 households

# ---- 4. Shape: skewness -----------------------------------

# Right skew: a long tail of large values pulls the mean above the median
right_skew <- c(1, 1, 2, 2, 2, 3, 3, 4, 5, 6, 12)
mean(right_skew)     # 3.73
median(right_skew)   # 3

# Left skew: a long tail of small values pulls the mean below the median
left_skew <- c(1, 5, 6, 7, 8, 8, 9, 9, 9)
mean(left_skew)      # 6.89
median(left_skew)    # 8

# The histogram is the fastest way to see shape
hist(binti$displacement_days, main = "Displacement days",
     xlab = "Days", col = "#3A86FF")

ggplot(binti, aes(displacement_days)) +
  geom_histogram(binwidth = 5, fill = "#3A86FF", color = "white") +
  labs(x = "Displacement days", y = "Households")

# Money-like variables are usually right-skewed; log10 fixes the view
ggplot(binti |> filter(asset_loss_kes > 0), aes(asset_loss_kes)) +
  geom_histogram(bins = 25, fill = "#FF006E", color = "white") +
  scale_x_log10() +
  labs(x = "Asset loss (KES, log10 scale)", y = "Households")

# The same story in the 2007 income distribution
ggplot(gap_2007, aes(gdpPercap)) +
  geom_histogram(bins = 25, fill = "#3A86FF", color = "white") +
  scale_x_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Countries")

# ---- 5. Outliers and robust measures ----------------------

incomes <- c(30, 34, 38, 40, 42, 44, 46, 50, 54, 62)   # thousands of KES
mean(incomes)      # 44
median(incomes)    # 43
sd(incomes)        # 9.52
IQR(incomes)       # 10.5

incomes_out <- c(incomes, 220)   # one unusually high earner joins
mean(incomes_out)     # 60: dragged up by 16 thousand
median(incomes_out)   # 44: moves by one thousand
sd(incomes_out)       # 53.83: more than five times larger
IQR(incomes_out)      # 13: grows only modestly

# The same comparison on survey data
binti |>
  summarise(
    mean_days   = mean(displacement_days, na.rm = TRUE),
    median_days = median(displacement_days, na.rm = TRUE),
    sd_days     = sd(displacement_days, na.rm = TRUE),
    iqr_days    = IQR(displacement_days, na.rm = TRUE),
    mad_days    = mad(displacement_days, na.rm = TRUE)
  )

# ---- 6. Standardizing: coefficient of variation and z-scores -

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

# z-scores: how many sd a value sits from the mean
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

# ---- 7. Grouped descriptive tables ------------------------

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

# across() computes many summaries over many columns at once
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
    n_countries = n(),
    mean_life   = mean(lifeExp),
    median_life = median(lifeExp),
    min_life    = min(lifeExp),
    max_life    = max(lifeExp)
  )

# A survey table: NA-safe means and medians per county
binti |>
  group_by(county) |>
  summarise(across(
    c(household_size, displacement_days, cash_amount_kes),
    list(mean = ~ mean(.x, na.rm = TRUE),
         median = ~ median(.x, na.rm = TRUE))
  ))

# ---- 8. Contingency tables --------------------------------

tab <- table(binti$early_warning_received, binti$school_disrupted)
tab                                           # counts
prop.table(tab)                               # cell shares of the whole table
round(prop.table(tab, margin = 1) * 100, 1)   # row percentages

# janitor::tabyl() gives the same table in tidy form
binti |> janitor::tabyl(county, school_disrupted)

binti |>
  janitor::tabyl(county, school_disrupted) |>
  janitor::adorn_percentages("row") |>
  janitor::adorn_pct_formatting(digits = 1) |>
  janitor::adorn_ns()

# ---- 9. How descriptive numbers mislead -------------------

# (a) Small samples swing wildly
set.seed(42)
small_n <- replicate(1000, mean(rnorm(5, mean = 170, sd = 10)))
large_n <- replicate(1000, mean(rnorm(500, mean = 170, sd = 10)))
sd(small_n)    # about 4.47 (theory: 10 / sqrt(5))
sd(large_n)    # about 0.45 (theory: 10 / sqrt(500))

# (b) One outlier drags the mean: see Section 5 for the arithmetic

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

# A distribution plot to close: life expectancy by continent, 2007
ggplot(gap_2007, aes(lifeExp, fill = continent)) +
  geom_histogram(binwidth = 2, color = "white", show.legend = FALSE) +
  facet_wrap(~ continent, ncol = 3) +
  labs(x = "Life expectancy, 2007", y = "Countries")

# Save one figure from this module
dir.create("outputs", showWarnings = FALSE)
ggsave(
  file.path("outputs", "displacement_days_histogram.png"),
  plot = last_plot(),
  width = 7, height = 4.5, dpi = 300
)
# -> a 2100 x 1350 pixel PNG (7 x 4.5 inches at 300 dpi)

# Done. Tick Module 19 in PROGRESS.md and move to the exercises.
