# ============================================================
# Module 21 - Linear regression
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("ggplot2")     # run once, first time only
library(ggplot2)
# install.packages("dplyr")       # run once, first time only
library(dplyr)
# install.packages("broom")       # run once, first time only
library(broom)

# ---- 1. Setup: packages and data --------------------------

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)    # 142: one row per country

data(ToothGrowth)
str(ToothGrowth)
# 60 obs. of 3 variables: len (numeric), supp (factor: OJ, VC), dose (numeric)

# ---- 2. Your first model: lm() and the formula interface ---

fit_dose <- lm(len ~ dose, data = ToothGrowth)
fit_dose          # the formula and the two fitted coefficients
coef(fit_dose)    # intercept and slope as a named vector

# Interpretation:
# intercept: predicted tooth length when dose = 0 (a small
#            extrapolation below the observed 0.5 to 2 mg range)
# slope:     predicted change in tooth length per extra mg of vitamin C

ggplot(ToothGrowth, aes(dose, len)) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "lm") +
  labs(x = "Vitamin C dose (mg/day)", y = "Tooth length (mm)")

# ---- 3. Fitted values and residuals -----------------------

head(fitted(fit_dose))      # the model's prediction at each observed dose
head(residuals(fit_dose))   # observed len minus fitted len

sum(residuals(fit_dose))    # 0, up to floating-point noise: OLS residuals
                            # always sum to exactly zero
nrow(ToothGrowth) - 2       # 58: residual degrees of freedom (60 - 2)

# ---- 4. Inside summary(lm) --------------------------------

s_dose <- summary(fit_dose)
s_dose

# What each block means:
# - Coefficients: Estimate, Std. Error, t value, Pr(>|t|) (the
#   p-value for the test that the true coefficient is 0)
# - Residual standard error: typical prediction error, on 58 df here
# - Multiple R-squared: share of variance in len explained by dose
# - F-statistic: test that the model beats an intercept-only model

s_dose$coefficients   # just the coefficient table
s_dose$r.squared
s_dose$sigma          # the residual standard error
s_dose$df

# ---- 5. Uncertainty: confint() and predict() --------------

confint(fit_dose)     # 95% CI for the intercept and the slope

new_pigs <- data.frame(dose = c(0.5, 1, 2))
predict(fit_dose, newdata = new_pigs, interval = "confidence")
# fit, lwr, upr for the MEAN response at each dose

predict(fit_dose, newdata = new_pigs, interval = "prediction")
# intervals for a SINGLE new guinea pig: always wider than the CI

# ---- 6. Assumption checks ---------------------------------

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

# Curvature means the straight line is the wrong shape (the dose
# effect may level off); a funnel shape means the spread changes
# with the mean (heteroscedasticity). A log10 transform of the
# response or the predictor is the first fix to try.

# ---- 7. Multiple regression with a categorical predictor ---

ToothGrowth$supp <- factor(ToothGrowth$supp)   # it already is; belt and braces
levels(ToothGrowth$supp)    # "OJ" "VC": OJ is the reference level

fit_two <- lm(len ~ dose + supp, data = ToothGrowth)
summary(fit_two)

# Reading the three coefficients:
# (Intercept): predicted len for the reference group (OJ) at dose 0
# dose:        predicted change per mg within the reference group
# suppVC:      predicted VC-minus-OJ difference AT THE SAME DOSE
#              (the additive model gives both groups one dose slope)

confint(fit_two)   # 95% CIs for all three coefficients

# ---- 8. A logged predictor: the tenfold interpretation -----

fit_gap <- lm(lifeExp ~ log10(gdpPercap) + continent, data = gap_2007)
summary(fit_gap)

# Reading the output:
# - log10(gdpPercap) slope: predicted change in lifeExp per TENFOLD
#   rise in GDP per capita (one log10 unit), holding continent fixed
# - continentAmericas / continentAsia / continentEurope /
#   continentOceania: predicted difference versus Africa (the
#   reference level) at the same GDP per capita
# - If the response were logged too (log10(y) ~ log10(x)), slopes
#   would be elasticities: percent change in y per percent in x

# ---- 9. Tidy models with broom, and a caution on causality -

tidy(fit_gap)      # coefficient table as a tidy tibble
glance(fit_gap)    # one row: r.squared, AIC, BIC, and more

aug_gap <- augment(fit_gap)
head(aug_gap)      # original data plus .fitted, .resid, and friends

aug_gap |>
  arrange(desc(abs(.resid))) |>
  select(country, lifeExp, gdpPercap, .fitted, .resid) |>
  head(5)
# the five countries the model misses by the widest margin

# Causal caution: these are observational data. Continent dummies
# adjust for measured between-continent differences, but adjustment
# is not randomization. Report slopes as associations ("is
# associated with"), not as causes.

# Save the diagnostic plot from this module
dir.create("outputs", showWarnings = FALSE)
ggsave(
  file.path("outputs", "toothgrowth_residuals_vs_fitted.png"),
  plot = p_resid,
  width = 6, height = 4.5, dpi = 300
)
# -> a 1800 x 1350 pixel PNG (6 x 4.5 inches at 300 dpi)

# Done. Tick Module 21 in PROGRESS.md and move to the exercises.
