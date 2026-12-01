# Module 21 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(ggplot2)
library(dplyr)
library(broom)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
data(ToothGrowth)
```

## Exercise 1 - First regression

```r
fit <- lm(len ~ dose, data = ToothGrowth)
coef(fit)
```

The intercept is the model's predicted tooth length at dose zero, in millimeters, and the slope is the predicted increase in tooth length for each additional milligram of daily vitamin C. The hand calculation reproduces the prediction exactly: `coef(fit)[1] + coef(fit)[2] * 1.5` equals `predict(fit, data.frame(dose = 1.5))`, because that is all `predict()` does for a new row.

## Exercise 2 - Reading summary and confidence intervals

```r
summary(fit)$r.squared
summary(fit)$sigma
confint(fit)
```

R-squared is the share of the variation in tooth length across the 60 guinea pigs that dose explains; sigma is the residual standard error, the typical distance in millimeters between an observed tooth length and the line's prediction. The slope's confidence interval gives the range of per-milligram effects compatible with these data; if the whole interval sits above zero, the data support a positive dose effect at the conventional 95 percent level.

## Exercise 3 - Two kinds of intervals

```r
new_pigs <- data.frame(dose = 1.5)
ci <- predict(fit, newdata = new_pigs, interval = "confidence")
pi <- predict(fit, newdata = new_pigs, interval = "prediction")

ci
pi

ci[3] - ci[2]   # width of the confidence interval
pi[3] - pi[2]   # width of the prediction interval: wider
```

The prediction interval is wider because it must cover where a single new guinea pig would land, which includes the residual scatter around the line, while the confidence interval only bounds the uncertainty in the mean's location. For a single new animal, quote the prediction interval; for the average response at that dose, quote the confidence interval.

## Exercise 4 - Assumption checks

```r
diag_df <- data.frame(fitted = fitted(fit), resid = residuals(fit))

ggplot(diag_df, aes(fitted, resid)) +
  geom_point() +
  geom_hline(yintercept = 0, linetype = "dashed") +
  labs(x = "Fitted values", y = "Residuals",
       title = "Residuals vs fitted: len ~ dose")

qqnorm(residuals(fit))
qqline(residuals(fit))
```

Because the model has only one predictor, the fitted values fall on three vertical clusters, one per dose level; look for whether the middle of the cloud bows above or below the zero line, which would indicate curvature in the dose response, and whether the spread changes from low to high fitted values, which would indicate heteroscedasticity. Curvature here would first suggest transforming the predictor, for example fitting against `log10(dose)`, since dose responses commonly level off.

## Exercise 5 - Dummy variables

```r
fit_two <- lm(len ~ dose + supp, data = ToothGrowth)
coef(fit_two)

confint(fit_two)
```

The intercept is the predicted length for the reference group (supplement OJ) at dose zero; the dose slope is the per-milligram change within that reference group; and the `suppVC` coefficient is the predicted VC-minus-OJ difference at the same dose, positive or negative depending on your printed value. If that coefficient's confidence interval includes zero, the data cannot distinguish the two delivery methods at a fixed dose; if it excludes zero, the difference is measurable after adjusting for dose.

## Exercise 6 - A logged predictor on real data

```r
fit_gap <- lm(lifeExp ~ log10(gdpPercap) + continent, data = gap_2007)

tidy(fit_gap)
glance(fit_gap)

glance(fit_gap)$r.squared
```

The `log10(gdpPercap)` slope is the predicted change in life expectancy, in years, for a tenfold rise in GDP per capita holding continent fixed; each continent coefficient (for example `continentEurope`) is the predicted difference versus African countries at the same GDP per capita, since Africa is the reference level. The R-squared from `glance()` is the share of the 2007 country-to-country variation in life expectancy explained by income and continent together.

## Exercise 7 - Model comparison and honest reporting

```r
m1 <- lm(lifeExp ~ log10(gdpPercap), data = gap_2007)
m2 <- lm(lifeExp ~ log10(gdpPercap) + continent, data = gap_2007)

glance(m1)
glance(m2)

augment(m2) |>
  arrange(desc(abs(.resid))) |>
  select(country, lifeExp, gdpPercap, .fitted, .resid) |>
  head(5)
```

Compare the two `glance()` rows: if `m2` shows a higher R-squared and lower AIC and BIC than `m1`, adding continent improved the model, which is the expected result because continent carries substantial between-region information beyond income. The five printed countries are the model's largest misses; investigating why they sit far from the line is more informative than deleting them. A plain-language report reads, with your printed numbers inserted: "Across 142 countries in 2007, a tenfold rise in GDP per capita was associated with roughly <slope> additional years of life expectancy, holding continent fixed; countries in <continent> averaged about <coefficient> years more than African countries at the same income. The model explains about <r.squared> of the variation in national life expectancy. Because these are observational data, these are associations, not demonstrated causal effects."

## Where to go next

Tick Module 21 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 22.
