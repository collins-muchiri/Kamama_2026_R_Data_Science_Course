# Module 21 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(ggplot2)
library(dplyr)
library(broom)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
data(ToothGrowth)
```

## Exercise 1 - First regression (Easy)

1. Fit `fit <- lm(len ~ dose, data = ToothGrowth)` and print `coef(fit)`.
2. Add comments interpreting the intercept and the slope in plain language, including the units (millimeters of tooth length per milligram of vitamin C).
3. Predict the tooth length at dose 1.5 by hand, as `intercept + slope * 1.5` using the coefficients, and confirm the value with `predict(fit, data.frame(dose = 1.5))`.

## Exercise 2 - Reading summary and confidence intervals (Easy)

1. Extract `summary(fit)$r.squared` and `summary(fit)$sigma`, and add one comment sentence for each: what does the number mean in the units of this problem?
2. Run `confint(fit)` and add a comment interpreting the slope's interval.

## Exercise 3 - Two kinds of intervals (Medium)

1. Run `new_pigs <- data.frame(dose = 1.5)` and request both `interval = "confidence"` and `interval = "prediction"` from `predict()`.
2. Compute the width (upper minus lower) of each interval at dose 1.5.
3. Add comments: which interval is wider, why, and which one you would quote for the expected tooth length of a single new guinea pig.

## Exercise 4 - Assumption checks (Medium)

1. Build `diag_df <- data.frame(fitted = fitted(fit), resid = residuals(fit))` and plot residuals versus fitted values with ggplot2, adding a dashed horizontal line at 0.
2. Run `qqnorm(residuals(fit))` and `qqline(residuals(fit))`.
3. Add comments: do you see curvature or a funnel shape? What transformation would you try first, and why?

## Exercise 5 - Dummy variables (Medium)

1. Fit `fit_two <- lm(len ~ dose + supp, data = ToothGrowth)` and print `coef(fit_two)`.
2. Add comments interpreting all three coefficients, naming the reference level explicitly and explaining what the supplement dummy measures.
3. Run `confint(fit_two)` and answer in a comment: does the supplement dummy's interval include zero, and what does that mean for the two delivery methods?

## Exercise 6 - A logged predictor on real data (Medium)

1. Fit `fit_gap <- lm(lifeExp ~ log10(gdpPercap) + continent, data = gap_2007)`.
2. Add comments interpreting the `log10(gdpPercap)` slope as a per-tenfold effect and one continent dummy against its reference level.
3. Run `tidy(fit_gap)` and `glance(fit_gap)`, and report the R-squared in a comment.

## Exercise 7 - Model comparison and honest reporting (Hard)

1. Fit two models on `gap_2007`: `m1 <- lm(lifeExp ~ log10(gdpPercap), data = gap_2007)` and `m2` which adds `continent` as a predictor. Run `glance()` on both and compare `r.squared`, `AIC`, and `BIC` in a comment: does adding continent improve the model?
2. Run `augment(m2)`, arrange by the largest absolute residuals, and print the five countries the model misses by the widest margin.
3. Write a 3-4 sentence plain-language report of `m2` in a comment: the per-tenfold income effect, one continent comparison, and one closing sentence of causal caution.
