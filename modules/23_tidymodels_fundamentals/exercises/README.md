# Module 23 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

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

## Exercise 1 - Split discipline (Easy)

1. Make a fresh split with `set.seed(31)` and `initial_split(gap_2007, prop = 0.75)`, and print the training and testing row counts.
2. Confirm in a comment that the two counts add to 142, and say why they must.
3. Re-run the split line a second time and confirm in a comment that the row counts are unchanged - and explain what `set.seed()` bought you.

## Exercise 2 - Recipe mechanics (Easy)

1. Build the gapminder recipe exactly as in the lesson (`step_log` base 10, `step_dummy` on continent, `step_zv`), `prep()` it on `gap_train`, and `bake()` it.
2. Confirm in a comment that `gdpPercap` now spans a few log10 units instead of tens of thousands of dollars, and that `continent` was replaced by dummy columns - state how many dummies five continents produce, and why.
3. Add a comment: what `step_zv()` looks for, and why this recipe had nothing for it to drop.

## Exercise 3 - Fit and evaluate (Medium)

1. Bundle the recipe and `linear_reg() |> set_engine("lm") |> set_mode("regression")` in a workflow, fit on `gap_train`, and `augment()` over `gap_test`.
2. Run `metrics(results, truth = lifeExp, estimate = .pred)` and record the rmse, rsq, and mae in comments.
3. Compute `sd(gap_train$lifeExp)` and add a comment judging the model against that lazy baseline.

## Exercise 4 - Preprocessing matters (Medium)

1. Build a second recipe that omits `step_log()` (keep `step_dummy` and `step_zv`), bundle it with the same linear-regression spec, and fit it on `gap_train`.
2. Score this fit on `gap_test` with `metrics()` and compare the rmse and rsq against Exercise 3's numbers in comments.
3. Add a comment: why the log10 step protected the linear model, connecting it to the residual-checking you practiced in Module 21.

## Exercise 5 - Constrain the tree (Medium)

1. Fit two iris workflows on `iris_train`: one with `decision_tree(tree_depth = 2)` and one with the unconstrained `decision_tree()`, both with engine `"rpart"` and mode `"classification"` (use the lesson's normalize-and-zv recipe).
2. Compute test-set accuracy for both with `metrics()`.
3. Add comments: which constrained itself more, and what `tree_depth = 2` limits; and whether the shallower tree's accuracy was higher, lower, or indistinguishable on this test set.

## Exercise 6 - The leakage check (Hard)

1. Build two normalize recipes: `rec_honest` prepped on `iris_train` with `recipe(Species ~ ., data = iris_train)` plus `step_normalize(all_numeric_predictors())`, and `rec_leaky` built from the FULL iris data (`recipe(Species ~ ., data = iris)`) and prepped on it.
2. Bake `iris_test` through both prepped recipes into two data frames.
3. Subtract one column of the two baked frames - for example `bake_honest$Sepal.Length - bake_leaky$Sepal.Length` - and print the first few differences.
4. Write a 3-sentence comment: what the nonzero differences prove, which recipe let test rows shape its means and standard deviations, and how the workflow construction in the lesson makes this mistake impossible.
