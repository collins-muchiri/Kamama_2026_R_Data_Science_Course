# ============================================================
# Lab 07 - Model life expectancy
# Course: Kamama_2026_R_Data_Science_Course
#
# Worked solution for lab-07-model-life-expectancy. Run this
# file top to bottom. Expected outputs are shown as #> comments.
# A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
# install.packages("broom")      # run once, first time only
library(tidyverse)
library(broom)

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |> dplyr::filter(year == 2007)

# ---- 1. Describe ---------------------------------------------
summary(gap_2007$lifeExp)
summary(gap_2007$gdpPercap)

continent_summary <- gap_2007 |>
  dplyr::group_by(continent) |>
  dplyr::summarize(
    n_countries = dplyr::n(),
    median_life = median(lifeExp),
    mean_life = mean(lifeExp),
    sd_life = sd(lifeExp),
    min_life = min(lifeExp),
    max_life = max(lifeExp),
    .groups = "drop"
  )
continent_summary
#> five rows, one per continent, six summary columns

# ---- 2. Correlate --------------------------------------------
cor(gap_2007$gdpPercap, gap_2007$lifeExp)
#> the Pearson correlation of raw income with life expectancy
cor(log10(gap_2007$gdpPercap), gap_2007$lifeExp)
#> usually stronger in magnitude: logging straightens the curve
cor(gap_2007$gdpPercap, gap_2007$lifeExp, method = "spearman")
#> the rank-based value; identical with or without log10(),
#> because a log transform preserves the ORDER of the incomes
#> and Spearman only sees order

# ---- 3. Fit ---------------------------------------------------
fit_life <- lm(lifeExp ~ log10(gdpPercap) + continent, data = gap_2007)

broom::tidy(fit_life)
#> one row per coefficient: intercept, log10(gdpPercap) slope,
#> and four continent contrasts; the fifth continent is the
#> reference and has no row
broom::glance(fit_life)
#> one row of model-level statistics: r.squared, adj.r.squared,
#> statistic, p.value, and more
confint(fit_life)
#> 95 percent intervals for every coefficient

# ---- 4. Interpret --------------------------------------------
# (a) The log10(gdpPercap) estimate is the change in life
#     expectancy for a TENFOLD increase in GDP per capita (one
#     unit on the log10 scale), holding continent fixed. Read
#     the printed estimate; never trust a memorized number.
# (b) The reference continent:
sort(unique(gap_2007$continent))
#> "Africa" "Americas" "Asia" "Europe" "Oceania" - Africa sorts
#> first, so it is the reference; every other continent row in
#> tidy() is a difference FROM Africa. Cross-check: Africa is
#> the continent missing from the tidy() coefficient table.
# (c) The intercept is the fitted lifeExp for a country on the
#     reference continent at gdpPercap = 10^0 = 1 dollar. No
#     such country exists; the intercept anchors the line, it
#     is not a forecast.

# ---- 5. Predict ----------------------------------------------
# The factor must carry the model's levels for predict() to
# align the continent coding correctly.
hypothetical <- tibble::tibble(
  gdpPercap = c(500, 5000, 50000),
  continent = factor(
    "Africa",
    levels = sort(unique(as.character(gapminder$continent)))
  )
)
predict(fit_life, newdata = hypothetical)
#> three fitted values, one per tenfold income step

kenya_2007 <- gap_2007 |> dplyr::filter(country == "Kenya")
fitted_kenya <- predict(fit_life, newdata = kenya_2007)
kenya_2007$lifeExp
#> the observed 2007 value for Kenya
fitted_kenya
#> the model's estimate for a country at Kenya's income and
#> continent
kenya_2007$lifeExp - fitted_kenya
#> the residual (observed minus fitted); a small difference
#> means Kenya sits close to the income-continent pattern

# ---- 6. Check -------------------------------------------------
model_frame <- broom::augment(fit_life)

model_frame |>
  ggplot(aes(x = .fitted, y = .resid)) +
  geom_point(alpha = 0.7) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  labs(
    title = "Fitted vs residual values, 2007 model",
    x = "Fitted life expectancy (years)",
    y = "Residual (years)"
  ) +
  theme_minimal()
#> A structureless band around zero says the log10 transform did
#> its job; a curved pattern would say it did not.

# ---- Takeaways -----------------------------------------------
# Describe, correlate, transform, model, interpret, check - the
# same loop you will run on the Binti survey in the modeling
# labs. broom converts model output into tidy tibbles, which is
# what makes the interpretation steps writable and reproducible.
