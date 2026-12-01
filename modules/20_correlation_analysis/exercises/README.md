# Module 20 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(ggplot2)
library(dplyr)
library(tidyr)
library(readr)

source(file.path("data", "gapminder", "load_data.R"))
binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
gap_2007 <- gapminder |> filter(year == 2007)
```

## Exercise 1 - First correlations (Easy)

1. Compute `cor()` and `cov()` for `binti$respondent_age` and `binti$household_size`, using `use = "complete.obs"` in both calls.
2. Write one plain-language sentence describing the sign and strength of the correlation.
3. Add a comment explaining why correlation values are comparable across variable pairs but covariance values are not.

## Exercise 2 - Pearson versus Spearman (Easy)

1. Compute both the Pearson and the Spearman correlation of `gdpPercap` and `lifeExp` in `gap_2007`.
2. Compute both methods for `binti$respondent_age` and `binti$displacement_days`, using `use = "complete.obs"`.
3. Add a comment: for which pair do the two methods differ more, and what feature of the data would explain that?

## Exercise 3 - cor.test() and reporting (Medium)

1. Run `ct <- cor.test(gap_2007$lifeExp, log10(gap_2007$gdpPercap))`.
2. Extract `ct$estimate`, `ct$p.value`, and `ct$conf.int`.
3. Write the full reporting sentence in a comment, with the estimate, confidence bounds, sample size, and scale (log10 income) all named.

## Exercise 4 - Outlier stress test (Medium)

Use these exact starter vectors:

```r
base_x <- 1:10
base_y <- 2 * base_x + c(0.1, -0.1, 0.2, -0.2, 0.1, -0.1, 0.2, -0.2, 0.1, 0.3)
```

1. Compute the Pearson and Spearman correlations of `base_x` and `base_y`.
2. Append the point `(10, 60)`: `x2 <- c(base_x, 10)` and `y2 <- c(base_y, 60)`, then recompute both correlations.
3. Add a comment: which method moved more, and why in one sentence?
4. Plot the extended data with `geom_point()` and `geom_smooth(method = "lm")` to see the leverage the single point exerts.

## Exercise 5 - Correlation heatmap (Medium)

1. Build a correlation matrix over these survey columns, with `use = "pairwise.complete.obs"`:

```r
numeric_cols <- c("respondent_age", "household_size", "girls_enrolled",
                  "lead_time_hours", "cash_amount_kes", "displacement_days",
                  "asset_loss_kes", "school_materials_lost")
```

2. Reshape the matrix to long form (`data.frame()` with the row names as `var1`, then `pivot_longer()`) and plot it with `geom_tile()` plus `scale_fill_gradient2(low = "#B2182B", mid = "white", high = "#2166AC", midpoint = 0, limits = c(-1, 1))`.
3. Add a comment naming the strongest positive pair and the strongest negative pair in the matrix.

## Exercise 6 - Within-continent correlations (Medium)

1. Group `gap_2007` by `continent` and summarise `n`, the raw Pearson correlation of `gdpPercap` and `lifeExp`, and the correlation with `log10(gdpPercap)`.
2. Print the pooled correlations for comparison (raw and log10).
3. Add a comment on Oceania: what does its `n` tell you about how much to trust its r?

## Exercise 7 - Range restriction and causal writing (Hard)

1. Compute the pooled correlation of `gdpPercap` and `lifeExp` in `gap_2007`; then recompute it separately for countries below the median `gdpPercap` and for countries at or above it.
2. Add a comment explaining range restriction in plain language, using your three numbers.
3. Choose one variable pair from your Exercise 5 heatmap and write three sentences in a comment: what correlates with what, one plausible confounder that could produce the pattern, and why the correlation alone does not establish causation.
