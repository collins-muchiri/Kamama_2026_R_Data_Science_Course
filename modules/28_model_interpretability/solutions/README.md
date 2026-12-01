# Module 28 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1

```r
gap_fit <- lm(lifeExp ~ log_gdp + continent, data = gap_2007)

tidy(gap_fit)
#> one row per coefficient (computed)

levels(gap_2007$continent)
#> "Africa" "Americas" "Asia" "Europe" "Oceania"
```

The levels come back in alphabetical order, so `Africa` is the first factor level and the reference every continent coefficient is measured against. The intercept is the fitted life expectancy for African countries at `log_gdp = 0`, meaning GDP per capita of one dollar - no such country exists in 2007, which is why the intercept is an extrapolation. The `log_gdp` slope is years of life expectancy per tenfold multiplication of GDP per capita at fixed continent, and the continent coefficient you chose is the model's year difference from Africa at the same income.

## Exercise 2

```r
tidy(gap_fit) |>
  mutate(
    conf_low  = confint(gap_fit)[, 1],
    conf_high = confint(gap_fit)[, 2]
  )
#> the tidy table with conf_low and conf_high attached (computed)
```

Scan the `conf_low` and `conf_high` columns: every coefficient whose interval excludes zero is one where the data are not compatible, at the 95 percent level, with a coefficient of exactly zero. The reporting sentence then carries its uncertainty: "each tenfold increase in GDP per capita is associated with about (the printed estimate) more years of life expectancy, with a 95 percent interval running from (the printed low) to (the printed high) years" - fill the gaps from your printout. A wide interval tells the reader the data cannot pin the effect down tightly, which is as important as the direction.

## Exercise 3

```r
gap_std <- gap_2007 |>
  mutate(log_gdp_z = as.numeric(scale(log_gdp)))

gap_fit_std <- lm(lifeExp ~ log_gdp_z + continent, data = gap_std)

tidy(gap_fit_std)
#> the log_gdp_z slope is years per one standard deviation of
#> log income (computed)

std_rec <- recipe(lifeExp ~ log_gdp + continent, data = gap_2007) |>
  step_normalize(log_gdp)

baked <- std_rec |>
  prep() |>
  bake(new_data = NULL)

all.equal(gap_std$log_gdp_z, baked$log_gdp)
#> TRUE: both routes standardize the same column with the same
#> mean and standard deviation

summarise(baked, mean = mean(log_gdp), sd = sd(log_gdp))
#> mean 0 and sd 1, up to floating-point noise: that is exactly
#> what standardization guarantees
```

The manual route is transparent and belongs in a one-shot interpretation where nothing is resampled; the recipe route belongs inside cross-validation, because `prep()` learns its mean and standard deviation from the data you hand it, so inside `fit_resamples()` each fold learns its own statistics and no held-out rows leak into fitting. Same arithmetic, different discipline.

## Exercise 4

```r
binti_fit <- glm(
  school_disrupted ~ respondent_age + early_warning_received +
    early_action_cash_received,
  family = binomial,
  data = model_binti
)

tidy(binti_fit) |>
  mutate(odds_ratio = exp(estimate))
#> coefficients now accompanied by their odds ratios (computed)

exp(confint(binti_fit))
#> 95 percent intervals on the odds-ratio scale (computed)
```

For the age odds ratio, the plain-language sentence is: "each additional year of respondent age multiplies the odds of reported school disruption by (the printed odds ratio), with a 95 percent interval from (the printed low) to (the printed high)", and for `early_warning_received`, "households that received an early warning had (the printed ratio) times the odds of disruption compared with households that did not, at the same age and cash status". Read the intervals: an odds-ratio interval that excludes 1 means the direction of the association is statistically detectable. An odds ratio of 2 is not "twice as likely" because it doubles the odds, not the probability: if the baseline odds are 1 to 4 (a probability of 0.2), doubling the odds gives 2 to 4, a probability of about 0.33 - real, but not 0.4.

## Exercise 5

```r
age_bounds <- model_binti |>
  summarise(age_min = min(respondent_age),
            age_max = max(respondent_age))

age_seq <- seq(age_bounds$age_min, age_bounds$age_max, length.out = 100)

prob_grid <- crossing(
  respondent_age = age_seq,
  early_warning_received = c(FALSE, TRUE),
  early_action_cash_received = FALSE
)
prob_grid$pred_prob <- predict(binti_fit, newdata = prob_grid,
                               type = "response")

p_warning <- ggplot(prob_grid,
                    aes(x = respondent_age, y = pred_prob,
                        colour = early_warning_received)) +
  geom_line(linewidth = 1) +
  scale_y_continuous(limits = c(0, 1)) +
  labs(
    title = "Predicted probability by age, cash support fixed at FALSE",
    x = "Respondent age (years)",
    y = "Predicted probability",
    colour = "Early warning received"
  ) +
  theme_bw()

p_warning

ggsave(file.path("outputs", "28_probability-curves-warning_binti_2026.png"),
       p_warning, width = 7, height = 5, dpi = 150)

prob_grid2 <- crossing(
  respondent_age = age_seq,
  early_warning_received = TRUE,
  early_action_cash_received = c(FALSE, TRUE)
)
prob_grid2$pred_prob <- predict(binti_fit, newdata = prob_grid2,
                                type = "response")

p_cash <- ggplot(prob_grid2,
                 aes(x = respondent_age, y = pred_prob,
                     colour = early_action_cash_received)) +
  geom_line(linewidth = 1) +
  scale_y_continuous(limits = c(0, 1)) +
  labs(
    title = "Predicted probability by age, early warning fixed at TRUE",
    x = "Respondent age (years)",
    y = "Predicted probability",
    colour = "Early action cash received"
  ) +
  theme_bw()

p_cash

ggsave(file.path("outputs", "28_probability-curves-cash_binti_2026.png"),
       p_cash, width = 7, height = 5, dpi = 150)
```

The first plot holds cash support at FALSE and lets the warning flag move; the second holds the warning flag at TRUE and lets cash move, so the two pictures answer different questions. A reader needs that "what is held fixed" sentence because the lines only mean something relative to the fixed predictors - change the fixed values and the whole curve shifts.

## Exercise 6

```r
set.seed(2026)
binti_split <- initial_split(model_binti, prop = 0.8)
binti_train <- training(binti_split)
binti_test  <- testing(binti_split)

binti_glm <- glm(
  school_disrupted ~ respondent_age + early_warning_received +
    early_action_cash_received,
  family = binomial,
  data = binti_train
)

# Baseline held-out AUC: with levels c(FALSE, TRUE), TRUE is the
# second level, so event_level = "second" is required.
auc_base <- roc_auc(
  tibble(truth = binti_test$school_disrupted,
         estimate = predict(binti_glm, newdata = binti_test,
                            type = "response")),
  truth = truth, estimate = estimate, event_level = "second"
)
auc_base$.estimate
#> the unshuffled held-out AUC (computed)

permute_auc <- function(column) {
  scrambled <- binti_test
  set.seed(2026)                     # reproducible shuffle, same rules
  scrambled[[column]] <- sample(scrambled[[column]])
  roc_auc(
    tibble(truth = binti_test$school_disrupted,
           estimate = predict(binti_glm, newdata = scrambled,
                              type = "response")),
    truth = truth, estimate = estimate, event_level = "second"
  )$.estimate
}

tibble(
  predictor = c("respondent_age", "early_warning_received",
                "early_action_cash_received"),
  permuted_auc = c(permute_auc("respondent_age"),
                   permute_auc("early_warning_received"),
                   permute_auc("early_action_cash_received"))
) |>
  mutate(drop_from_baseline = auc_base$.estimate - permuted_auc) |>
  arrange(desc(drop_from_baseline))
#> three rows ranked by how much shuffling hurt the AUC (computed)
```

The ranking describes this fitted model on these held-out rows: it says which inputs the model leaned on, not which factor matters in the world, and the synthetic survey means every number is a demonstration of method. If two predictors are correlated, shuffling one leaves the other carrying shared information, so each drop understates their joint role. The causal-free statement of the strongest result is simply: "on held-out households, shuffling (the top predictor) produced the largest fall in the model's ranking ability" - a fact about the model, offered without verbs like "drives" or "protects".

## Where to go next

Tick Module 28 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 29.
