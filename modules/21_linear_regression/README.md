# Module 21 - Linear regression

**Estimated time:** 3-6 hours
**Prerequisites:** Module 20 (Correlation analysis)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Fit simple and multiple linear models with `lm()` and the R formula interface.
2. Interpret the intercept, slopes, and dummy-variable coefficients in plain language, including per-tenfold effects of a logged predictor.
3. Extract fitted values and residuals and verify that least-squares residuals sum to zero.
4. Read every block of `summary(lm)`: estimates, standard errors, t values, p-values, the residual standard error, R-squared, and the F-statistic.
5. Quantify uncertainty with `confint()` and with `predict()` using both `interval = "confidence"` and `interval = "prediction"`.
6. Check model assumptions with residuals-versus-fitted plots and normal Q-Q plots (`qqnorm()` and `qqline()`), recognize heteroscedasticity, and decide when a transformation is the fix.
7. Produce tidy model output with `broom::tidy()`, `glance()`, and `augment()`, and report regression results without causal overreach.

## 1. Setup: packages and data

Correlation summarized how two variables move together; regression gives that movement an equation. We use two datasets: `ToothGrowth`, a real built-in experiment with 60 observations of guinea pig tooth length (`len`) under two vitamin C delivery methods (`supp`: VC or OJ) at three doses (0.5, 1, 2 mg/day), and the gapminder 2007 cross-section (142 countries).

```r
# install.packages("ggplot2")    # installed in earlier modules
library(ggplot2)
# install.packages("dplyr")
library(dplyr)
# install.packages("broom")
library(broom)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)    # 142, one row per country

data(ToothGrowth)
str(ToothGrowth)
# 60 obs. of 3 variables: len (numeric), supp (factor: OJ, VC), dose (numeric)
```

## 2. Your first model: lm() and the formula interface

The formula interface `y ~ x` reads "explain y using x". `lm()` finds the straight line that minimizes the sum of squared vertical distances to the points, and stores the intercept and slope as named coefficients.

```r
fit_dose <- lm(len ~ dose, data = ToothGrowth)
fit_dose        # the formula and the two fitted coefficients
coef(fit_dose)  # intercept and slope as a named vector

ggplot(ToothGrowth, aes(dose, len)) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "lm") +
  labs(x = "Vitamin C dose (mg/day)", y = "Tooth length (mm)")
```

Reading the two numbers is the whole skill. The intercept is the predicted tooth length when dose equals zero. The slope is the predicted change in tooth length for each extra milligram of vitamin C, and it is the number the experiment was designed to estimate. Both are associations measured in this experiment's conditions; the intercept in particular sits slightly outside the observed dose range (0.5 to 2), so treat it as an extrapolation and say so when you report it.

## 3. Fitted values and residuals

Every model produces a prediction for each observed row, and the residual is the observed value minus that prediction. Least squares is defined by one elegant property: the residuals sum to exactly zero, which is a useful sanity check that the model was fitted as expected.

```r
head(fitted(fit_dose))      # the model's prediction at each observed dose
head(residuals(fit_dose))   # observed len minus fitted len

sum(residuals(fit_dose))    # 0, up to floating-point noise
nrow(ToothGrowth) - 2       # 58: residual degrees of freedom (n minus 2 coefficients)
```

Degrees of freedom matter for everything that follows: with 60 observations and 2 estimated coefficients, 58 rows' worth of information remain for measuring uncertainty.

## 4. Inside summary(lm): reading the output

`summary()` is where the model reports itself. Learn it block by block rather than scanning for stars.

```r
s_dose <- summary(fit_dose)
s_dose

s_dose$coefficients   # the coefficient table alone
s_dose$r.squared      # share of variance in len explained by dose
s_dose$sigma          # the residual standard error
s_dose$df
```

The blocks, in order: the coefficient table gives each coefficient's Estimate, its Std. Error (the uncertainty of that estimate), the t value (estimate divided by standard error), and Pr(>|t|), the p-value for the test that the true coefficient is zero. The significance stars are a visual shorthand for those p-values; read the numbers, not the stars. The residual standard error is the typical size of a prediction error in the units of the response, stated on the residual degrees of freedom. Multiple R-squared is the share of the response's variance explained by the model. The F-statistic tests whether the model as a whole beats an intercept-only model.

## 5. Uncertainty: confint() and predict()

A coefficient is an estimate; `confint()` gives its 95 percent confidence interval, the range of values the data can reasonably support. `predict()` applies the fitted line to new values, and its two interval types answer two different questions: `"confidence"` bounds the mean response at that x, while `"prediction"` bounds where a single new observation would land, so it is always wider because it absorbs the residual spread.

```r
confint(fit_dose)     # 95% CI for the intercept and the slope

new_pigs <- data.frame(dose = c(0.5, 1, 2))
predict(fit_dose, newdata = new_pigs, interval = "confidence")
# fit, lwr, upr for the MEAN response at each dose

predict(fit_dose, newdata = new_pigs, interval = "prediction")
# intervals for a SINGLE new guinea pig: always wider
```

The column names are `fit`, `lwr`, and `upr`. When you report a prediction, say which interval you used; quoting a prediction interval when you mean a confidence interval (or vice versa) is one of the most common reporting errors in applied work.

## 6. Assumption checks: residuals, Q-Q plots, heteroscedasticity

The linear model's estimates are only as good as its assumptions. Three checks cover most practical diagnostics. First, residuals versus fitted values should look like a structureless cloud around zero; curves mean the straight line is the wrong shape, and a funnel (spread growing with the fitted value) means heteroscedasticity. Second, a normal Q-Q plot of the residuals should hug the diagonal line, especially in the middle. Third, when either check fails, a transformation of the response or the predictor, most often `log10`, is the first thing to try.

```r
# (1) Residuals vs fitted: want a structureless scatter around 0
plot(fitted(fit_dose), residuals(fit_dose))
abline(h = 0, lty = 2)

# (2) Normal Q-Q: points should hug the line
qqnorm(residuals(fit_dose))
qqline(residuals(fit_dose))

# plot(fit_dose) cycles through six built-in diagnostic plots;
# run it in the RStudio Plots pane and click through them

# The residuals-vs-fitted check with ggplot2
diag_df <- data.frame(fitted = fitted(fit_dose), resid = residuals(fit_dose))
p_resid <- ggplot(diag_df, aes(fitted, resid)) +
  geom_point() +
  geom_hline(yintercept = 0, linetype = "dashed") +
  labs(x = "Fitted values", y = "Residuals",
       title = "Residuals vs fitted: ToothGrowth len ~ dose") +
  theme_bw()

p_resid
```

In this dataset, look for gentle curvature: the dose effect is not perfectly linear across the 0.5 to 2 mg range, which is exactly the kind of pattern these plots exist to reveal. Curvature suggests a transformed predictor or a curved term; heteroscedasticity suggests transforming the response; severe Q-Q outliers suggest investigating those rows before trusting p-values.

## 7. Multiple regression with a categorical predictor

Adding a categorical predictor to a formula is seamless: `lm()` converts it to dummy (indicator) variables behind the scenes. With two levels, one dummy is created; the level left out is called the reference level, and its name appears in the coefficient names. `ToothGrowth$supp` has levels OJ and VC, so OJ is the reference and the dummy is named `suppVC`.

```r
ToothGrowth$supp <- factor(ToothGrowth$supp)   # it already is; belt and braces
levels(ToothGrowth$supp)    # "OJ" "VC": OJ is the reference level

fit_two <- lm(len ~ dose + supp, data = ToothGrowth)
summary(fit_two)
```

Read the three coefficients as one system. The intercept is the predicted tooth length for the reference group (OJ) at dose zero. The dose slope is the predicted change per milligram within the reference group. The `suppVC` coefficient is the predicted VC-minus-OJ difference at the same dose; the model gives both supplements the same dose slope, which is why it is called an additive or parallel-slopes model. If the scatter suggests the slopes differ, fit `len ~ dose * supp` and compare, a step you can revisit after more practice with interactions.

```r
confint(fit_two)   # 95% CIs for all three coefficients
```

Whether the `suppVC` interval includes zero tells you whether the data can distinguish the two delivery methods at a fixed dose; read the interval, not the stars.

## 8. A logged predictor: the tenfold interpretation

Income-type predictors are right-skewed, so we model them on the log10 scale, exactly as in Module 20. The slope then has a clean meaning: it is the predicted change in the response for a tenfold (one log10 unit) rise in the predictor, holding the other predictors fixed. Adding `continent` as a categorical predictor gives one dummy per continent except the reference (Africa, the alphabetically first level).

```r
fit_gap <- lm(lifeExp ~ log10(gdpPercap) + continent, data = gap_2007)
summary(fit_gap)
```

Reading the output: the `log10(gdpPercap)` slope is the predicted life-expectancy change per tenfold rise in GDP per capita, holding continent fixed. The coefficients `continentAmericas`, `continentAsia`, `continentEurope`, and `continentOceania` are each the predicted difference versus African countries at the same GDP per capita. For contrast, a model that logged the response as well, `log10(y) ~ log10(x)`, would make slopes elasticities: percent change in y per percent change in x. Here the response stays on its natural scale, so the slope is in years per tenfold of income.

## 9. Tidy models with broom, and a caution on causal language

The broom package turns model objects into tidy data frames: `tidy()` for the coefficient table, `glance()` for one row of whole-model statistics, and `augment()` for the original data joined to fitted values, residuals, and influence diagnostics. Because the outputs are data frames, they pipe directly into dplyr and ggplot2.

```r
tidy(fit_gap)      # coefficient table as a tidy tibble
glance(fit_gap)    # one row: r.squared, AIC, BIC, and more

aug_gap <- augment(fit_gap)
head(aug_gap)      # original data plus .fitted, .resid, and friends

aug_gap |>
  arrange(desc(abs(.resid))) |>
  select(country, lifeExp, gdpPercap, .fitted, .resid) |>
  head(5)
# the five countries the model misses by the widest margin
```

One caution belongs at the end of every regression report. These are observational data: the continent dummies adjust for measured between-continent differences, but adjustment is not randomization. Report slopes as associations, use "is associated with" rather than "causes", and reserve causal language for designs that can support it.

## Key Takeaways

- `lm(y ~ x, data)` fits a least-squares line; the intercept anchors the line and the slope is the predicted change in y per unit of x, both read as associations.
- Fitted values are predictions for observed rows; residuals are what is left over, and they always sum to zero.
- `summary(lm)` has five parts worth naming: the coefficient table (Estimate, Std. Error, t value, Pr(>|t|)), residual standard error, degrees of freedom, R-squared, and the F-statistic.
- `confint()` gives coefficient uncertainty; `predict()` gives `"confidence"` intervals for mean responses and wider `"prediction"` intervals for single new observations.
- Residuals-versus-fitted and normal Q-Q plots are the first two assumption checks; curvature and funnels are the two patterns that most often justify a log10 transformation.
- Categorical predictors enter as dummies with a reference level, and broom's `tidy()`, `glance()`, and `augment()` make model output pipeable; report associations, not causes.

## Checklist before Module 22

- [ ] I fitted `len ~ dose` and `len ~ dose + supp` on ToothGrowth and can interpret every coefficient, including the `suppVC` dummy against its reference level.
- [ ] I verified that residuals sum to zero and can explain residual degrees of freedom (60 observations minus 2 coefficients).
- [ ] I can name and interpret all five blocks of `summary(lm)` without looking them up.
- [ ] I produced both prediction interval types and can explain in one sentence why the prediction interval is wider.
- [ ] I ran the residuals-versus-fitted and Q-Q checks and can say what curvature and a funnel shape each indicate.
- [ ] I used broom's `tidy()`, `glance()`, and `augment()` to report the gapminder model, and my write-up says "is associated with", not "causes".

**Next:** Module 22 - Reproducible workflows: R Markdown, projects, here, where everything you have computed this far gets wrapped into documents and project structures that rerun cleanly from top to bottom.

## Free YouTube video and hands-on practice

Open the [free Module 21 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-21-linear-regression). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
