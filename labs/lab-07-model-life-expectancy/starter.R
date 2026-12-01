# ============================================================
# Lab 07 - Model life expectancy
# Course: Kamama_2026_R_Data_Science_Course
#
# Replace every # TODO below with working code, then run the
# file top to bottom (Ctrl+Enter line by line, or select all
# and click Run). A fresh session is assumed.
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

# TODO 1a: summary() on gap_2007$lifeExp and gap_2007$gdpPercap

# TODO 1b: grouped summarize: one row per continent with
#          n_countries, median_life, mean_life, sd_life,
#          min_life, max_life

# ---- 2. Correlate --------------------------------------------

# TODO 2a: cor(gdpPercap, lifeExp) on the 2007 slice

# TODO 2b: cor(log10(gdpPercap), lifeExp)

# TODO 2c: cor(..., method = "spearman") and a comment on why
#          the value is unchanged by logging

# ---- 3. Fit --------------------------------------------------

# TODO 3a: fit_life <- lm(lifeExp ~ log10(gdpPercap) + continent,
#          data = gap_2007)

# TODO 3b: broom::tidy(fit_life) and broom::glance(fit_life),
#          plus confint(fit_life) if you are curious

# ---- 4. Interpret --------------------------------------------

# TODO 4a: comment: what the log10 slope means per tenfold step
#          in income

# TODO 4b: print the continent levels (sort(unique(...))) and
#          identify the reference level in a comment; cross-check
#          with the continent that is MISSING from tidy()

# TODO 4c: comment: why the intercept is not a forecast

# ---- 5. Predict ----------------------------------------------

# TODO 5a: hypothetical tibble (gdpPercap = 500, 5000, 50000;
#          continent = factor("Africa", levels = the model's
#          levels)) and predict()

# TODO 5b: predict for Kenya's 2007 row, print the observed
#          lifeExp, and compare fitted vs observed in a comment

# ---- 6. Check ------------------------------------------------

# TODO 6a: model_frame <- broom::augment(fit_life)

# TODO 6b: ggplot .fitted vs .resid with a dashed zero line,
#          then a comment on whether the cloud looks
#          structureless or curved
