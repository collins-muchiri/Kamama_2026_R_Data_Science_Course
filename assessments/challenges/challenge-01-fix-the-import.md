# Challenge 1 - Fix the Import

**Phase:** 1 | **Type:** coding challenge | **Estimated effort:** 45-90 minutes

## The problem

A teammate wrote a script to import the Binti Rising household survey for the first time, and it has been passed around without anyone getting it to run cleanly. The file lives at `data/binti-rising/kobo-household-survey_synthetic_2026.csv` inside the course project. The script below contains exactly six deliberate bugs, one per flagged comment. Your job is to find and fix all six until every acceptance criterion passes.

What the script is supposed to achieve:

- Import the survey with correct column types.
- Treat blank cells as missing values.
- Keep `cash_amount_kes` as real numbers even though the raw file stores them as text with thousands separators (for example `"15,000"`).
- End with one row per submission, ready for analysis.

## Starter code (broken)

```r
library(tidyverse)

survey_raw <- read_csv(
  "data\\binti-rising\\kobo-household-survey_synthetic_2026.csv",  # Bug 1
  col_types = cols(
    submission_id              = col_character(),
    submission_date            = col_character(),                   # Bug 2
    county                     = col_factor(levels = c("Tana River", "Turkana",
                                                       "Kilifi", "Samburu", "Garissa")),
    respondent_age             = col_double(),
    respondent_gender          = col_character(),
    household_size             = col_double(),
    girls_enrolled             = col_double(),
    early_warning_received     = col_character(),
    lead_time_hours            = col_double(),
    early_action_cash_received = col_character(),
    cash_amount_kes            = col_double(),                      # Bug 3
    displacement_days          = col_double(),
    asset_loss_kes             = col_double(),
    school_materials_lost      = col_character(),
    school_disrupted           = col_character()
  ),
  na = "NA"                                                          # Bug 4
)

survey <- survey_raw                                                # Bug 5

stopifnot(nrow(survey) > 0)                                         # Bug 6

glimpse(survey)
```

The comments flag where the bugs live, but not what they are.

## Acceptance criteria

Work through them in order. The challenge is complete only when every box passes from a fresh R session with the course project as the working directory:

- [ ] The script runs top to bottom with no errors and no readr parsing problems.
- [ ] The file path is built with `here::here()` (or `file.path()`) and contains no backslashes and no absolute paths.
- [ ] `submission_date` is a real `Date` column; check the raw file to choose the correct format string for `col_date()`.
- [ ] `cash_amount_kes` is numeric, and any missing values in it are genuine, not the side effect of failed parsing.
- [ ] Every blank cell in the file is `NA` after import; no column holds empty strings where the data is genuinely missing.
- [ ] `survey` has zero duplicated `submission_id` values; `BR-0100`, `BR-0125`, and `BR-0251` each appear exactly once.
- [ ] The final `stopifnot()` block proves at least: all expected columns exist, no duplicated submission IDs, `cash_amount_kes` is numeric, `girls_enrolled` has no negative values, and `lead_time_hours` is `NA` for every household without an early warning.
- [ ] A short comment block at the top of your fixed script lists each bug you found and one sentence on its fix.

## Hints

- Bug 1 is a portability trap: think about which operating systems even understand backslash paths, and what the course recommends for building paths instead.
- Bug 3 is a locale trap: the file uses commas as thousands separators, not as decimal marks, so changing the readr locale is not the fix. Look at which column type accepts such text cleanly at import, or which `readr` function converts `"15,000"` into `15000` afterwards.
- Bug 4: readr's default `na` argument accepts more than one value, and the default is more permissive than the single string used here.
- Bug 5: the file has exactly three duplicated submission IDs. Inspect them with `count()` before you decide how to drop them, and keep one row per ID.
- Bug 6: a check that only proves "some rows exist" would have missed five of the other bugs. Write checks that would have caught them.
- Use `readr::problems()` after import to see exactly which values failed to parse and why.
