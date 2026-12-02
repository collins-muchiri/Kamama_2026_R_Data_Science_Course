# Module 07 - Conditionals: if, else, ifelse, switch

**Estimated time:** 4 hours
**Prerequisites:** Module 06 - Dates and times
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Write `if` / `else if` / `else` branches with scalar conditions and predict which branch runs.
2. Use `if` as an expression that returns a value, not just a statement that prints.
3. Explain why `if()` rejects vector conditions and choose correctly between `ifelse()`, `dplyr::if_else()`, and `case_when()`.
4. Recode whole columns inside `dplyr::mutate()` with `if_else()` and `case_when()`, including the `TRUE ~` default branch.
5. Route among fixed options with `switch()` and guard fragile conditions with `isTRUE()`, `&&`, and `||`.
6. Trace how `NA` flows through every conditional tool, and explain why a blank survey field must stay `NA` rather than become 0.
7. Choose between nested branches and early returns when logic grows.

Analysis is mostly decisions in disguise. A household either received an early warning or did not; a transfer is either large, standard, or invalid; a life expectancy is either below 50, in the middle, or high. This module teaches the four tools R gives you for encoding those decisions, from the single-line `if()` to the vectorized `case_when()`, and shows where each one belongs. The companion script is `07_conditionals.R`, and both running examples are datasets you already know: the binti-rising survey and the course gapminder extract.

## 1. Making decisions with if

`if()` runs a block only when its condition is a single `TRUE` or `FALSE`. That is stricter than it sounds: the condition must be length one, and it must be definitely true or false.

```r
# install.packages("tidyverse")  # run once, first time only
library(dplyr)
library(readr)

household_cash <- 7500
if (household_cash >= 5000) {
  print("Eligible for the full anticipatory transfer")
}
# "Eligible for the full anticipatory transfer"
```

What happens when the value is missing? `NA >= 5000` evaluates to `NA`, and `if()` refuses to run on it:

```r
cash_unknown <- NA
# if (cash_unknown >= 5000) print("eligible")
# Error: missing value where TRUE/FALSE needed

if (isTRUE(cash_unknown >= 5000)) {
  print("eligible")
} else {
  print("check the source file")
}
# "check the source file"
```

`isTRUE()` converts anything that is not a single `TRUE` into `FALSE`, which makes it the standard guard for conditions that might be missing.

## 2. else and else if

Branches chain with `else if` and `else`. R evaluates the conditions from top to bottom and runs the first block whose condition holds; the `else` block catches everything left. Because only one block runs, the boundaries must not overlap, which is why the next condition uses `<= 7` rather than repeating the small-household case.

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
```

Change `household_size` to 4 and re-run the block: `tier` becomes `"small"`. The chain is read top-down, so order matters and the final `else` needs no condition of its own.

## 3. if is an expression

In R, `if` returns a value. That single fact upgrades it from a control structure into a way of assigning:

```r
score <- 74
result <- if (score >= 65) "credit" else "pass"
result   # "credit"
```

The one-line form is idiomatic for short choices; the braced form from Section 1 is better when any branch needs more than one line. Both return values, so both can sit on the right-hand side of `<-`.

## 4. The vectorized trap

Comparison operators are vectorized, but `if()` is not. This mismatch produces one of the most common errors in R:

```r
cash <- c(7500, 1200, 5000)
cash >= 5000   # TRUE FALSE TRUE: the comparison runs on every element

# if (cash >= 5000) "eligible" else "review"
# Error: the condition has length > 1 (R 4.3 and later)
```

The fix is a vectorized conditional that makes one decision per element:

```r
ifelse(cash >= 5000, "eligible", "review")
# "eligible" "review" "eligible"
```

There is also a subtler trap. `ifelse()` returns a bare value and strips attributes, so classes can vanish. Dates are the classic victim:

```r
interviews <- as.Date(c("2026-10-15", "2026-11-05"))
shifted <- ifelse(interviews > as.Date("2026-10-31"), interviews + 1, interviews)
class(shifted)   # "numeric": the Date class is gone
```

## 5. ifelse() versus dplyr::if_else()

`dplyr::if_else()` behaves like `ifelse()` but is strict about types and missing values, and it preserves attributes such as the Date class:

```r
if_else(interviews > as.Date("2026-10-31"), interviews + 1, interviews)
# "2026-10-15" "2026-11-06", still Date
```

The strictness shows up immediately on type mismatches and bare `NA`:

```r
ifelse(c(TRUE, FALSE), 1, "one")        # "1" "one": silent coercion
# if_else(c(TRUE, FALSE), 1, "one")     # error: the two outputs must share a type

ifelse(c(TRUE, FALSE), NA, "no")        # NA "no"
# if_else(c(TRUE, FALSE), NA, "no")     # error: NA has the wrong type
if_else(c(TRUE, FALSE), NA_character_, "no")   # NA "no"
```

The base function quietly converts 1 into the text `"1"`, which can corrupt a column far downstream. `if_else()` stops instead. Its one demand worth learning by heart: a missing value must be typed, so use `NA_character_`, `NA_real_`, or `NA_integer_` to match the other outputs. In this course, prefer `if_else()` whenever dplyr is loaded.

## 6. case_when(): many branches, first match wins

When there are more than two outcomes, `dplyr::case_when()` replaces a chain of `else if` blocks. Each branch is a two-sided formula: condition `~` result. Branches are evaluated in order, and the first `TRUE` wins. The idiomatic last branch is `TRUE ~ default`, which catches everything the earlier branches missed.

```r
score <- 74
case_when(
  score >= 80 ~ "distinction",
  score >= 65 ~ "credit",
  score >= 50 ~ "pass",
  TRUE ~ "fail"
)   # "credit"
```

Two behaviors matter in real data. First, vectorized input works as expected. Second, an `NA` condition does not match any comparison branch, but it is still caught by a later `TRUE` branch, which is rarely what you want:

```r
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
```

Put an `is.na()` branch first whenever missing values should remain visibly missing. dplyr 1.1 also offers an explicit `.default =` argument as a modern alternative to `TRUE ~`; both appear in real code, so read them as the same idea.

## 7. switch(): routing on one string

`switch()` maps one string to one value. It is the tool for fixed menus: a county name to a hub town, a code to a label. Matching is exact, branches are checked in order, and an unnamed final argument acts as the default.

```r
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
```

`switch()` is deliberately scalar: one string in, one value out. For a whole column of strings, use `case_when()`, which is exactly the vectorized counterpart.

## 8. Guarding logic: isTRUE(), &&, ||, and early returns

Conditions are often combinations, and R gives you two pairs of operators with different jobs. Inside `if()`, use the scalar short-circuit forms `&&` and `||`; inside `filter()` and `mutate()`, use the vectorized `&` and `|`. Since R 4.3, feeding a vector to `&&` or `||` is an error, so the choice is enforced for you.

```r
TRUE && FALSE    # FALSE
TRUE && NA       # NA: an NA is never skipped by &&
TRUE || NA       # TRUE: || short-circuits on the first TRUE
FALSE && NA      # FALSE: && short-circuits on the first FALSE
c(TRUE, FALSE) & c(TRUE, TRUE)   # TRUE FALSE: & compares element by element

isTRUE(NA)               # FALSE
isTRUE(c(TRUE, TRUE))    # FALSE: not a single TRUE
any(c(FALSE, TRUE, FALSE))   # TRUE
all(c(FALSE, TRUE, FALSE))   # FALSE
```

When a chain of checks grows, nested `if` blocks become hard to read. The cleaner pattern is the early return: test the exceptional cases first, leave immediately, and keep the happy path unindented. You will meet `function()` formally in Module 09, but the shape is worth seeing now:

```r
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
```

Compare that with the same logic written as one nested block: it works, but every case is buried one level deeper. Prefer early returns for checks, nesting only when the structure genuinely mirrors the problem.

## 9. Conditionals inside mutate(): the survey and gapminder

Conditionals earn their keep inside `dplyr::mutate()`, where they recode an entire column in one pass. The binti survey records whether each household received an early warning and whether it received anticipatory cash. Three meaningful statuses fall out of a `case_when()`:

```r
source(file.path("data", "gapminder", "load_data.R"))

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
```

The survey also demonstrates why missing values deserve respect. The form uses skip logic: the lead-time question is shown only to households that received an early warning, so `lead_time_hours` is blank exactly when `early_warning_received` is `"no"`. A blank here means "not asked". Replacing it with 0 would assert that a household had zero hours of warning, the strongest possible claim, when in truth the question never came:

```r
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
```

The same machinery sorts gapminder's 1,704 rows, covering 142 countries, into life expectancy bands:

```r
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
```

Because `case_when()` matches top-down, the band boundaries never overlap. Once you can recode a column like this, the natural next question is how to do similar work repeatedly across groups and files, which is where Module 08 begins.

## Key Takeaways

- `if()` needs a single, definite `TRUE` or `FALSE`; a vector condition errors in R 4.3 and later, and an `NA` condition errors always.
- `if` is an expression: `result <- if (cond) "a" else "b"` assigns a value, not just a side effect.
- `ifelse()` is vectorized but silently coerces types and strips attributes; `dplyr::if_else()` stops on type mismatches, requires typed `NA`s, and preserves classes such as Date.
- `case_when()` evaluates branches top-down, first `TRUE` wins, and `TRUE ~` catches everything left, including rows whose condition was `NA`; guard with an `is.na()` branch when missing must stay missing.
- `switch()` routes one string through a fixed menu and returns `NULL` when nothing matches; `case_when()` is its vectorized counterpart.
- Use `&&`/`||` in scalar conditions, `&`/`|` in vectorized ones, and `isTRUE()` to make fragile conditions safe.
- A blank from skip logic means "not asked": keep it `NA` rather than filling it with 0.

## Checklist before Module 08

- [ ] I can write an `if` / `else if` / `else` chain and predict which branch runs for any input.
- [ ] I have triggered the "condition has length > 1" error deliberately and know that `ifelse()` or `case_when()` is the fix.
- [ ] I can state two differences between `ifelse()` and `dplyr::if_else()` without looking them up.
- [ ] I built `warning_status` for the binti survey with `case_when()` and verified the skip logic keeps lead times blank.
- [ ] I added an `is.na()` branch in `case_when()` and saw the difference it makes.
- [ ] I can explain when `switch()` is appropriate and when the job calls for `case_when()`.

**Next:** Module 08 - Loops and iteration: for, while, apply family, where the same decision logic you just wrote gets applied repeatedly across groups, lists, and files.

## Free YouTube video and hands-on practice

Open the [free Module 07 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-07-conditionals). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
