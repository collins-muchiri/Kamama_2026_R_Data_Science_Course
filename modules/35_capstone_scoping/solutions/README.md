# Module 35 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(dplyr)
library(readr)

source(file.path("data", "gapminder", "load_data.R"))

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

audit_dataset <- function(df, name) {
  tibble::tibble(
    dataset         = name,
    n_rows          = nrow(df),
    n_cols          = ncol(df),
    n_complete_cols = sum(colSums(is.na(df)) == 0),
    total_missing   = sum(is.na(df)),
    duplicate_rows  = sum(duplicated(df)),
    column_classes  = paste(
      unique(vapply(df, function(x) class(x)[1], character(1))),
      collapse = ", "
    )
  )
}
```

## Exercise 1 - Audit a new dataset

```r
audit_dataset(mtcars, "mtcars")
#> n_rows 32, n_cols 11; the remaining values are computed live
```

Read straight off the run: `n_rows` is 32, `n_cols` is 11, and `n_complete_cols` counts the columns with no missing values. The column to check first is `n_complete_cols` alongside `total_missing`: a dataset with plenty of rows but many incomplete columns forces cleaning decisions into every stage, and one critical column with gaps can quietly disqualify a whole question. The row count only ever tells you whether a model is even possible.

## Exercise 2 - SMART surgery

```r
# (a) "Education in Kenya."
# SMART rewrite: "In the Binti Rising survey, how does the share of
# households with a girl enrolled in school differ between counties
# that received an early-warning message and counties that did not?"
# Letter improved most: SPECIFIC (one outcome, one comparison).

# (b) "Which countries are wealthy?"
# SMART rewrite: "In gapminder's 2007 data, which ten countries had
# the highest GDP per capita, and how does each compare with the
# continent average?"
# Letter improved most: MEASURABLE (a ranked quantity, a stated year).

# (c) "Does cash assistance help households?"
# SMART rewrite: "Among Binti Rising households that received an
# early warning, did those that received early-action cash report
# fewer days displaced than those that did not?"
# Letter improved most: ACHIEVABLE (names variables the survey holds).
```

For rewrite (a) with gapminder columns as the fallback: a response could be `lifeExp` with features `log10(gdpPercap)` and `continent`, restricted to one year. The discipline is the same in every rewrite - name the outcome, the comparison, and the year until the sentence can be graded by code.

## Exercise 3 - Duplicate forensics

```r
audit_dataset(binti, "binti_rising")
#> one compact row; note the duplicate_rows value it reports

binti |>
  count(submission_id) |>
  filter(n > 1)
#> BR-0100, BR-0125, BR-0251: exactly three ids appear more than once

binti |>
  filter(submission_id %in% c("BR-0100", "BR-0125", "BR-0251")) |>
  arrange(submission_id)
#> six rows: the two records behind each of the three repeated ids
```

Comparing each pair shows whether the twin rows match on every column or differ somewhere. Either way the cleaning verdict is stated in code:

```r
# If the pairs are full-row duplicates, distinct() removes them.
# If the pairs differ on other columns, they are one submission
# recorded twice, and distinct(submission_id, .keep_all = TRUE)
# keeps the first record per id instead.
binti_clean <- dplyr::distinct(binti, submission_id, .keep_all = TRUE)

nrow(binti) - nrow(binti_clean)
#> computed: the number of rows the id-level dedup removed
```

Module 36's clean stage should run the id-level dedup before any model sees the data, because duplicated submissions would count some households twice and bias every summary built on them.

## Exercise 4 - Policy check on your chosen dataset

Worked example using the course's own Binti file as the "candidate dataset":

```r
binti_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")

# source: course data folder - a synthetic teaching survey built for
#         this course (no real households)
# license: synthetic course data, freely reusable within the course
# downloaded: shipped with the course repository

file.size(binti_path) / 1024^2
#> the file's size in MB (computed) - compare it against the
#> about-25-MB rule
```

The personal-data check passes structurally: the survey is synthetic, its rows are fictional households identified only by submission ids, and no column holds names, phone numbers, or exact locations of real people. For a real external dataset the same three lines - `source:`, `license:`, `downloaded:` - go into your own `data/README.md`, and every one of the four policy rules must pass before Week 14 ends.

## Exercise 5 - The one-page proposal

Worked example, using gapminder so you can check every claim against a dataset you already know:

```r
# Working title
# Answer here: Income and longevity across countries in 2007.

# The question (one SMART sentence)
# Answer here: In gapminder's 2007 data, how strongly is life
# Answer here: expectancy associated with log10 GDP per capita, and
# Answer here: how much country-to-country variation does the model
# Answer here: explain?

# The data (file, source, license, size, and why it can answer the question)
# Answer here: the course gapminder data (1704 rows, 6 columns),
# Answer here: bundled with the course under its documented license;
# Answer here: it holds lifeExp and gdpPercap per country per year,
# Answer here: which is exactly the pair the question needs.

# The method (import, clean, and EDA steps, in order)
# Answer here: import via the course loader; convert continent to a
# Answer here: factor and compute log10_gdp; EDA as three figures -
# Answer here: 2007 scatter of income versus life expectancy, a
# Answer here: boxplot of life expectancy by continent, and a Kenya
# Answer here: time-series line.

# The model (response variable, features, model family and engine)
# Answer here: linear regression of lifeExp on log10_gdp and
# Answer here: continent, via tidymodels linear_reg() with the
# Answer here: lm engine (Module 23's workflow pattern).

# Honest evaluation (split proportion, seed value, lazy baseline to beat)
# Answer here: initial_split(prop = 0.8) on 2007 rows with
# Answer here: set.seed(2026); the lazy baseline predicts the
# Answer here: training mean for every country, and the model must
# Answer here: beat its rmse on the untouched test rows.

# Week 14-16 milestones (one concrete artifact per week)
# Answer here: Week 14 - this proposal plus the audited dataset;
# Answer here: Week 15 - the pipeline script running top to bottom
# Answer here: with exported figures and a metrics CSV; Week 16 -
# Answer here: the published repository with README, LICENSE, and
# Answer here: findings section.

# Risks and fallback (what could stall this, and the smaller scope you would retreat to)
# Answer here: risk - income alone may leave continent effects doing
# Answer here: the heavy lifting; fallback - restrict to one
# Answer here: continent and compare two years instead of one.
```

Every field names something checkable: the question names its variables, the data section cites the audit, the evaluation names a seed and a baseline. Swap in your own dataset's facts - computed by you, never guessed - and the worksheet becomes your Week 14 deliverable.

## Where to go next

Tick Module 35 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 36.
