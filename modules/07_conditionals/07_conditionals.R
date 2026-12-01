# ============================================================
# Module 07 - Conditionals: if, else, ifelse, switch
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(dplyr)
library(readr)

# gapminder arrives via a loader script; the survey is read in
# section 9.
source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Making decisions with if -----------------------------
# The condition must be one definite TRUE or FALSE value.
household_cash <- 7500
if (household_cash >= 5000) {
  print("Eligible for the full anticipatory transfer")
}
# "Eligible for the full anticipatory transfer"

cash_unknown <- NA
# if (cash_unknown >= 5000) print("eligible")
# Error: missing value where TRUE/FALSE needed
if (isTRUE(cash_unknown >= 5000)) {
  print("eligible")
} else {
  print("check the source file")
}
# "check the source file"

# ---- 2. else and else if -------------------------------------
household_size <- 9
if (household_size <= 4) {
  tier <- "small"
} else if (household_size <= 7) {
  tier <- "medium"
} else {
  tier <- "large"
}
tier   # "large"

# Re-run the same block with household_size <- 4 and tier
# becomes "small": branches are read top-down, first match wins.

# ---- 3. if is an expression ----------------------------------
score <- 74
result <- if (score >= 65) "credit" else "pass"
result   # "credit"

# ---- 4. The vectorized trap ----------------------------------
cash <- c(7500, 1200, 5000)
cash >= 5000   # TRUE FALSE TRUE: the comparison is vectorized...
# if (cash >= 5000) "eligible" else "review"
# Error: the condition has length > 1 (R 4.3 and later)

ifelse(cash >= 5000, "eligible", "review")
# "eligible" "review" "eligible"

# ifelse() also strips attributes, so classes can vanish:
interviews <- as.Date(c("2026-10-15", "2026-11-05"))
shifted <- ifelse(interviews > as.Date("2026-10-31"), interviews + 1, interviews)
class(shifted)   # "numeric": the Date class is gone

# ---- 5. ifelse() versus dplyr::if_else() ---------------------
if_else(interviews > as.Date("2026-10-31"), interviews + 1, interviews)
# "2026-10-15" "2026-11-06", still Date

ifelse(c(TRUE, FALSE), 1, "one")        # "1" "one": silent coercion
# if_else(c(TRUE, FALSE), 1, "one")     # error: outputs must share a type

ifelse(c(TRUE, FALSE), NA, "no")        # NA "no"
# if_else(c(TRUE, FALSE), NA, "no")     # error: NA has the wrong type
if_else(c(TRUE, FALSE), NA_character_, "no")   # NA "no"

# ---- 6. case_when(): many branches, first match wins ---------
score <- 74
case_when(
  score >= 80 ~ "distinction",
  score >= 65 ~ "credit",
  score >= 50 ~ "pass",
  TRUE ~ "fail"
)   # "credit"

scores <- c(91, 74, 48, NA)
case_when(
  scores >= 80 ~ "distinction",
  scores >= 65 ~ "credit",
  scores >= 50 ~ "pass",
  TRUE ~ "fail"
)   # "distinction" "credit" "fail" "fail": TRUE also caught the NA

case_when(
  is.na(scores) ~ NA_character_,
  scores >= 80 ~ "distinction",
  scores >= 65 ~ "credit",
  scores >= 50 ~ "pass",
  TRUE ~ "fail"
)   # "distinction" "credit" "fail" NA: missing stays missing

# ---- 7. switch(): routing on one string ----------------------
hub_for <- switch(
  "Turkana",
  Turkana = "Lodwar",
  Kilifi = "Kilifi Town",
  Garissa = "Garissa Town",
  "no hub on file"
)
hub_for   # "Lodwar"

switch("Wajir", Turkana = "Lodwar", Kilifi = "Kilifi Town")
# NULL: no match and no default (the console prints nothing)
switch("Wajir", Turkana = "Lodwar", Kilifi = "Kilifi Town", "no hub on file")
# "no hub on file"

# ---- 8. Guarding logic: isTRUE(), &&, ||, early returns ------
TRUE && FALSE    # FALSE
TRUE && NA       # NA: && does not skip a real NA
TRUE || NA       # TRUE: || short-circuits on the first TRUE
FALSE && NA      # FALSE: && short-circuits on the first FALSE
c(TRUE, FALSE) & c(TRUE, TRUE)   # TRUE FALSE: & compares element by element

isTRUE(NA)               # FALSE
isTRUE(c(TRUE, TRUE))    # FALSE: not a single TRUE
any(c(FALSE, TRUE, FALSE))   # TRUE
all(c(FALSE, TRUE, FALSE))   # FALSE

cash_label <- function(amount) {
  if (is.na(amount)) {
    return(NA_character_)
  }
  if (amount <= 0) {
    return("invalid amount")
  }
  if (amount >= 50000) {
    return("large transfer")
  }
  "standard transfer"
}
cash_label(NA)      # NA
cash_label(-5)      # "invalid amount"
cash_label(60000)   # "large transfer"
cash_label(7500)    # "standard transfer"

# ---- 9. Conditionals inside mutate(): the survey flags -------
binti_survey <- read_csv(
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
# one row per status actually present in the file

# Skip logic: the lead-time question is only asked when an early
# warning was received, so blanks mean "not asked", never zero.
binti_flagged <- binti_flagged |>
  mutate(
    lead_time_clean = if_else(early_warning_received == "yes",
                              as.double(lead_time_hours),
                              NA_real_)
  )

binti_flagged |>
  filter(early_warning_received == "no") |>
  summarize(not_warned_rows = n(), lead_time_still_blank = sum(is.na(lead_time_clean)))
# both counts match: the skip logic holds all the way through

# ---- 10. Life expectancy bands on gapminder ------------------
gapminder |>
  mutate(
    life_exp_band = case_when(
      lifeExp < 50 ~ "under 50",
      lifeExp < 65 ~ "50 to 65",
      lifeExp < 75 ~ "65 to 75",
      TRUE ~ "75 and over"
    )
  ) |>
  count(life_exp_band)
# four bands; the counts add up to the full gapminder table

# Done. Tick Module 07 in PROGRESS.md and move to the exercises.
