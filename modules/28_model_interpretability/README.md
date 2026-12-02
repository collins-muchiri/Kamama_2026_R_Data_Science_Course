# Module 28 - Model interpretability

**Estimated time:** 3-6 hours
**Prerequisites:** Module 27 (Model evaluation and validation)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain why a model's coefficients, not just its score, are what decision-makers need, and what interpretability adds to trust.
2. Extract coefficients with `broom::tidy()` and read a `log10()` income slope and continent differences out loud in plain language.
3. Attach 95 percent confidence intervals with `confint()` and describe what an interval does and does not license you to claim.
4. Standardize numeric predictors with `scale()` or `step_normalize()` so coefficient magnitudes can be compared, while respecting Module 27's leakage rule.
5. Convert logistic regression coefficients to odds ratios with `exp()` and interpret them, and the intervals around them, for a program audience.
6. Build predicted-probability curves from a `newdata` grid with `predict(type = "response")` and plot the model's story as lines.
7. Hand-roll a permutation importance check with `sample()` and a held-out metric, and communicate results with their uncertainty and limitations.

## 1. Why interpretability matters

Module 27 taught you to score a model honestly. A score tells you how much to trust a model; it does not tell you why the model makes the calls it makes, and "why" is what a colleague asks when the model says a household was disrupted or a country's life expectancy is short. Interpretability is the bridge between a fitted object and a decision: which inputs moved the prediction, by how much, and with what uncertainty. It matters most where models inform real decisions - who receives early-warning support, which regions get budget priority - because a decision-maker who cannot see the reasoning will either distrust the model or over-trust it.

Two honest limits up front. Interpreting a model explains the model, not the world: a coefficient describes what the fitted equation does, and only becomes a claim about the world if the data and design support it. And interpretability does not rescue a poorly validated model, which is why Module 27 came first: score it, then open it.

## 2. Reading coefficients with broom::tidy()

We stay with the gapminder regression from Module 27. `lm()` fits the same model the parsnip spec fits; we use the engine object directly here because `broom::tidy()` and `stats::confint()` both work on it, and interpretability is about reading the fitted equation. `tidy()` turns that equation into a tibble: one row per coefficient, with its estimate, standard error, test statistic, and p-value.

```r
# install.packages("tidymodels")  # run once, first time only
library(tidymodels)   # broom, dplyr, ggplot2, parsnip, recipes,
                      # rsample, tibble, tidyr, yardstick
# install.packages("readr")     # installed with tidyverse in Module 12
library(readr)
# install.packages("stringr")   # installed with tidyverse in Module 12
library(stringr)

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |>
  filter(year == 2007) |>
  mutate(log_gdp = log10(gdpPercap))
nrow(gap_2007)    # 142 rows: one per country

gap_fit <- lm(lifeExp ~ log_gdp + continent, data = gap_2007)

tidy(gap_fit)
#> one row per coefficient: term, estimate, std.error, statistic,
#> p.value (computed)
```

Reading the table is a skill of translation. The intercept is the fitted life expectancy for the reference group with `log_gdp` at zero - here the reference continent is Africa, the first factor level, and `log_gdp` zero means GDP per capita of one dollar, so the intercept itself is an extrapolation and you should say so. The `log_gdp` slope is the useful one: because income enters as `log10`, each tenfold multiplication of GDP per capita (100 to 1,000, 1,000 to 10,000 dollars) is associated with `estimate` more years of life expectancy, holding continent fixed. The continent coefficients are differences from that reference: each says how many years the model adds or subtracts for that continent relative to Africa at the same income. None of these sentences uses the word "causes"; that restraint is deliberate and permanent.

## 3. Confidence intervals for coefficients

A point estimate is a summary; the interval around it is the honest part. `confint()` returns a 95 percent confidence interval for every coefficient, and you can attach those bounds straight onto the tidy table:

```r
confint(gap_fit)
#> one row per coefficient, with 2.5 percent and 97.5 percent
#> bounds (computed)

tidy(gap_fit) |>
  mutate(
    conf_low  = confint(gap_fit)[, 1],
    conf_high = confint(gap_fit)[, 2]
  )
#> the tidy table with conf_low and conf_high attached (computed)
```

An interval that excludes zero means the data are not compatible, at the 95 percent level, with a coefficient of exactly zero - the association is statistically detectable. But read the width, not just the endpoints: a wide interval says the data cannot pin the effect down, and "statistically detectable" is not the same as "large" or "important". The right habit for reporting is the pair: estimate with interval, every time.

## 4. Standardized predictors: comparing magnitudes

Coefficients are only comparable when their predictors share units. `log_gdp`'s slope is years per tenfold of income; a continent dummy is a level shift; neither can be ranked against the other fairly. Standardizing a numeric predictor - subtracting its mean and dividing by its standard deviation - puts its slope in "years per one standard deviation" units, which makes magnitudes meaningful to compare:

```r
gap_std <- gap_2007 |>
  mutate(log_gdp_z = as.numeric(scale(log_gdp)))

gap_fit_std <- lm(lifeExp ~ log_gdp_z + continent, data = gap_std)

tidy(gap_fit_std)
#> the log_gdp_z slope is now years per one standard deviation of
#> log income (computed)
```

Two cautions keep this honest. First, standardization changes the slope but not the model's predictions or its quality; it changes only the reading. Second, `scale()` computed its mean and standard deviation from all 142 rows, which is fine for a one-shot interpretation but violates Module 27's leakage rule inside resampling: there, standardization must live inside a recipe with `step_normalize()`, so each fold learns its own statistics from its own training rows. `prep()` a recipe and `bake()` its output when you want to see the standardized data it would feed the model.

```r
std_rec <- recipe(lifeExp ~ log_gdp + continent, data = gap_2007) |>
  step_normalize(log_gdp)

std_rec |>
  prep() |>
  bake(new_data = NULL) |>
  head()
#> the first rows of the standardized training table (computed)
```

## 5. Odds ratios for the binti logistic model

Logistic regression coefficients are on the log-odds scale, which no program manager reads. Exponentiating them produces odds ratios: how the odds of the event multiply per unit of the predictor. We rebuild the binti survey with the compact cleaning from Module 27, now keeping `respondent_age` as a continuous predictor and setting the factor levels to `c(FALSE, TRUE)`, because `glm()` treats the first level as the reference and models the probability of the second - so `predict(type = "response")` will return the probability of the event we care about.

```r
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
```

The reading rules: an odds ratio of 1 means no change in the odds; above 1 raises them, below 1 lowers them; and an odds ratio of 2 does not mean "twice as likely", because odds are not probabilities - it means the odds, the ratio of event to non-event odds, double. For a binary predictor like `early_warning_received`, the odds ratio compares the odds of disruption between households that received an early warning and those that did not, with age and cash support held fixed. Report each odds ratio with its interval, and let the interval's width carry the honesty.

## 6. Predicted-probability curves

Coefficients describe slopes; curves show the story. The recipe is always the same three steps: build a grid over the predictor's observed range with `crossing()`, hold every other predictor at a fixed value, and ask the model for probabilities on that grid with `predict(type = "response")`. Plotting the grid turns the model into a picture you can put in front of anyone.

```r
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
#> two lines over the age range: how the model's probability moves
#> with age while the other predictors are held fixed (computed)

ggsave(file.path("outputs", "28_probability-curves_binti_2026.png"),
       p_curve, width = 7, height = 5, dpi = 150)
```

The curves inherit every assumption of the model: they are straight in log-odds, they hold cash support at FALSE, and they only span the ages the survey actually observed. Extrapolating past the edges of the grid is the interpretability version of forecasting beyond the training window - technically easy, honestly expensive. Say what was held fixed whenever you show the curve.

## 7. Permutation importance, by hand

Permutation importance asks a direct question: how much does a held-out metric worsen if we destroy one predictor's information by shuffling it? A big drop means the model leaned on that column; no drop means it did not. The whole method fits in a few lines, and writing it yourself demystifies every `importance=` argument you will meet later.

```r
set.seed(2026)    # the same split discipline as Module 27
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
```

Three reading cautions. Shuffling respects the column's own distribution but breaks its association with everything else, so two correlated predictors share the credit and each one's drop understates their joint role. Importance here describes the fitted model on these held-out rows, not the true importance of income in the world. And because `set.seed()` sits inside the helper, the shuffle is reproducible; without a seed, rerunning the loop gives slightly different numbers and undermines the comparison you are making.

## 8. Communicating uncertainty and limitations

Interpretation is a writing task as much as a modeling one. Report the estimate and the interval together, lead with what the model was trained on and how it scored in Module 27, and name the population the data describe - the binti file is a synthetic survey built for practice, so its odds ratios are demonstrations of method, not findings about Kenyan households. Watch your verbs: "is associated with" is what a coefficient licenses, while "leads to", "because of", and "ensures" claim a causal mechanism that an observational regression has not earned. Finally, state the limits out loud: cross-sectional data cannot separate age from cohort, correlated predictors share importance, and a model that only ranks correctly at one threshold is not yet a policy tool. A reader who knows the limits can still use your result; a reader who discovers them later will not trust the next one.

## Key Takeaways

- `broom::tidy()` turns a fitted model into a readable table, and `confint()` attaches the uncertainty every estimate deserves.
- Translate before you report: a `log10()` slope is years per tenfold of income, an odds ratio is an exponentiated log-odds coefficient, and 1 means no effect.
- Standardize continuous predictors to compare slopes with `scale()` for one-shot interpretation and `step_normalize()` inside recipes, honoring Module 27's leakage rule.
- Predicted-probability curves come from a `newdata` grid with other predictors held fixed; permutation importance comes from shuffling one column, with a seed, and re-scoring held-out data.
- Interpreting a model explains the model: report intervals, name the synthetic-data and cross-sectional limits, and keep causal verbs out of association claims.

## Checklist before Module 29

- [ ] I can read a `tidy()` table out loud, including the log-scale slope and the reference-level continent effects.
- [ ] I attached 95 percent confidence intervals to coefficients and odds ratios, and can say what the intervals license.
- [ ] I standardized predictors with both `scale()` and `step_normalize()` and know which context each belongs in.
- [ ] I built a `newdata` grid, plotted predicted-probability curves, and saved one under `outputs/`.
- [ ] I hand-rolled permutation importance with `sample()` and a `set.seed()`, and ranked the predictors by their RMSE drops.
- [ ] My written interpretations report uncertainty and avoid causal over-claiming.

**Next:** Module 29 - Automation: scripts, purrr, scheduling, where the analyses you can now interpret and validate start running reliably, unattended, and on time.

## Free YouTube video and hands-on practice

Open the [free Module 28 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-28-model-interpretability). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
