# Module 28 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(tidymodels)   # broom, dplyr, ggplot2, parsnip, recipes,
                      # rsample, tibble, tidyr, yardstick
library(readr)
library(stringr)

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |>
  filter(year == 2007) |>
  mutate(log_gdp = log10(gdpPercap))

survey_raw <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

survey <- survey_raw |>
  filter(!duplicated(submission_id)) |>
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

rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}
```

## Exercise 1 - Read the income slope out loud (Easy)

1. Fit `gap_fit <- lm(lifeExp ~ log_gdp + continent, data = gap_2007)` and print `tidy(gap_fit)`.
2. In comments, write three sentences: what the intercept is an estimate of and why it is an extrapolation, what the `log_gdp` slope means given that income enters as `log10`, and what the coefficient on one continent (your choice) means relative to the reference level.
3. Check `levels(gap_2007$continent)` and confirm in a comment which level is the reference and why.

## Exercise 2 - Attach the intervals (Easy)

1. Build a tidy table with `conf_low` and `conf_high` columns by combining `tidy(gap_fit)` with `confint(gap_fit)`, exactly as in section 3.
2. In a comment, list which coefficients have intervals that exclude zero.
3. Take the `log_gdp` interval and rewrite your Exercise 1 sentence so the interval travels with the estimate; add a second comment on what the interval's width says about how well the data pin the effect down.

## Exercise 3 - Two ways to standardize (Medium)

1. Build `gap_std` with the manual route: `mutate(log_gdp_z = as.numeric(scale(log_gdp)))`, then fit `lm(lifeExp ~ log_gdp_z + continent, data = gap_std)` and print `tidy()`.
2. Build the recipe route: `std_rec <- recipe(lifeExp ~ log_gdp + continent, data = gap_2007) |> step_normalize(log_gdp)`, then `prep()` and `bake(new_data = NULL)` into `baked`.
3. Verify with `all.equal(gap_std$log_gdp_z, baked$log_gdp)` that both routes produced the same standardized column, and print `summarise(baked, mean = mean(log_gdp), sd = sd(log_gdp))` to show the standardized column's mean and standard deviation.
4. In a comment, state which route belongs in a one-shot interpretation and which belongs inside cross-validation, and why (Module 27's leakage rule).

## Exercise 4 - Odds ratios with intervals (Medium)

1. Fit the binti model from section 5: `glm(school_disrupted ~ respondent_age + early_warning_received + early_action_cash_received, family = binomial, data = model_binti)`.
2. Build a tidy table with an `odds_ratio` column (`exp(estimate)`), then compute `exp(confint(binti_fit))` separately and read its two rows for the binary predictors.
3. In comments, write one plain-language sentence for the `respondent_age` odds ratio and one for `early_warning_received`, each mentioning whether the interval excludes 1 and what that means.
4. Add a final comment explaining why an odds ratio of 2 is not "twice as likely".

## Exercise 5 - Probability curves, two ways (Medium)

1. Rebuild the lesson's probability grid: ages spanning the observed range in 100 steps, `early_warning_received` taking both values, `early_action_cash_received` fixed at FALSE, and plot the two lines with `geom_line(linewidth = 1)`.
2. Build a second grid that instead varies `early_action_cash_received` while holding `early_warning_received` at TRUE, predict on it, and plot that pair of lines too.
3. Save both plots under `outputs/` with `ggsave()`, using names of the form `28_probability-curves-warning_binti_2026.png` and `28_probability-curves-cash_binti_2026.png`.
4. In a comment, state what is held fixed in each plot and why a reader needs that sentence before they can interpret the lines.

## Exercise 6 - Permutation importance for the classifier (Hard)

1. Split the binti model data honestly: `set.seed(2026)`, `initial_split(model_binti, prop = 0.8)`, and name the pieces `binti_train` and `binti_test`.
2. Fit the same logistic model as Exercise 4 on `binti_train` only, predict on `binti_test` with `predict(type = "response")`, and compute the baseline held-out AUC with `roc_auc()` on a small tibble of truth and estimate columns; note in a comment that with factor levels `c(FALSE, TRUE)` the event is the second level, so `event_level = "second"` is required.
3. Hand-roll `permute_auc <- function(column)` that shuffles one column of `binti_test` with `sample()` (with `set.seed(2026)` inside the function), re-predicts, and returns the shuffled AUC.
4. Build a tibble over the three predictors (`respondent_age`, `early_warning_received`, `early_action_cash_received`) with columns `permuted_auc` and `drop_from_baseline`, and arrange it by the drop.
5. Finish with a four-sentence comment applying section 8: what the ranking does and does not license you to claim, why correlated predictors complicate it, and a causal-free way to state the strongest result.
