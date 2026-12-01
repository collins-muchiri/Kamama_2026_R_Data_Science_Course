# Module 37 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(dplyr)

dir.create("outputs", showWarnings = FALSE)

audit_one_file <- function(f) {
  lines <- readLines(f, warn = FALSE)
  needs_seed <- any(grepl("sample\\(|initial_split\\(", lines))
  has_seed   <- any(grepl("set\\.seed\\(", lines))
  tibble::tibble(
    file           = f,
    n_lines        = length(lines),
    absolute_paths = any(grepl("C:/|/Users/|/home/", lines)),
    setwd_found    = any(grepl("setwd\\(", lines)),
    seed_ok        = !needs_seed || has_seed
  )
}

audit_project <- function(project_dir = ".", exclude = character()) {
  r_files <- list.files(
    project_dir,
    pattern     = "\\.R$|\\.Rmd$",
    recursive   = TRUE,
    ignore.case = TRUE,
    full.names  = TRUE
  )
  r_files <- r_files[!basename(r_files) %in% exclude]
  if (length(r_files) == 0) {
    return(tibble::tibble(
      file = character(), n_lines = integer(),
      absolute_paths = logical(), setwd_found = logical(),
      seed_ok = logical()
    ))
  }
  dplyr::bind_rows(lapply(r_files, audit_one_file))
}
```

## Exercise 1 - Audit a module folder

```r
audit_project(file.path("modules", "36_capstone_analysis"))
#> one row for 36_capstone_analysis.R; absolute_paths FALSE,
#> setwd_found FALSE, seed_ok TRUE
```

The Module 36 script passes all three checks: it builds every path with `file.path()`, never calls `setwd()`, and calls `set.seed(2026)` at the top of the file - before any `initial_split()` - so the seed check finds what it needs. Auditing the Module 37 folder with the exclusion shows the empty case:

```r
audit_project(
  file.path("modules", "37_capstone_portfolio"),
  exclude = "37_capstone_publishing.R"
)
#> zero rows: the only .R file in the folder is the excluded audit
#> script itself, whose grepl() pattern strings would otherwise be
#> flagged as absolute paths - a false positive by construction
```

The exclusion prevented the audit from flagging its own pattern text; without it, every automated check would report a defect that exists only because the check reads its own source as data.

## Exercise 2 - Seed discipline drill

```r
writeLines(c("x <- sample(1:6, 1)", "x"),
           file.path("outputs", "seed_check_demo.R"))

audit_one_file(file.path("outputs", "seed_check_demo.R"))
#> seed_ok FALSE: the file samples without a seed

writeLines(c("set.seed(2026)", "x <- sample(1:6, 1)", "x"),
           file.path("outputs", "seed_check_demo.R"))

audit_one_file(file.path("outputs", "seed_check_demo.R"))
#> seed_ok TRUE: a set.seed() line now precedes the sampling
```

The two `seed_ok` values were FALSE and then TRUE, and the only difference between the runs is the one added `set.seed(2026)` line - which is exactly what the check exists to catch: randomness whose results change on every rerun, fixed by a single line that makes the draw reproducible.

## Exercise 3 - Findings paragraph

```r
library(tidymodels)
source(file.path("data", "gapminder", "load_data.R"))

gapminder <- gapminder |>
  mutate(continent = factor(continent), log10_gdp = log10(gdpPercap))

gap_2007 <- gapminder |> filter(year == 2007)

set.seed(2026)
gap_split <- initial_split(gap_2007, prop = 0.8)

gap_fit <- workflow() |>
  add_recipe(recipe(lifeExp ~ log10_gdp + continent,
                    data = training(gap_split)) |>
               step_dummy(continent)) |>
  add_model(linear_reg() |> set_engine("lm") |> set_mode("regression")) |>
  fit(data = training(gap_split))

tidy(extract_fit_parsnip(gap_fit))   # the coefficient table
metrics(augment(gap_fit, new_data = testing(gap_split)),
        truth = lifeExp, estimate = .pred)   # the test metrics
```

Worked findings paragraph, with the numbers quoted from your own printed tables:

```r
# 1. ANSWER:   "In 2007, richer countries tended to live longer."
# 2. EVIDENCE: "Each tenfold rise in GDP per capita was associated
#              with the log10_gdp slope from the coefficient table,
#              in years, and on the countries the model never saw,
#              its rmse beat the mean baseline's."
# 3. CAVEAT:   "This is an association in one year of data, not
#              proof that income causes longevity."
```

The sentence a non-technical reader remembers is the answer sentence; what was cut to make it stand out is everything methodological - splits, seeds, dummy columns - which moved into Reproducibility, where the readers who want them will look for them. The evidence sentence keeps exactly one number and its units, and the caveat closes without hedging the finding away.

## Exercise 4 - Fill the README template

Worked fill for the Module 36 gapminder pipeline, with every `Answer here:` line replaced:

```markdown
# Income and longevity across countries in 2007

## Question
In gapminder's 2007 data, how strongly is life expectancy associated
with log10 GDP per capita, and how much country-to-country variation
does that association explain?

## Data
The course gapminder data: 1704 rows of life expectancy and GDP per
capita for 142 countries at twelve five-year steps (1952-2007).
Source and license are recorded in data/README.md; the 2007 subset
(142 rows) is the modeling sample.

## Method
36_capstone_analysis.R runs the pipeline in order: import via the
course loader; clean (continent to factor, log10_gdp); three-figure
EDA; a tidymodels linear regression through a workflow; evaluation
against the mean baseline; export of two figures and a metrics CSV
to outputs/.

## Findings
In 2007, richer countries tended to live longer. Each tenfold rise
in GDP per capita was associated with the log10_gdp slope from the
coefficient table, in years, and the model's test rmse beat the mean
baseline's. This is an association in one year of data, not proof
that income causes longevity.

## Reproducibility
Requires R 4.3 or later with tidymodels and readr; run
`source("36_capstone_analysis.R")` top to bottom from the project
root with `set.seed(2026)` fixed before the split. The environment
record ships as outputs/sessionInfo.txt.

## Contact
Answer here: your name, GitHub handle, email - or the equivalent
lines from your own capstone, filled in for real.
```

Reproducibility names the exact command, the seed, and the environment record - the three things a stranger needs to re-run and match your numbers. The audit then verifies the code claims the README makes:

```r
audit_project("path/to/your-capstone")
#> drive every flagged row to PASS by fixing the flagged lines
```

## Exercise 5 - Publishing run-through

```r
# 1. Repository created (github.com/new or usethis::use_github()
#    from inside the project).
#    Evidence: comment the repository URL, e.g.
#    https://github.com/your-handle/your-capstone
#
# 2. Project pushed: git init, git add ., git commit, git push
#    (Module 33 mechanics), or usethis::use_github() pushed for you.
#    Suggested commit message: "Capstone pipeline, README, license"
#
# 3. About -> gear icon: description and topics added.
#    Example description: "Income and longevity in 2007 - a
#    reproducible R capstone."
#    Example topics: r, data-science, capstone
#
# 4. License added from inside the project:
usethis::use_mit_license("Your Name")
#    -> writes LICENSE (and LICENSE.md); confirm it appears in the
#       pushed tree on the repository page
#
# 5. Optional rendering, chosen route commented:
#    - GitHub Pages: repo Settings -> Pages -> deploy from branch
#    - or, for a Quarto report, from a terminal in the project:
#      quarto publish gh-pages
#    - (a Shiny app would need shinyapps.io or Posit Connect, since
#      static hosts cannot run apps)
#
# 6. Profile -> Customize your pins -> pin the capstone repository.
#    Then the final check:
audit_project("path/to/your-capstone")
#> checklist all PASS: no absolute paths, no setwd(), a set.seed()
#> wherever the project samples or splits
```

The run-through is documented as comments because it happens in your repository, on your machine, with your credentials - the course never pushes anything for you. Once the checklist is all PASS and the pins are set, Module 37 is done: tick Modules 35, 36, and 37 in `PROGRESS.md`, publish the capstone, and Milestone 4 - and the course - is complete.

## Where to go next

Tick Module 37 in `PROGRESS.md` - doing so completes Milestone 4 and the course. If any solution still feels unclear, re-run the lesson examples for that topic before publishing your capstone.
