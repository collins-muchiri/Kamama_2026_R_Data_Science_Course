# Module 23 - Machine learning fundamentals with tidymodels

**Estimated time:** 3-6 hours
**Prerequisites:** Module 22 (Reproducible workflows: R Markdown, projects, here)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Frame a modeling problem as supervised or unsupervised and name its response and features.
2. Split data with `rsample::initial_split()`, explain why the testing set must stay untouched until evaluation, and fix the randomness with `set.seed()`.
3. Declare preprocessing as recipes with `step_log()`, `step_dummy()`, `step_zv()`, and `step_normalize()`.
4. Specify engine-agnostic models with parsnip (`linear_reg()` with engine `"lm"`, `decision_tree()` with engine `"rpart"`) and set their modes.
5. Bundle a recipe and a model in a `workflows::workflow()`, fit on training data only, and extract the fitted model with `extract_fit_parsnip()`.
6. Evaluate with `predict()`, `augment()`, and `yardstick::metrics()` - rmse, rsq, and mae for a numeric response, accuracy for a factor response.
7. Explain step by step how a workflow prevents leakage between training and testing data.

## 1. Two kinds of learning

Supervised learning predicts something you have observed: the model sees examples where the answer is known and learns to produce that answer for new cases. Unsupervised learning has no answers; it looks for structure among the features themselves, as clustering does in Module 25. This module is supervised end to end, with two first models: a regression that predicts a number, and a classification that predicts a category.

```r
# install.packages("tidymodels")   # run once, first time only
library(tidymodels)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)

nrow(gap_2007)    # 142: one row per country
```

## 2. Vocabulary: response, features, train and test

The language is half the battle. The response is what you predict; the features are what you predict from. A row is an example. And the data itself gets divided: the training set teaches the model, the testing set grades it once, at the very end.

```r
names(gap_2007)
#> country, continent, year, lifeExp, pop, gdpPercap
# In lifeExp ~ gdpPercap + continent: lifeExp is the response;
# gdpPercap and continent are the features. country stays out - it
# is a label that identifies the row, not a property to learn from.
```

Holding back the testing set is the whole discipline of machine learning. A model that is graded on the same rows it learned from can look excellent while having learned nothing transferable; the test score is only honest if the model never saw those rows, or any statistic computed from them, during training.

## 3. Splitting with rsample

`initial_split()` carves the data into training and testing rows; `training()` and `testing()` extract the two halves. Splitting is random, so fix the seed first - a rerun must reproduce the same split.

```r
set.seed(2026)
gap_split <- initial_split(gap_2007, prop = 0.8)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)

nrow(gap_train)                    # about 113 rows: 80 percent of 142
nrow(gap_test)                     # the remaining rows, untouched so far
nrow(gap_train) + nrow(gap_test)   # 142: every row is used exactly once
```

`prop = 0.8` sends roughly 80 percent of rows to training. When one class is rare - as with a minority outcome - the `strata` argument keeps its share similar in both halves, a move you will use in Module 24.

## 4. Recipes: preprocessing as code

A recipe declares the preprocessing once, attached to the formula, to be applied to whatever data you hand it. For the gapminder model: `step_log()` puts income on the log10 scale, `step_dummy()` turns the continent factor into dummy columns, and `step_zv()` drops zero-variance columns that carry no signal.

```r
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
```

`prep()` estimates everything the steps need from the training data; `bake()` applies it to any data. The same recipe can later be baked over the test set - and because the estimates came from training rows only, nothing leaks.

## 5. Model specifications with parsnip

A parsnip specification says what to fit, not which package does it: the model type and mode are yours, the engine is swappable. `linear_reg()` with engine `"lm"` reproduces Module 21's linear model; `decision_tree()` with engine `"rpart"` fits a classification tree using rpart, which ships with R.

```r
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
```

## 6. Workflows: bundling recipe and model

A workflow is the container that pairs a recipe with a model spec so they are fitted together and cannot drift apart.

```r
gap_fit <- workflow() |>
  add_recipe(gap_rec) |>
  add_model(lm_spec) |>
  fit(data = gap_train)

gap_fit
#> the workflow: recipe, model spec, and the fitted coefficients

tidy(extract_fit_parsnip(gap_fit))
#> the coefficient table: intercept, the log10 income slope, and one
#> dummy per continent except the reference (Africa)
```

`fit(data = gap_train)` preps the recipe on the training rows and fits the model on the baked result in one step.

## 7. First model: predicting life expectancy

With the fitted workflow, `augment()` adds predictions to the test data, and `metrics()` scores them. For a numeric response the default metric set is rmse, rsq, and mae.

```r
gap_results <- augment(gap_fit, new_data = gap_test)

head(gap_results |> select(country, lifeExp, .pred))
#> each test country with its predicted life expectancy

metrics(gap_results, truth = lifeExp, estimate = .pred)
#> rmse, rsq, mae: the default metric set for a numeric outcome

sd(gap_train$lifeExp)
#> the yardstick: a lazy model that predicted the training mean for
#> every country would score an rmse near this sd
```

Read rmse in the units of the response - years here - and ask whether the model beats the lazy alternative. The plot makes the comparison visual: points close to the diagonal are countries predicted well.

```r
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
```

## 8. Second model: iris species with a decision tree

The same four verbs - split, recipe, spec, workflow - carry a classification model. `strata = Species` keeps each of the three species' shares steady across the split, and the decision tree predicts the category directly.

```r
data(iris)
set.seed(2026)
iris_split <- initial_split(iris, prop = 0.8, strata = Species)
iris_train <- training(iris_split)
iris_test  <- testing(iris_split)

nrow(iris_train) + nrow(iris_test)   # 150: every flower used once

iris_rec <- recipe(Species ~ ., data = iris_train) |>
  step_normalize(all_numeric_predictors()) |>
  step_zv(all_predictors())

iris_fit <- workflow() |>
  add_recipe(iris_rec) |>
  add_model(tree_spec) |>
  fit(data = iris_train)

iris_results <- augment(iris_fit, new_data = iris_test)

metrics(iris_results, truth = Species, estimate = .pred_class)
#> accuracy and kap: the default metric set for a factor outcome

sum(iris_results$.pred_class != iris_results$Species)
#> the number of misclassified test flowers (computed, never guessed)

table(iris_results$Species, iris_results$.pred_class)
#> the raw errors: which species was confused with which
```

One honest note on the recipe: trees split on thresholds, not distances, so `step_normalize()` changes nothing about this tree's predictions. The step is in the recipe because it is essential for distance-based models such as nearest neighbors, and this is where you practice writing it. Expect high accuracy on iris: setosa separates cleanly from the other two species, and any errors fall in the versicolor-versus-virginica overlap.

## 9. Why workflows prevent leakage

Leakage is any route by which testing information shapes the fitted model. The recipes-and-workflow design closes the common route:

```r
# What fit(data = gap_train) does under the hood:
#   1. preps the recipe on the TRAINING rows only - means, sds,
#      factor levels, and log parameters come from training data;
#   2. fits the model on the baked training data.
# predict() and augment() then bake the TEST rows through that SAME
# prepped recipe. No statistic is ever re-estimated from test data.
```

Running the steps by hand on the full dataset - scaling all rows together, computing dummy columns from all levels present - lets test rows influence means and standard deviations, quietly inflating scores. The workflow makes the safe path the only path: the recipe is estimated once, from training data, and merely applied everywhere else. That single habit is worth more than any single model in this module.

## Key Takeaways

- Supervised learning predicts a response from features; unsupervised learning looks for structure among features alone, with no response to check against.
- `initial_split()` plus `training()` and `testing()` divide the rows; the seed fixes the split, and the testing set is touched exactly once, at evaluation.
- Recipes declare preprocessing as composable steps - `step_log()`, `step_dummy()`, `step_zv()`, `step_normalize()` - which `prep()` estimates from training data and `bake()` applies anywhere.
- Parsnip specs separate the model type and mode from the engine: `linear_reg(engine = "lm")` for regression, `decision_tree(engine = "rpart")` for classification.
- A `workflow()` bundles recipe and model, fits with `fit(data = training)`, and pairs with `augment()` and `yardstick::metrics()` - rmse, rsq, mae for numbers, accuracy for factors.
- Workflows prevent leakage by estimating every preprocessing statistic on training data only and applying it unchanged to test data.

## Checklist before Module 24

- [ ] I can define response, features, training set, and testing set, and say why the testing set waits until the end.
- [ ] I split gapminder 2007 with `set.seed()` and `initial_split()`, and the two halves sum to 142.
- [ ] I can explain what each of `step_log()`, `step_dummy()`, `step_zv()`, and `step_normalize()` does, and which models need normalization and which do not.
- [ ] I fitted both the gapminder regression and the iris decision tree through a `workflow()` and scored them with `metrics()`.
- [ ] I compared the model's rmse against `sd(gap_train$lifeExp)` and can say why that comparison matters.
- [ ] I can explain, step by step, how a workflow prevents leakage.

**Next:** Module 24 - Classification models, where the two-class case gets its own machinery: logistic regression, thresholds, confusion matrices, and ROC curves on the Binti Rising survey.

## Free YouTube video and hands-on practice

Open the [free Module 23 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-23-tidymodels-fundamentals). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
