# Challenge 2 - Clean and Summarize

**Phase:** 2 | **Type:** coding challenge | **Estimated effort:** 90-120 minutes

## The problem

The Binti Rising program team wants a one-page picture of conditions across the five counties covered by the 2026 household survey. Starting from the raw Kobo export at `data/binti-rising/kobo-household-survey_synthetic_2026.csv`, produce:

1. A county summary table with exactly one row per county.
2. One ggplot figure comparing the counties.
3. Both saved under `outputs/`.

The raw file is messy in known ways: three submission IDs are duplicated (`BR-0100`, `BR-0125`, `BR-0251`), `cash_amount_kes` mixes comma-formatted text, `girls_enrolled` has 8 missing values and some `-0.0` entries, and `lead_time_hours` is blank whenever a household did not receive an early warning (skip logic). Your cleaning must handle each quirk deliberately and document each decision.

## Starter code

```r
library(tidyverse)

# 1. Import ---------------------------------------------------------------
survey_raw <- read_csv(
  here::here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

# 2. Clean ----------------------------------------------------------------
# Handle, in documented steps: duplicated submission IDs, comma strings in
# cash_amount_kes, the -0.0 entries and missing values in girls_enrolled,
# and the skip-logic blanks in lead_time_hours.
survey <- survey_raw

# 3. County summary -------------------------------------------------------
# One row per county. Suggested columns: households surveyed, mean household
# size, share of households receiving cash, median cash amount among
# recipients, and mean lead time among warned households.
county_summary <- survey

# 4. Figure ---------------------------------------------------------------
# One ggplot figure comparing counties. Axis labels, a title, and a caption
# are part of the acceptance criteria.

# 5. Export and checks ----------------------------------------------------
# Write the table and the figure under outputs/, then prove the acceptance
# criteria with stopifnot().
dir.create(here::here("outputs"), showWarnings = FALSE)
```

## Acceptance criteria

- [ ] The script runs top to bottom from a fresh session and creates everything it needs under `outputs/`.
- [ ] The analysis dataset has zero duplicated `submission_id` values, and the decision is documented in a comment.
- [ ] `cash_amount_kes` is numeric; no comma strings remain; the count of missing values is stated in a comment and is not caused by parsing failures.
- [ ] Skip-logic missingness is preserved: `lead_time_hours` stays `NA` for households that did not receive an early warning, and those `NA`s are not replaced with `0`.
- [ ] `girls_enrolled` keeps its 8 missing values as `NA`, and the `-0.0` entries are handled by a documented rule.
- [ ] `county_summary` has exactly 5 rows (Tana River, Turkana, Kilifi, Samburu, Garissa) and at least the suggested columns above.
- [ ] The figure has informative axis labels (not raw column names), a descriptive title, and a caption citing the synthetic source file (`data/binti-rising/kobo-household-survey_synthetic_2026.csv`).
- [ ] The table is written to `outputs/` as CSV and the figure is saved with `ggsave()` (PNG or similar).
- [ ] A final `stopifnot()` block proves: no duplicated IDs, `cash_amount_kes` is numeric, all 5 counties are present, and `lead_time_hours` is `NA` wherever no warning was received.

## Hints

- Build the summary with `group_by(county) |> summarise(...)`; a share is just `mean()` of a logical vector.
- For cash summaries among recipients only, decide between filtering first and using `na.rm = TRUE`, and say which you chose in a comment.
- `scales::label_comma()` makes KES axes readable.
- The caption goes in `labs(caption = ...)`.
- Good figure options: cash received by county, or the distribution of lead time among warned households. Pick one and execute it well rather than three poorly.
