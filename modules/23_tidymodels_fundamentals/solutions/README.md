# Module 23 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(tidymodels)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
data(iris)

set.seed(2026)
gap_split <- initial_split(gap_2007, prop = 0.8)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)

set.seed(2026)
iris_split <- initial_split(iris, prop = 0.8, strata = Species)
iris_train <- training(iris_split)
iris_test  <- testing(iris_split)
```

## Exercise 1 - Split discipline

```r
set.seed(31)
gap_split75 <- initial_split(gap_2007, prop = 0.75)

nrow(training(gap_split75))   # about 106-107 rows: 0.75 x 142 = 106.5
nrow(testing(gap_split75))    # the remainder
nrow(training(gap_split75)) + nrow(testing(gap_split75))
#> 142: every row is used exactly once
```

The two counts must add to 142 because the split partitions the rows - nothing is created or discarded, so any other total would signal a bug. Re-running the split prints the same counts because `set.seed(31)` fixes the random draw before it happens; without the seed, a rerun would draw different rows and every later result would be irreproducible.

## Exercise 2 - Recipe mechanics

```r
gap_rec <- recipe(lifeExp ~ gdpPercap + continent, data = gap_train) |>
  step_log(gdpPercap, base = 10) |>
  step_dummy(continent) |>
  step_zv(all_predictors())

baked <- bake(prep(gap_rec, training = gap_train), new_data = NULL)
head(baked)
range(baked$gdpPercap)
```

The transformed `gdpPercap` now spans a few log10 units rather than tens of thousands of dollars, which is exactly the Module 21 tenfold interpretation on the model's scale. Five continents produce four dummy columns, because `step_dummy()` keeps one level out as the reference (Africa, alphabetically first) and encodes the rest relative to it. `step_zv()` looks for predictor columns with zero variance - the same value in every training row - which carry no information; every column here varies, so nothing was dropped.

## Exercise 3 - Fit and evaluate

```r
lm_spec <- linear_reg() |> set_engine("lm") |> set_mode("regression")

gap_fit <- workflow() |>
  add_recipe(gap_rec) |>
  add_model(lm_spec) |>
  fit(data = gap_train)

gap_results <- augment(gap_fit, new_data = gap_test)

metrics(gap_results, truth = lifeExp, estimate = .pred)
#> rmse, rsq, mae

sd(gap_train$lifeExp)
```

The metrics print rmse, rsq, and mae for the test predictions; rmse is in years, so it reads directly against the spread of the outcome. `sd(gap_train$lifeExp)` is the error a lazy model would earn by predicting the training mean for every country - the fitted model must beat that yardstick to have learned anything beyond the average.

## Exercise 4 - Preprocessing matters

```r
gap_rec_raw <- recipe(lifeExp ~ gdpPercap + continent, data = gap_train) |>
  step_dummy(continent) |>
  step_zv(all_predictors())

gap_fit_raw <- workflow() |>
  add_recipe(gap_rec_raw) |>
  add_model(lm_spec) |>
  fit(data = gap_train)

metrics(augment(gap_fit_raw, new_data = gap_test), truth = lifeExp, estimate = .pred)
```

Compare the two metrics tables: without the log10 step the linear model must fit a straight line to a curved income-life-expectancy relationship, so the rmse rises and rsq falls relative to Exercise 3. This is the same curvature the Module 21 residuals-versus-fitted plot exists to reveal - the recipe fixes it before fitting instead of diagnosing it after.

## Exercise 5 - Constrain the tree

```r
iris_rec <- recipe(Species ~ ., data = iris_train) |>
  step_normalize(all_numeric_predictors()) |>
  step_zv(all_predictors())

fit_tree <- function(spec) {
  workflow() |>
    add_recipe(iris_rec) |>
    add_model(spec) |>
    fit(data = iris_train) |>
    augment(new_data = iris_test)
}

shallow <- fit_tree(decision_tree(tree_depth = 2) |>
  set_engine("rpart") |> set_mode("classification"))
full <- fit_tree(decision_tree() |>
  set_engine("rpart") |> set_mode("classification"))

metrics(shallow, truth = Species, estimate = .pred_class)
metrics(full, truth = Species, estimate = .pred_class)
```

`tree_depth = 2` limits the tree to two splits from the root, a much stronger constraint than the default, which grows splits until they stop paying. On this test set the accuracies are typically indistinguishable or the deeper tree slightly better, because iris is nearly solved by a couple of well-chosen thresholds; the constraint's cost only shows when the structure needs more splits than the cap allows.

## Exercise 6 - The leakage check

```r
rec_honest <- recipe(Species ~ ., data = iris_train) |>
  step_normalize(all_numeric_predictors())

rec_leaky <- recipe(Species ~ ., data = iris) |>
  step_normalize(all_numeric_predictors())

bake_honest <- bake(prep(rec_honest, training = iris_train), new_data = iris_test)
bake_leaky  <- bake(prep(rec_leaky,  training = iris),       new_data = iris_test)

head(bake_honest$Sepal.Length - bake_leaky$Sepal.Length)
#> nonzero: the same flowers received two different scaled values
```

The nonzero differences prove the two recipes scaled the same flowers differently, so one of them used information the other did not have. The leaky recipe is the culprit: it prepped its means and standard deviations on the full data, so test rows helped set the statistics later applied to those same test rows. The lesson's workflow makes this mistake impossible because `fit(data = training)` preps the recipe on training rows only, and prediction merely bakes new data through that frozen recipe.

## Where to go next

Tick Module 23 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 24.
