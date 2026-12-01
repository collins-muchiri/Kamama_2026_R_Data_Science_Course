# Module 36 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(tidymodels)

data(ToothGrowth)
```

## Exercise 1 - Import and clean swap

```r
ToothGrowth <- ToothGrowth |>
  mutate(
    supp = factor(supp),
    dose = factor(dose)
  )
```

`dose` belongs as a factor because it holds three designed levels (0.5, 1, and 2) rather than a continuous measurement: as a factor, the model estimates one offset per dose instead of forcing one straight line through them, and the EDA boxplots group cleanly. You would keep `dose` numeric only if the question was about a dose-response trend across ordered amounts - for example, modeling tooth length as a function of the actual dose value - where the single slope per unit dose is the point.

## Exercise 2 - EDA swap

```r
fig_tg_scatter <- ggplot(ToothGrowth, aes(x = dose, y = len, colour = supp)) +
  geom_point(size = 2, alpha = 0.8) +
  labs(
    title = "Tooth length by dose and supplement",
    x = "Dose level",
    y = "Tooth length"
  ) +
  theme_minimal()

fig_tg_box <- ggplot(ToothGrowth, aes(x = supp, y = len)) +
  geom_boxplot() +
  labs(
    title = "Tooth length by supplement",
    x = "Supplement",
    y = "Tooth length"
  ) +
  theme_minimal()

fig_tg_scatter
fig_tg_box
```

The scatter answers "does the response rise with the dose, and does that rise differ by supplement?"; it shows tooth length climbing across dose levels within each supplement. The boxplot answers "do the two groups sit apart?"; it compares the distributions of tooth length under the two supplements. Neither comment needs a number - the EDA stage's job is to justify modeling choices, and the justification is qualitative here.

## Exercise 3 - Model swap

```r
set.seed(2026)   # before the split: same rows every run

tg_split <- initial_split(ToothGrowth, prop = 0.8)
tg_train <- training(tg_split)
tg_test  <- testing(tg_split)

nrow(tg_train) + nrow(tg_test)   # 60: every observation used exactly once
nrow(tg_train)                   # about 48: 0.8 x 60 = 48
nrow(tg_test)                    # the remainder, about 12

tg_rec <- recipe(len ~ dose + supp, data = tg_train) |>
  step_dummy(all_nominal_predictors())

tg_fit <- workflow() |>
  add_recipe(tg_rec) |>
  add_model(linear_reg() |> set_engine("lm") |> set_mode("regression")) |>
  fit(data = tg_train)

tidy(extract_fit_parsnip(tg_fit))
#> the coefficient table: intercept, dose dummies, and the supp dummy
```

The two counts add to 60 because the split partitions the rows - nothing is created or discarded; 0.8 x 60 = 48, so training holds about 48 rows and testing about 12. The reference levels are the alphabetically first ones that `step_dummy()` held out: `OJ` for `supp` and dose level `0.5` for `dose`, which is why the table has no `supp_OJ` or `dose_0.5` row - every other coefficient is read relative to those.

## Exercise 4 - Evaluate swap

```r
tg_results <- augment(tg_fit, new_data = tg_test)

metrics(tg_results, truth = len, estimate = .pred)
#> rmse, mae, rsq on rows the model never saw

baseline_results <- tg_test |> mutate(.pred = mean(tg_train$len))

metrics(baseline_results, truth = len, estimate = .pred)
#> the lazy baseline's scores on the same rows
```

Compare the two rmse values and answer in one honest sentence - for example: "The fitted model's rmse is clearly below the baseline's, so it learned structure beyond the group means" or, if the numbers are close, "The model barely beats predicting the mean, which the report should say plainly." Either verdict is acceptable; silence about the comparison is not. With a test set this small (about 12 rows), also say so: small test sets make every metric jumpier, and the report should carry that caveat.

## Exercise 5 - The whole pipeline, swapped

```r
# ---- Stage 1 - Import ----
data(iris)   # 150 flowers, 3 species; swap in your own read_csv() line

# ---- Stage 2 - Clean ----
iris <- iris |>
  mutate(Species = factor(Species))
# Justification: the audit-style check shows Species is the only
# categorical column; no missing values or duplicates were flagged.

# ---- Stage 3 - EDA ----
fig_iris_scatter <- ggplot(iris, aes(x = Petal.Length, y = Sepal.Length, colour = Species)) +
  geom_point(alpha = 0.8) +
  labs(title = "Sepal length against petal length", x = "Petal length (cm)",
       y = "Sepal length (cm)") +
  theme_minimal()

fig_iris_box <- ggplot(iris, aes(x = Species, y = Sepal.Length)) +
  geom_boxplot() +
  labs(title = "Sepal length by species", x = "Species",
       y = "Sepal length (cm)") +
  theme_minimal()

fig_iris_scatter   # relationship: sepals lengthen with petals
fig_iris_box       # group comparison: species distributions differ

# ---- Stage 4 - Model ----
set.seed(2026)
iris_split <- initial_split(iris, prop = 0.8)
iris_train <- training(iris_split)
iris_test  <- testing(iris_split)

iris_rec <- recipe(Sepal.Length ~ Petal.Length + Species, data = iris_train) |>
  step_dummy(Species) |>
  step_zv(all_predictors())

iris_fit <- workflow() |>
  add_recipe(iris_rec) |>
  add_model(linear_reg() |> set_engine("lm") |> set_mode("regression")) |>
  fit(data = iris_train)

# ---- Stage 5 - Evaluate ----
iris_results <- augment(iris_fit, new_data = iris_test)

iris_model_metrics <- metrics(iris_results, truth = Sepal.Length, estimate = .pred) |>
  mutate(model = "linear_reg")

iris_baseline <- iris_test |> mutate(.pred = mean(iris_train$Sepal.Length))

iris_baseline_metrics <- metrics(iris_baseline, truth = Sepal.Length, estimate = .pred) |>
  mutate(model = "mean_baseline")

# ---- Stage 6 - Interpret ----
# 1. The model asks how much sepal-length variation goes with petal
#    length and species.
# 2. Longer petals go with longer sepals, by the petal-length slope
#    printed in the coefficient table.
# 3. Holding petal length fixed, species differ by the dummy offsets
#    printed above, relative to the reference level setosa.
# 4. On flowers the model never saw, its typical error is the rmse
#    above, compared against the mean baseline.
# 5. This is a descriptive association in one measured sample, not
#    proof of a growth law.

# ---- Stage 7 - Export ----
dir.create("outputs", showWarnings = FALSE)

ggsave(
  file.path("outputs", "iris_capstone_fig.png"),
  plot = fig_iris_scatter, width = 6, height = 5, dpi = 300
)
# -> a 1800 x 1500 pixel PNG (6 x 5 inches at 300 dpi)

dplyr::bind_rows(iris_model_metrics, iris_baseline_metrics) |>
  readr::write_csv(file.path("outputs", "iris_capstone_metrics.csv"))
# -> outputs/iris_capstone_metrics.csv: three metrics x two models
```

The justification comments are the deliverable as much as the code: import names the source, clean cites the audit, EDA states each figure's question, the model stage points at the only line that changed (the formula), and the export uses the dataset's name in the file names. Run this once on iris, then again on your capstone data with your columns - the structure does not move.

## Where to go next

Tick Module 36 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 37.
