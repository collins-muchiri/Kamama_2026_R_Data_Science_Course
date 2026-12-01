# ============================================================
# Module 36 - Capstone project: analysis, model and report
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
#
# This is the REFERENCE pipeline: run it here on gapminder, then
# mirror it on your capstone dataset (Module 35's choice), swapping
# the lines flagged with SWAP and keeping the structure identical.
# Every stage is labeled to match the Milestone 4 rubric.
# ============================================================

# install.packages("tidymodels")  # run once, first time only
# install.packages("readr")       # run once, first time only
library(tidymodels)
library(readr)

set.seed(2026)   # fixed BEFORE any randomness: same split every run

# ---- 1. Stage 1 - Import -------------------------------------

source(file.path("data", "gapminder", "load_data.R"))

nrow(gapminder)   # 1704 rows: 142 countries x 12 five-year steps
names(gapminder)
#> country, continent, year, lifeExp, pop, gdpPercap

# SWAP for your capstone: replace the loader with
#   your_data <- readr::read_csv(file.path("data", "your-folder", "your-file.csv"))
# using the file and path recorded in your Module 35 proposal.

# ---- 2. Stage 2 - Clean --------------------------------------

# Two moves for gapminder, both audit-driven:
#   - continent to an explicit factor, so level order is deliberate
#   - log10_gdp, so income arrives on the interpretable scale: the
#     model slope will read as years per TENFOLD rise in income
gapminder <- gapminder |>
  mutate(
    continent = factor(continent),
    log10_gdp = log10(gdpPercap)
  )

# SWAP for your capstone: your Module 35 audit findings become your
# cleaning steps - factor conversions, comma-stripping (the Binti
# cash_amount_kes pattern from Module 14), unit fixes, and the
# id-level distinct() the duplicate audit called for. Clean only
# what the audit flagged, in the script, never in clicks.

# ---- 3. Stage 3 - EDA: three figures -------------------------

# Figure 1 asks how income and longevity move together in 2007.
gap_2007 <- gapminder |> filter(year == 2007)

nrow(gap_2007)   # 142 rows: one per country in 2007

fig_scatter <- ggplot(gap_2007, aes(x = log10_gdp, y = lifeExp, colour = continent)) +
  geom_point(alpha = 0.8) +
  labs(
    title = "Income and life expectancy, 2007",
    x = "GDP per capita (log10 scale)",
    y = "Life expectancy (years)"
  ) +
  theme_minimal()

fig_scatter
#> one rising cloud of countries; the curvature is why income
#> enters the model on the log scale

# Figure 2 asks how the outcome varies by group.
fig_box <- ggplot(gap_2007, aes(x = continent, y = lifeExp)) +
  geom_boxplot() +
  labs(
    title = "Life expectancy by continent, 2007",
    x = "Continent",
    y = "Life expectancy (years)"
  ) +
  theme_minimal()

fig_box
#> five boxes; the spread across continents is why continent joins
#> the model as a feature

# Figure 3 asks how one country you care about moved through history.
kenya <- gapminder |> filter(country == "Kenya")

nrow(kenya)   # 12: the five-year steps from 1952 through 2007

fig_kenya <- ggplot(kenya, aes(x = year, y = lifeExp)) +
  geom_line(linewidth = 1, colour = "forestgreen") +
  labs(
    title = "Life expectancy in Kenya, 1952-2007",
    x = "Year",
    y = "Life expectancy (years)"
  ) +
  theme_minimal()

fig_kenya
#> one rising line; the concrete story your report's reader remembers

# SWAP for your capstone: keep the three figure SHAPES (scatter of
# your two headline variables, boxplot of your response by group,
# one entity's time series) and put your columns in their places.

# ---- 4. Stage 4 - Model --------------------------------------

# Seed first, then split. The seed is set at the top of the file,
# before any randomness, so a rerun reproduces the same rows.
gap_split <- initial_split(gap_2007, prop = 0.8)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)

nrow(gap_train) + nrow(gap_test)   # 142: every country used exactly once

# The recipe holds only what the CLEAN stage did not already do:
# dummy columns for the continent factor and the zero-variance guard.
gap_rec <- recipe(lifeExp ~ log10_gdp + continent, data = gap_train) |>
  step_dummy(continent) |>
  step_zv(all_predictors())

lm_spec <- linear_reg() |> set_engine("lm") |> set_mode("regression")

gap_fit <- workflow() |>
  add_recipe(gap_rec) |>
  add_model(lm_spec) |>
  fit(data = gap_train)

gap_fit
#> the workflow: recipe, spec, and the fitted coefficients

# SWAP for your capstone: change only the formula (your response and
# features) in the recipe; keep the seed, the split, the step_dummy()
# for any categorical features, the workflow, and the spec as written.

# ---- 5. Stage 5 - Evaluate -----------------------------------

# The test rows are touched exactly once, here.
gap_results <- augment(gap_fit, new_data = gap_test)

head(gap_results |> select(country, lifeExp, .pred))
#> each test country with its predicted life expectancy

model_metrics <- metrics(gap_results, truth = lifeExp, estimate = .pred) |>
  mutate(model = "linear_reg")

model_metrics
#> rmse, mae, rsq on rows the model never saw; rmse is in years

# The lazy baseline: predict the training mean for every country.
baseline_results <- gap_test |> mutate(.pred = mean(gap_train$lifeExp))

baseline_metrics <- metrics(baseline_results, truth = lifeExp, estimate = .pred) |>
  mutate(model = "mean_baseline")

baseline_metrics
#> the lazy model's scores; compare the two rmse values - the fitted
#> model must clearly beat this to have learned anything beyond the
#> average

# ---- 6. Stage 6 - Interpret ----------------------------------

tidy(extract_fit_parsnip(gap_fit))
#> the coefficient table: intercept, the log10_gdp slope, and one
#> dummy per continent except the reference level

# Five-sentence plain-language summary (your capstone writes this in
# its own words, quoting the numbers printed above):
#   1. This model asks how much of the country-to-country variation
#      in 2007 life expectancy goes with income and continent.
#   2. Higher income goes with longer life: each tenfold rise in GDP
#      per capita is associated with about the log10_gdp slope above,
#      in years.
#   3. Holding income fixed, continents sit above or below the
#      reference by the dummy offsets printed above.
#   4. On countries the model never saw, its typical error is the
#      rmse above, in years - compared against the mean baseline.
#   5. This is an association, not proof that income causes
#      longevity: the model describes a pattern, not a lever.

# ---- 7. Stage 7 - Export -------------------------------------

dir.create("outputs", showWarnings = FALSE)

ggsave(
  file.path("outputs", "capstone_fig_scatter_2007.png"),
  plot = fig_scatter, width = 6, height = 5, dpi = 300
)
# -> a 1800 x 1500 pixel PNG (6 x 5 inches at 300 dpi)

ggsave(
  file.path("outputs", "capstone_fig_kenya_line.png"),
  plot = fig_kenya, width = 6, height = 4, dpi = 300
)
# -> a 1800 x 1200 pixel PNG (6 x 4 inches at 300 dpi)
# (fig_box can be saved the same way if your report needs it)

model_vs_baseline <- dplyr::bind_rows(model_metrics, baseline_metrics)

model_vs_baseline
#> six rows: three metrics x two models, the one-line summary a
#> reviewer reads first

readr::write_csv(model_vs_baseline, file.path("outputs", "capstone_metrics.csv"))
# -> outputs/capstone_metrics.csv

# ---- 8. Swapping in your own dataset -------------------------

# The five swap points, restated:
#   Import  -> your loader/read_csv line
#   Clean   -> the steps your Module 35 audit flagged
#   EDA     -> your columns in the same three figure shapes
#   Model   -> your formula in the recipe; everything else stays
#   Export  -> identical code, your file names
# The stages that must NOT change are the discipline stages:
#   seed before the split, baseline beside the model, limits in the
#   summary.

# Done. Tick Module 36 in PROGRESS.md and move to the exercises.
