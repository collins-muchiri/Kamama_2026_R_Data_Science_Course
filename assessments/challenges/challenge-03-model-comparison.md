# Challenge 3 - Model Comparison

**Phase:** 3 | **Type:** coding challenge | **Estimated effort:** 90-120 minutes

## The problem

An enthusiastic colleague claims a decision tree predicts 2007 life expectancy better than plain linear regression. Test the claim honestly. Using the gapminder data restricted to 2007 (142 countries), compare `linear_reg()` (engine `lm`) against `decision_tree()` (engine `rpart`) on the same resampling folds, with the same metrics, and with a baseline for context.

Known facts about the data: the full gapminder frame has 1704 rows and 6 columns (`country`, `continent`, `year`, `lifeExp`, `pop`, `gdpPercap`) with no missing values; the year 2007 contributes 142 rows.

## Starter code

```r
library(tidyverse)
library(tidymodels)

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |>
  filter(year == 2007) |>
  select(lifeExp, gdpPercap, pop, continent)

set.seed(2026)  # Record your own seed and keep it fixed

gap_split <- initial_split(gap_2007, strata = lifeExp)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)

gap_folds <- vfold_cv(gap_train, v = 5, strata = lifeExp)

gap_recipe <- recipe(lifeExp ~ ., data = gap_train) |>
  step_log(gdpPercap, pop) |>
  step_dummy(all_nominal_predictors())

linear_spec <- linear_reg() |> set_engine("lm")
tree_spec   <- decision_tree() |> set_engine("rpart") |> set_mode("regression")

# Evaluate both specifications on the same folds with fit_resamples() and a
# shared metric_set(). Compute a mean-based baseline for comparison. Then fit
# the better model once on the full training set and evaluate a single time on
# the test set. Finish with a five-sentence plain-language interpretation.
```

## Acceptance criteria

- [ ] `set.seed()` is called before the first random operation, and the chosen value is documented in a comment.
- [ ] The recipe is built from training data only and lives inside a workflow for each model, so no statistic from held-out data leaks into fitting.
- [ ] Both models are evaluated with `fit_resamples()` on the identical `vfold_cv()` folds using one shared `metric_set()` (for example RMSE, MAE, and rsq).
- [ ] A baseline is reported next to the resampled metrics: the RMSE of simply predicting the training-set mean life expectancy for everyone.
- [ ] The test set is used exactly once, at the end, for the chosen model only.
- [ ] The script ends with a five-sentence plain-language interpretation that answers: which model wins on the resampled metrics, does either beat the baseline meaningfully, which model you would ship, and how confident you are given the small number of rows.
- [ ] The script runs top to bottom from a fresh session; the code uses the native pipe `|>`, snake_case names, and no `sapply()`.

## Hints

- Wrap each specification with `workflow() |> add_recipe(gap_recipe) |> add_model(...)`, then call `fit_resamples(gap_folds)` and collect results with `collect_metrics()`.
- The baseline RMSE can be computed directly: `sqrt(mean((gap_train$lifeExp - mean(gap_train$lifeExp))^2))`.
- Remember the units: RMSE here is measured in years of life expectancy, which makes it easy to explain to a non-technical reader.
- A model that beats the baseline by a trivial margin is not yet a useful model; say so plainly if that is what you find.
- If the tree's resampled metrics come out clearly worse than the linear model's, that is a finding, not a failure: report it and reason about why.
