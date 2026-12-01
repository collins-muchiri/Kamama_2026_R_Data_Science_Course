# ============================================================
# Module 23 - Machine learning fundamentals with tidymodels
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidymodels")  # run once, first time only
library(tidymodels)

# ---- 1. Setup: packages and data ----------------------------

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)    # 142: one row per country

# ---- 2. Two kinds of learning --------------------------------

# Supervised learning: predict a RESPONSE from FEATURES, using
# examples where the answer is known. Here lifeExp is the response
# and gdpPercap + continent are the features. Unsupervised learning
# (Module 25) has no response - it searches for structure among the
# features alone, like clustering countries.
names(gap_2007)
#> country, continent, year, lifeExp, pop, gdpPercap

# ---- 3. Split: training and testing --------------------------

# The golden rule: the model learns from TRAINING data only; TESTING
# data is held back and touched exactly once, at evaluation time.
set.seed(2026)                 # fix the randomness: same split every run
gap_split <- initial_split(gap_2007, prop = 0.8)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)

nrow(gap_train)                    # about 113 rows: 80 percent of 142
nrow(gap_test)                     # the rest, untouched so far
nrow(gap_train) + nrow(gap_test)   # 142: every row used exactly once

# ---- 4. Recipes: preprocessing as code -----------------------

# A recipe declares the preprocessing once, to be applied to any
# data you hand it:
# - step_log:   put income on the log10 scale (Module 21's trick)
# - step_dummy: turn the continent factor into dummy columns
# - step_zv:    drop zero-variance columns that carry no signal
gap_rec <- recipe(lifeExp ~ gdpPercap + continent, data = gap_train) |>
  step_log(gdpPercap, base = 10) |>
  step_dummy(continent) |>
  step_zv(all_predictors())

summary(gap_rec)
#> one row per variable: names, types, and roles (outcome, predictor)

gap_rec_prepped <- prep(gap_rec, training = gap_train)
bake(gap_rec_prepped, new_data = NULL) |> head()
#> lifeExp unchanged; gdpPercap now holds log10 values; continent is
#> gone, replaced by four dummy columns (Africa is the reference level)

# ---- 5. Model specifications with parsnip --------------------

# A parsnip spec says WHAT to fit, not which package does it; the
# same spec can swap engines later without touching the recipe.
lm_spec <- linear_reg() |> set_engine("lm") |> set_mode("regression")
lm_spec
#> Linear Regression Model Specification (regression),
#> computational engine: lm

tree_spec <- decision_tree() |>
  set_engine("rpart") |>
  set_mode("classification")
tree_spec
#> Decision Tree Model Specification (classification),
#> computational engine: rpart

# ---- 6. Workflows: bundle recipe and model -------------------

gap_fit <- workflow() |>
  add_recipe(gap_rec) |>
  add_model(lm_spec) |>
  fit(data = gap_train)

gap_fit
#> the workflow: recipe, model spec, and the fitted coefficients

tidy(extract_fit_parsnip(gap_fit))
#> the coefficient table: intercept, the log10 income slope, and one
#> dummy per continent except the reference (Africa)

# ---- 7. Predict, augment, and score the test set -------------

gap_results <- augment(gap_fit, new_data = gap_test)
head(gap_results |> select(country, lifeExp, .pred))
#> each test country with its predicted life expectancy

metrics(gap_results, truth = lifeExp, estimate = .pred)
#> rmse, rsq, mae: the default metric set for a numeric outcome.
#> rmse is in years - compare it with the yardstick below

sd(gap_train$lifeExp)
#> a lazy model that predicted the training mean for every country
#> would score an rmse near this sd; the fitted model must beat that
#> to have learned anything

p_pred <- ggplot(gap_results, aes(x = lifeExp, y = .pred)) +
  geom_point(alpha = 0.6) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  labs(
    title = "Predicted versus observed life expectancy, 2007",
    x = "Observed lifeExp (years)",
    y = "Predicted lifeExp (years)"
  ) +
  theme_bw()

p_pred
#> points near the dashed line are countries predicted well

# ---- 8. Second model: iris species with a decision tree ------

data(iris)
set.seed(2026)
iris_split <- initial_split(iris, prop = 0.8, strata = Species)
iris_train <- training(iris_split)
iris_test  <- testing(iris_split)

nrow(iris_train) + nrow(iris_test)   # 150: every flower used exactly once
table(iris_train$Species)
#> stratified: 40 flowers per species in training and 10 in testing
#> (0.8 x 50 = 40 per species, since iris has 3 species of 50 each)

iris_rec <- recipe(Species ~ ., data = iris_train) |>
  step_normalize(all_numeric_predictors()) |>
  step_zv(all_predictors())

# Scaling is unnecessary for trees - they split on thresholds, not
# distances - so it changes nothing about this tree's predictions.
# The step is here to practice writing it: it is essential for
# distance-based models such as nearest neighbors.

tree_fit <- workflow() |>
  add_recipe(iris_rec) |>
  add_model(tree_spec) |>
  fit(data = iris_train)

iris_results <- augment(tree_fit, new_data = iris_test)

metrics(iris_results, truth = Species, estimate = .pred_class)
#> accuracy and kap: the default metric set for a factor outcome.
#> Expect high accuracy: setosa separates cleanly, and any errors
#> fall in the versicolor-versus-virginica overlap

sum(iris_results$.pred_class != iris_results$Species)
#> the number of misclassified test flowers (computed, never guessed)

table(iris_results$Species, iris_results$.pred_class)
#> the raw errors: which species was confused with which

# ---- 9. Why workflows prevent leakage ------------------------

# - fit(data = gap_train) PREPS the recipe on training rows only:
#   means, sds, factor levels, and log parameters come from the
#   training data alone.
# - predict() and augment() then bake the test rows through that
#   SAME prepped recipe; no test information ever shapes the
#   preprocessing.
# - Running the steps by hand on the full dataset lets test rows
#   influence means and sds - leakage that quietly inflates scores.
#   The workflow makes the safe path the only path.

dir.create("outputs", showWarnings = FALSE)
ggsave(
  file.path("outputs", "gapminder_predicted_vs_observed.png"),
  plot = p_pred, width = 6, height = 6, dpi = 300
)
# -> a 1800 x 1800 pixel PNG (6 x 6 inches at 300 dpi)

# Done. Tick Module 23 in PROGRESS.md and move to the exercises.
