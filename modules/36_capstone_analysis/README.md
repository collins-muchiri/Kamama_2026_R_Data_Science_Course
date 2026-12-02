# Module 36 - Capstone project: analysis, model and report

**Estimated time:** 4-8 hours
**Prerequisites:** Module 35 (Capstone project: scoping and data selection)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Run the seven-stage reference pipeline - import, clean, EDA, model, evaluate, interpret, export - top to bottom on gapminder, and map each stage to its Milestone 4 rubric criterion.
2. State exactly what to swap in at each stage when moving the pipeline to your own capstone dataset.
3. Produce the three-figure EDA set: a 2007 scatter of log10 income against life expectancy, a life-expectancy boxplot by continent, and a Kenya time-series line.
4. Fit a tidymodels linear regression through the full recipe-workflow path - seeded split, `step_dummy()`, workflow, fit - and say why the seed comes first.
5. Evaluate on the untouched test rows with `yardstick::metrics()` (rmse, mae, rsq) and compare against the mean baseline.
6. Read the model with `broom::tidy()` and write a five-sentence plain-language summary a non-technical reader can follow.
7. Export two figures with `ggsave()` and a model-versus-baseline metrics CSV under `outputs/`, so the run leaves artifacts behind.

## 1. The reference pipeline

Module 35 gave you a proposal. This module gives you the machine that turns a proposal into a report: a seven-stage pipeline, every stage labeled and commented so it maps onto the Milestone 4 rubric - import, clean, explore, model, evaluate, interpret, export. You will run the whole pipeline once on gapminder as the worked reference, then mirror it on your own dataset, swapping the data-specific lines and keeping the structure untouched.

The swap rule is the module's spine: at every stage, the lesson names what is gapminder-specific and what is universal. Structure travels; specifics do not.

```r
# install.packages("tidymodels")  # run once, first time only
# install.packages("readr")       # run once, first time only
library(tidymodels)
library(readr)

source(file.path("data", "gapminder", "load_data.R"))

nrow(gapminder)   # 1704 rows: 142 countries x 12 five-year steps
```

## 2. Stage 1 - Import

Import is one honest line: read the data from its documented home. For the reference pipeline that is the course loader; for your capstone it is the `readr::read_csv()` call to the file you recorded in your proposal.

```r
source(file.path("data", "gapminder", "load_data.R"))

names(gapminder)
#> country, continent, year, lifeExp, pop, gdpPercap

# SWAP for your capstone: replace the loader with
#   your_data <- readr::read_csv(file.path("data", "your-folder", "your-file.csv"))
# and keep everything downstream identical.
```

The import stage is where Module 35's audit pays off: the classes string you audited told you which columns will arrive as text and need parsing here.

## 3. Stage 2 - Clean

Cleaning turns arrived data into modelable data, and the reference pipeline needs exactly two moves. Convert `continent` to an explicit factor so level order is deliberate, and compute `log10_gdp` so income arrives on the interpretable scale from Module 21 - the model will read the slope as years per tenfold rise in income.

```r
gapminder <- gapminder |>
  mutate(
    continent = factor(continent),
    log10_gdp = log10(gdpPercap)
  )

# SWAP for your capstone: your audit's findings become your cleaning
# steps - factor conversions, comma-stripping (the Binti pattern from
# Module 14), unit fixes, and the id-level distinct() the duplicate
# audit called for. Clean only what the audit flagged.
```

One discipline holds at every scale: cleaning steps live in the script, not in clicks, so a fresh session reproduces them exactly.

## 4. Stage 3 - EDA: three figures

The reference EDA is three figures, each answering a different question. The scatter asks how income and longevity move together in 2007. The boxplot asks how the outcome varies by group. The time series asks how one country you care about moved through history.

```r
gap_2007 <- gapminder |> filter(year == 2007)

nrow(gap_2007)   # 142 rows: one per country in 2007

fig_scatter <- ggplot(gap_2007, aes(x = log10_gdp, y = lifeExp, colour = continent)) +
  geom_point(alpha = 0.8) +
  labs(
    title = "Income and life expectancy, 2007",
    x = "GDP per capita (log10 scale)",
    y = "Life expectancy (years)"
  ) +
  theme_minimal()

fig_box <- ggplot(gap_2007, aes(x = continent, y = lifeExp)) +
  geom_boxplot() +
  labs(
    title = "Life expectancy by continent, 2007",
    x = "Continent",
    y = "Life expectancy (years)"
  ) +
  theme_minimal()

kenya <- gapminder |> filter(country == "Kenya")

fig_kenya <- ggplot(kenya, aes(x = year, y = lifeExp)) +
  geom_line(linewidth = 1, colour = "forestgreen") +
  labs(
    title = "Life expectancy in Kenya, 1952-2007",
    x = "Year",
    y = "Life expectancy (years)"
  ) +
  theme_minimal()
```

Each figure justifies a modeling decision: the scatter's curvature is why income enters on the log scale, the boxplot's spread across continents is why `continent` joins the model as a feature, and the Kenya line is the concrete story your report's reader will remember.

## 5. Stage 4 - Model

The model stage is Module 23's full path, compressed: seed first, split the 2007 rows, declare the recipe, specify the model, bundle, fit. The seed is fixed before the split so a rerun reproduces the same training and testing rows - and this script sets it once, at the top of the modeling section, before any randomness.

```r
set.seed(2026)   # fixed BEFORE the split: same rows every run

gap_split <- initial_split(gap_2007, prop = 0.8)
gap_train <- training(gap_split)
gap_test  <- testing(gap_split)

nrow(gap_train) + nrow(gap_test)   # 142: every country used exactly once

gap_rec <- recipe(lifeExp ~ log10_gdp + continent, data = gap_train) |>
  step_dummy(continent) |>
  step_zv(all_predictors())

lm_spec <- linear_reg() |> set_engine("lm") |> set_mode("regression")

gap_fit <- workflow() |>
  add_recipe(gap_rec) |>
  add_model(lm_spec) |>
  fit(data = gap_train)

gap_fit
#> the workflow: recipe, spec, and the fitted coefficients
```

Note what the recipe does and does not contain: `log10_gdp` was computed in the clean stage, so the recipe only needs the dummy columns and the zero-variance guard. The split, recipe, and spec are the parts of this stage you will reuse verbatim for any tabular dataset.

## 6. Stage 5 - Evaluate

Evaluation touches the test rows exactly once. `augment()` carries the fitted workflow over the testing set, and `metrics()` scores it on rmse, mae, and rsq. The comparison that makes the score honest is the mean baseline: a lazy model that predicts the training mean for every country.

```r
gap_results <- augment(gap_fit, new_data = gap_test)

model_metrics <- metrics(gap_results, truth = lifeExp, estimate = .pred) |>
  mutate(model = "linear_reg")

model_metrics
#> rmse, mae, rsq: the default metric set for a numeric outcome,
#> computed on rows the model never saw

baseline_results <- gap_test |> mutate(.pred = mean(gap_train$lifeExp))

baseline_metrics <- metrics(baseline_results, truth = lifeExp, estimate = .pred) |>
  mutate(model = "mean_baseline")

baseline_metrics
#> the lazy model's scores; the fitted model must beat these
```

Read rmse in years and ask the only question that matters: did the model learn anything beyond the average? If its rmse is not clearly below the baseline's, the honest report says so.

## 7. Stage 6 - Interpret

Interpretation turns coefficients into sentences. `broom::tidy()` extracts the fitted model's coefficient table, and the plain-language summary is written against it - in comments here, in your report's findings section in Module 37.

```r
tidy(extract_fit_parsnip(gap_fit))
#> the coefficient table: intercept, the log10_gdp slope, and one
#> dummy per continent except the reference level

# Five-sentence plain-language summary (your capstone writes this in
# its own words, quoting the numbers printed above):
#   1. This model asks how much of the country-to-country variation
#      in 2007 life expectancy goes with income and continent.
#   2. Higher income goes with longer life: each tenfold rise in GDP
#      per capita is associated with about the log10_gdp slope above,
#      in years.
#   3. Holding income fixed, continents sit above or below the
#      reference by the dummy offsets printed above.
#   4. On countries the model never saw, its typical error is the
#      rmse above, in years - clearly better than the mean baseline.
#   5. This is an association, not proof that income causes
#      longevity: the model describes a pattern, not a lever.
```

Sentence 5 is the one beginners skip and reviewers demand. Every capstone model in this course ends with its limits, stated plainly.

## 8. Stage 7 - Export

A run that leaves no artifacts leaves no evidence. The pipeline saves two figures - the scatter and the Kenya line - with `ggsave()`, and writes the model-versus-baseline metrics to a CSV, all under `outputs/`.

```r
dir.create("outputs", showWarnings = FALSE)

ggsave(
  file.path("outputs", "capstone_fig_scatter_2007.png"),
  plot = fig_scatter, width = 6, height = 5, dpi = 300
)
# -> a 1800 x 1500 pixel PNG (6 x 5 inches at 300 dpi)

ggsave(
  file.path("outputs", "capstone_fig_kenya_line.png"),
  plot = fig_kenya, width = 6, height = 4, dpi = 300
)
# -> a 1800 x 1200 pixel PNG (6 x 4 inches at 300 dpi)

model_vs_baseline <- dplyr::bind_rows(model_metrics, baseline_metrics)

readr::write_csv(model_vs_baseline, file.path("outputs", "capstone_metrics.csv"))
# -> outputs/capstone_metrics.csv: six rows, three metrics x two models
```

The boxplot can be saved the same way if your report needs it. The CSV is the one-line summary a reviewer reads first: which model, which metrics, by how much it beat the baseline.

## 9. Swapping in your own dataset

Mirroring the pipeline is a find-and-replace exercise with judgment at exactly five points. Import: your loader line and file path. Clean: the steps your Module 35 audit flagged - factor conversions, text-to-number parsing, deduplication. EDA: the same three figure shapes - scatter, boxplot, one entity's time series - with your columns. Model: your response and features in the recipe; the seed, split, workflow, and spec stay as written. Evaluate and export: identical code, your file names. The stages that must not change are the discipline stages: the seed before the split, the baseline beside the model, the limits in the summary.

## Key Takeaways

- The seven stages - import, clean, EDA, model, evaluate, interpret, export - are the Milestone 4 rubric, one comment block each, run top to bottom.
- Cleaning is audit-driven: only the flagged columns get fixed, in the script, never in clicks.
- The EDA set is three figures with three jobs - relationship, group comparison, one-entity history - and each justifies a modeling decision.
- The model stage is Module 23 compressed: seed, `initial_split()`, recipe with `step_dummy()`, `workflow()`, `fit()` - the seed always first.
- Evaluation compares the fitted model against the mean baseline on untouched test rows; rmse in years, one honest verdict.
- Interpretation is a coefficient table plus five sentences, ending with the model's limits.
- Export turns the run into evidence: two PNGs and a model-versus-baseline CSV under `outputs/`.

## Checklist before Module 37

- [ ] I ran the reference pipeline top to bottom and can name what each stage contributes to the rubric.
- [ ] I can state the swap for my own dataset at each of import, clean, EDA, and model - and say which stages must not change.
- [ ] I produced the three-figure EDA set and can say what question each figure answers.
- [ ] I fitted the model through the seeded split-recipe-workflow path and know why the seed comes before the split.
- [ ] I compared rmse against the mean baseline and can state, in one sentence, whether my model learned anything beyond the average.
- [ ] I wrote a five-sentence summary of the model that ends with its limits.
- [ ] I ran the exercises and checked my answers against the solutions.

**Next:** Module 37 - Capstone project: portfolio write-up and publishing, where the pipeline becomes a polished, licensed, published repository.

## Free YouTube video and hands-on practice

Open the [free Module 36 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-36-capstone-analysis). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
