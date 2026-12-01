# ============================================================
# Module 28 - Model interpretability
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidymodels")  # run once, first time only
library(tidymodels)   # loads broom, dplyr, ggplot2, parsnip,
                      # recipes, rsample, tibble, tidyr, yardstick
# install.packages("readr")       # installed with tidyverse in Module 12
library(readr)
# install.packages("stringr")     # installed with tidyverse in Module 12
library(stringr)

# ---- 1. Why interpretability matters -----------------------

# Module 27 taught you to score a model honestly. A score tells
# you how much to trust a model; it does not tell you why the
# model makes the calls it makes, and "why" is what a colleague
# asks when the model says a household was disrupted or a
# country's life expectancy is short.
#
# Two honest limits:
# - interpreting a model explains the model, not the world; a
#   coefficient becomes a claim about the world only if the data
#   and design support it
# - interpretability does not rescue a poorly validated model;
#   score it first (Module 27), then open it

# ---- 2. Reading coefficients with broom::tidy() ------------

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |>
  filter(year == 2007) |>
  mutate(log_gdp = log10(gdpPercap))
nrow(gap_2007)    # 142 rows: one per country

# lm() fits the same model the parsnip spec fits; we use the
# engine object directly because tidy() and confint() both work
# on it, and interpretability is about reading the fitted
# equation.
gap_fit <- lm(lifeExp ~ log_gdp + continent, data = gap_2007)

tidy(gap_fit)
#> one row per coefficient: term, estimate, std.error, statistic,
#> p.value (computed)

# How to read it:
# - intercept: fitted life expectancy for the reference continent
#   (Africa, the first factor level) with log_gdp at zero, i.e.
#   GDP per capita of one dollar: an extrapolation, and you
#   should say so when you report it
# - log_gdp slope: because income enters as log10, each tenfold
#   multiplication of GDP per capita (100 to 1,000, 1,000 to
#   10,000 dollars) is associated with "estimate" more years of
#   life expectancy, holding continent fixed
# - continent coefficients: differences from Africa at the same
#   income
#
# Notice that none of these sentences uses the word "causes".
# That restraint is deliberate and permanent.

# ---- 3. Confidence intervals for coefficients --------------

# A point estimate is a summary; the interval around it is the
# honest part. Report the pair: estimate with interval, always.

confint(gap_fit)
#> one row per coefficient, with 2.5 percent and 97.5 percent
#> bounds (computed)

tidy(gap_fit) |>
  mutate(
    conf_low  = confint(gap_fit)[, 1],
    conf_high = confint(gap_fit)[, 2]
  )
#> the tidy table with conf_low and conf_high attached (computed)

# An interval that excludes zero means the data are not
# compatible, at the 95 percent level, with a coefficient of
# exactly zero. Read the width too: a wide interval says the
# data cannot pin the effect down, and "statistically
# detectable" is not the same as "large" or "important".

# ---- 4. Standardized predictors: comparing magnitudes ------

# Coefficients are only comparable when their predictors share
# units. Standardizing puts a numeric slope in "years per one
# standard deviation" units.

gap_std <- gap_2007 |>
  mutate(log_gdp_z = as.numeric(scale(log_gdp)))

gap_fit_std <- lm(lifeExp ~ log_gdp_z + continent, data = gap_std)

tidy(gap_fit_std)
#> the log_gdp_z slope is now years per one standard deviation of
#> log income (computed)

# Two cautions:
# - standardization changes the slope, not the predictions or
#   the model's quality; it changes only the reading
# - scale() used all 142 rows, which is fine for a one-shot
#   interpretation but violates Module 27's leakage rule inside
#   resampling: there, standardization must live inside a recipe
#   with step_normalize(), so each fold learns its own statistics

std_rec <- recipe(lifeExp ~ log_gdp + continent, data = gap_2007) |>
  step_normalize(log_gdp)

std_rec |>
  prep() |>
  bake(new_data = NULL) |>
  head()
#> the first rows of the standardized training table (computed)

# ---- 5. Odds ratios for the binti logistic model -----------

# Logistic coefficients live on the log-odds scale, which no
# program manager reads. Exponentiating gives odds ratios: how
# the odds of the event multiply per unit of the predictor.

# The compact cleaning from Module 27, now keeping respondent_age
# and setting factor levels to c(FALSE, TRUE): glm() treats the
# first level as the reference and models the probability of the
# second, so predict(type = "response") returns P(TRUE), the
# event we care about.
survey_raw <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

survey <- survey_raw |>
  filter(!duplicated(submission_id)) |>          # keep the first upload
  mutate(
    cash_amount_kes = as.numeric(str_remove_all(cash_amount_kes, ",")),
    girls_enrolled = pmax(girls_enrolled, 0, na.rm = TRUE),
    across(c(early_warning_received, early_action_cash_received,
             school_materials_lost, school_disrupted),
           ~ .x == "yes")
  )

model_binti <- survey |>
  filter(!is.na(school_disrupted),
         !is.na(early_warning_received),
         !is.na(early_action_cash_received),
         !is.na(respondent_age)) |>
  mutate(school_disrupted = factor(school_disrupted,
                                   levels = c(FALSE, TRUE)))

binti_fit <- glm(
  school_disrupted ~ respondent_age + early_warning_received +
    early_action_cash_received,
  family = binomial,
  data = model_binti
)

tidy(binti_fit)
#> one row per coefficient, on the log-odds scale (computed)

tidy(binti_fit) |>
  mutate(odds_ratio = exp(estimate))
#> odds ratios: how the odds of disruption multiply per unit of
#> each predictor (computed)

exp(confint(binti_fit))
#> 95 percent intervals on the odds-ratio scale (computed)

# Reading rules:
# - odds ratio of 1: no change in the odds
# - above 1 raises the odds, below 1 lowers them
# - an odds ratio of 2 does NOT mean "twice as likely": odds are
#   not probabilities, it means the odds themselves double
# - for a binary predictor, the odds ratio compares households
#   with the flag against those without, age and cash held fixed

# ---- 6. Predicted-probability curves -----------------------

# Coefficients describe slopes; curves show the story. Three
# steps: build a grid over the predictor's observed range, hold
# the other predictors fixed, ask for probabilities.

age_bounds <- model_binti |>
  summarise(age_min = min(respondent_age),
            age_max = max(respondent_age))

prob_grid <- crossing(
  respondent_age = seq(age_bounds$age_min, age_bounds$age_max,
                       length.out = 100),
  early_warning_received = c(FALSE, TRUE),
  early_action_cash_received = FALSE
)

prob_grid$pred_prob <- predict(binti_fit, newdata = prob_grid,
                               type = "response")
#> one predicted probability per grid row; P(TRUE) because FALSE
#> is the reference level (computed)

p_curve <- ggplot(prob_grid,
                  aes(x = respondent_age, y = pred_prob,
                      colour = early_warning_received)) +
  geom_line(linewidth = 1) +
  scale_y_continuous(limits = c(0, 1)) +
  labs(
    title = "Predicted probability of school disruption by respondent age",
    x = "Respondent age (years)",
    y = "Predicted probability",
    colour = "Early warning received"
  ) +
  theme_bw()

p_curve
#> two lines over the age range: how the model's probability
#> moves with age while the other predictors are held fixed
#> (computed)

dir.create(file.path("outputs"), showWarnings = FALSE, recursive = TRUE)
ggsave(file.path("outputs", "28_probability-curves_binti_2026.png"),
       p_curve, width = 7, height = 5, dpi = 150)
#> a copy of the plot saved under outputs/

# The curves inherit every model assumption: straight in
# log-odds, cash support held at FALSE, and only the ages the
# survey actually observed. Say what was held fixed whenever you
# show the curve.

# ---- 7. Permutation importance, by hand --------------------

# Question: how much does a held-out metric worsen if we destroy
# one predictor's information by shuffling it? A big drop means
# the model leaned on that column.

set.seed(2026)    # ALWAYS seed before a random split
gap_split <- initial_split(gap_2007, prop = 0.8)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)

perm_fit <- lm(lifeExp ~ log_gdp + continent, data = gap_train)

rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

test_rmse <- rmse(gap_test$lifeExp,
                  predict(perm_fit, newdata = gap_test))
test_rmse
#> the honest held-out error of the model, unshuffled (computed)

permute_rmse <- function(column) {
  scrambled <- gap_test
  set.seed(2026)                     # reproducible shuffle, same rules
  scrambled[[column]] <- sample(scrambled[[column]])
  rmse(gap_test$lifeExp, predict(perm_fit, newdata = scrambled))
}

tibble(
  predictor = c("log_gdp", "continent"),
  permuted_rmse = c(permute_rmse("log_gdp"), permute_rmse("continent"))
) |>
  mutate(drop_from_baseline = permuted_rmse - test_rmse)
#> two rows: the larger the drop, the more the model relied on
#> that predictor (computed)

# Three reading cautions:
# - shuffling breaks a column's association with everything
#   else, so correlated predictors share the credit and each
#   one's drop understates their joint role
# - importance here describes the fitted model on these held-out
#   rows, not the true importance of income in the world
# - set.seed() inside the helper makes the shuffle reproducible;
#   without it, rerunning gives different numbers and undermines
#   the comparison

# ---- 8. Communicating uncertainty and limitations ----------

# Interpretation is a writing task as much as a modeling one:
# - report the estimate and the interval together, every time
# - lead with what the model was trained on and how it scored in
#   Module 27
# - name the population: the binti file is a synthetic survey
#   built for practice, so its odds ratios demonstrate method,
#   not findings about Kenyan households
# - watch your verbs: "is associated with" is what a coefficient
#   licenses; "leads to", "because of" and "ensures" claim a
#   causal mechanism an observational regression has not earned
# - state the limits out loud: cross-sectional data cannot
#   separate age from cohort, correlated predictors share
#   importance, and a model that only ranks correctly at one
#   threshold is not yet a policy tool

# Done. Tick Module 28 in PROGRESS.md and move to the exercises.
