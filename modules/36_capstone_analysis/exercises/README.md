# Module 36 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Each exercise is a swap-in drill: you move one stage of the reference pipeline onto a different dataset and justify what you changed. Start every session with this setup block so all exercises run:

```r
# install.packages("tidymodels")  # run once, first time only
library(tidymodels)

data(ToothGrowth)   # 60 guinea-pig observations: len, supp, dose
```

## Exercise 1 - Import and clean swap (Easy)

1. Run the import stage for ToothGrowth and convert `supp` and `dose` to factors with `mutate()`.
2. In a comment, justify why `dose` - the supplement dose level - belongs as a factor rather than a number here.
3. In a second comment, name the one situation where you would keep `dose` numeric instead.

## Exercise 2 - EDA swap (Easy)

1. Build the two EDA figures that fit ToothGrowth's shape: a scatter of `len` against `dose` coloured by `supp`, and a boxplot of `len` by `supp`.
2. Print both figures.
3. Under each figure, add a comment stating the one question the figure answers and what it suggests (qualitatively, in your own words).

## Exercise 3 - Model swap (Medium)

1. Run the full model stage on ToothGrowth: `set.seed(2026)`, then `initial_split(ToothGrowth, prop = 0.8)`, then the recipe `len ~ dose + supp` with `step_dummy()`, then bundle with `linear_reg() |> set_engine("lm")` and fit through a `workflow()`.
2. Print the training and testing row counts and confirm in a comment that they add to 60.
3. Print the fitted workflow and, in a comment, name the reference level `step_dummy()` left out of the coefficient table.

## Exercise 4 - Evaluate swap (Medium)

1. `augment()` the ToothGrowth workflow over its test set and compute `metrics(truth = len, estimate = .pred)`.
2. Build the mean baseline (`mutate(.pred = mean(training_len))`) and compute its metrics on the same test rows.
3. In a comment, compare the two rmse values and state whether the model learned anything beyond the average - one honest sentence, even if the answer is unflattering.

## Exercise 5 - The whole pipeline, swapped (Hard)

1. Choose iris (or your capstone dataset if it is ready). Run all seven stages - import, clean, EDA, model, evaluate, interpret, export - top to bottom, with a stage-label comment above each one, mirroring the reference pipeline's structure exactly.
2. Include `set.seed(2026)` before the split, the mean baseline beside the model, and a five-sentence interpretation comment that ends with the model's limits.
3. Export one figure with `ggsave()` and a metrics CSV comparing model and baseline under `outputs/`, using file names with your dataset's name.
4. After each stage, add a one-line justification comment: what you swapped, and why the swapped-in choice fits your dataset.
