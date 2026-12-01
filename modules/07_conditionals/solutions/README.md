# Module 07 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Tier the households

```r
household_size <- 9
if (household_size <= 4) {
  tier <- "small"
} else if (household_size <= 7) {
  tier <- "medium"
} else {
  tier <- "large"
}
tier   # "large"

household_size <- 4    # re-running gives tier <- "small"
household_size <- 7    # re-running gives tier <- "medium"

cash_unknown <- NA
verdict <- if (isTRUE(cash_unknown >= 5000)) "eligible" else "needs review"
verdict   # "needs review"
```

The chain reads top-down and stops at the first match, so the boundaries must not overlap. `isTRUE()` turns a missing or multi-value condition into `FALSE`, which lets the `else` branch speak for "we cannot say".

## Exercise 2 - if as an expression

```r
score <- 74
result <- if (score >= 65) "credit" else "pass"
result   # "credit"

score <- 91   # result <- "distinction" only if you extend the chain;
              # with this one-line form the result is "credit"
score <- 48   # result <- "pass"

label <- if (score >= 65) {
  message("scoring complete")
  "credit"
} else {
  message("scoring complete")
  "pass"
}
label   # "pass": the value of the last expression inside the braces
```

The braced `if` returns the last expression in whichever branch ran, so assignments keep working even when a branch prints something along the way.

## Exercise 3 - The vectorized trap

```r
cash <- c(7500, 1200, 5000)
cash >= 5000   # TRUE FALSE TRUE: logical, length 3

# if (cash >= 5000) "eligible" else "review"
# Error: the condition has length > 1 (R 4.3 and later)
# The comparison is vectorized but if() makes one scalar decision,
# so it refuses to choose among three conflicting answers.

status1 <- ifelse(cash >= 5000, "eligible", "review")
status2 <- if_else(cash >= 5000, "eligible", "review")
status1   # "eligible" "review" "eligible"
status2   # "eligible" "review" "eligible"

interviews <- as.Date(c("2026-10-15", "2026-11-05"))

shifted_ifelse <- ifelse(interviews > as.Date("2026-10-31"),
                         interviews + 1, interviews)
class(shifted_ifelse)   # "numeric": ifelse() stripped the Date class

shifted_if_else <- if_else(interviews > as.Date("2026-10-31"),
                           interviews + 1, interviews)
class(shifted_if_else)  # "Date"
shifted_if_else         # "2026-10-15" "2026-11-06"
```

`ifelse()` answers correctly but returns a bare numeric vector, so any later date arithmetic or formatting breaks. `if_else()` keeps the Date class, which is why it is the course default whenever dplyr is loaded.

## Exercise 4 - case_when on gapminder

```r
source(file.path("data", "gapminder", "load_data.R"))

gapminder_banded <- gapminder |>
  mutate(
    life_exp_band = case_when(
      lifeExp < 50 ~ "under 50",
      lifeExp < 65 ~ "50 to 65",
      lifeExp < 75 ~ "65 to 75",
      TRUE ~ "75 and over"
    )
  )

gapminder_banded |> count(life_exp_band)

band_counts <- gapminder_banded |> count(life_exp_band)
sum(band_counts$n) == nrow(gapminder)   # TRUE
```

The `TRUE ~` branch guarantees that every row receives a band, which is why the counts sum to the full table. Without it, any row matching no condition would get `NA`, and the total would still be 1,704 rows but with an `"NA"` band hiding silently in the output.

## Exercise 5 - Warning status and skip logic

```r
binti_survey <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

binti_flagged <- binti_survey |>
  mutate(
    warning_status = case_when(
      early_warning_received == "yes" & early_action_cash_received == "yes" ~ "warned with cash",
      early_warning_received == "yes" ~ "warned without cash",
      early_warning_received == "no" ~ "not warned",
      TRUE ~ NA_character_
    )
  )

count(binti_flagged, warning_status)
# one row per status present in the file

binti_flagged <- binti_flagged |>
  mutate(
    lead_time_clean = if_else(early_warning_received == "yes",
                              as.double(lead_time_hours),
                              NA_real_)
  )

binti_flagged |>
  filter(early_warning_received == "no") |>
  summarize(not_warned_rows = n(), lead_time_still_blank = sum(is.na(lead_time_clean)))
# the two counts are equal: blanks preserved as NA
```

A blank lead time means the question was never asked, because the form's skip logic only shows that question to warned households. Filling it with 0 would invent the claim "zero hours of warning", the strongest possible reading of silence, and would drag any later average toward zero. `NA` keeps "unknown" honest.

## Exercise 6 - Routing with switch

```r
hub_for <- switch(
  "Kilifi",
  Turkana = "Lodwar",
  Kilifi = "Kilifi Town",
  Garissa = "Garissa Town",
  "no hub on file"
)
hub_for   # "Kilifi Town"

switch("Wajir", Turkana = "Lodwar", Kilifi = "Kilifi Town")
# NULL: no match and no default, so the console prints nothing
switch("Wajir", Turkana = "Lodwar", Kilifi = "Kilifi Town", "no hub on file")
# "no hub on file"
```

`switch()` takes exactly one string, so it routes one value at a time and cannot recode a column. The vectorized counterpart for a whole column of strings is `dplyr::case_when()`.

## Exercise 7 - A transfer-band classifier

```r
band <- function(cash_kes, warned) {
  if (is.na(cash_kes)) {
    return(NA_character_)
  }
  if (!warned) {
    return("not eligible")
  }
  if (cash_kes < 5000) {
    return("review")
  }
  "full transfer"
}

band(NA, TRUE)      # NA
band(1200, TRUE)    # "review"
band(7500, TRUE)    # "full transfer"
band(7500, FALSE)   # "not eligible"

binti_flagged <- binti_survey |>
  mutate(
    cash_num = as.numeric(gsub(",", "", as.character(cash_amount_kes), fixed = TRUE)),
    transfer_band = case_when(
      is.na(cash_num) ~ NA_character_,
      early_warning_received == "no" ~ "not eligible",
      cash_num < 5000 ~ "review",
      TRUE ~ "full transfer"
    )
  )

count(binti_flagged, transfer_band)
# one row per band present in the file
```

The function and the `case_when()` encode the same rules, but they run in different worlds: the function handles one scalar pair at a time with early returns, while the `case_when()` applies the identical decision table to a whole column. The `as.numeric(gsub(...))` step strips thousands separators defensively; Module 09 turns exactly that line into a tested, reusable function.

## Where to go next

Tick Module 07 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 08.
