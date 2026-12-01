# Lab 07 - Model life expectancy

Supports Module 19 (descriptive statistics), Module 20 (correlation
analysis), and Module 21 (linear regression). Estimated time: 75-90 minutes.

## The story

Does money buy years? For 2007 you will describe the variables, correlate
income with life expectancy before and after a log10 transform, and then fit
the model Module 21 built toward: `lifeExp ~ log10(gdpPercap) + continent`.
The payoff is reading `broom::tidy()` output in plain language - especially
the slope, which lives on the order-of-magnitude scale you met in lab-02.

## What you will practice

- `summary()` and grouped `summarize()` with n, median, mean, sd, min, max
- `cor()` before and after `log10()`, plus a Spearman cross-check
- `lm()` with a transformed predictor and a categorical adjuster
- `broom::tidy()` and `broom::glance()` instead of squinting at
  `summary()` output
- `predict()` for hypothetical countries and for one real country
- A fitted-vs-residual look with `broom::augment()`

## The data

Load gapminder with `source(file.path("data", "gapminder", "load_data.R"))`
from the course project root, then filter `year == 2007` into `gap_2007`.
gapminder has no missing values, so `cor()` and `lm()` need no `na.rm`
gymnastics here. The 2007 slice has one row per country.

## Tasks

1. **Describe.** Run `summary()` on `lifeExp` and `gdpPercap` in 2007, then
   build a grouped summarize with one row per continent: country count,
   median, mean, sd, min, and max of `lifeExp`.
2. **Correlate.** `cor(gdpPercap, lifeExp)` on the 2007 slice, then
   `cor(log10(gdpPercap), lifeExp)`. Add
   `cor(..., method = "spearman")` as a rank-based cross-check, and explain
   in a comment why Spearman is identical whether or not you log the income
   axis.
3. **Fit.** `lm(lifeExp ~ log10(gdpPercap) + continent, data = gap_2007)`.
   Inspect with `broom::tidy()` and `broom::glance()`, and print confidence
   intervals with `confint()` if you are curious.
4. **Interpret.** In comments: (a) what the log10 slope means - the change
   in life expectancy per tenfold increase in GDP per capita, holding
   continent fixed; (b) which continent is the reference level (hint: the
   continent that does NOT appear as a row in `tidy()` is the reference,
   and factor levels sort alphabetically); (c) why the intercept describes
   a country with `gdpPercap = 1` dollar and should not be taken literally.
5. **Predict.** Build a small tibble of hypothetical countries
   (`gdpPercap = 500, 5000, 50000`, all on the reference continent - the
   factor must carry the model's levels) and `predict()` from the model.
   Then filter out Kenya's 2007 row, `predict()` for it, and compare the
   fitted value with the observed `lifeExp` in a comment.
6. **Check.** `broom::augment()` the model and plot `.fitted` against
   `.resid` with a dashed zero line. Note in a comment whether the cloud
   looks structureless or shows curvature - curvature would mean the log10
   transform did not finish the job.

## Hints

- Module 20 distinguishes Pearson and Spearman; the log transform is
  monotone, which is the key to the Spearman observation.
- Module 21 builds exactly this model; its interpretation section shows how
  to read a slope on a transformed scale.
- `broom::tidy()` returns one row per coefficient, `broom::glance()` one
  row per model, and `broom::augment()` one row per observation.

## Starter and solution

Work through the numbered `# TODO` markers in `starter.R` top to bottom.
Open `solution.R` only after you have attempted the step, and compare with
the `#>` comments, which show the expected printed output.

## Expected output

- A continent table with five rows and the six requested summary columns.
- Two Pearson correlations (raw and logged income) and one Spearman; the
  logged one is the scale the model works on.
- A `tidy()` table with an intercept, one log10 slope, and four continent
  coefficients (five continents minus the reference), plus a `glance()` row
  with r.squared and friends.
- Three predictions for the hypothetical countries and one
  fitted-vs-observed comparison for Kenya.
- One fitted-vs-residual plot.

## Self-check questions

1. Why does `log10()` usually improve the linear fit between income and
   life expectancy?
2. How do you read the log10 slope in words - per one unit of what?
3. Which continent does R choose as the reference, and how can you tell
   from the `tidy()` output alone?
4. What does `glance()` tell you that `tidy()` does not?
