# Module 07 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Tier the households (Easy)

1. Set `household_size <- 9` and write an `if` / `else if` / `else` chain that assigns `tier` as `"small"` for 4 or fewer, `"medium"` for 5 to 7, and `"large"` otherwise. Print `tier`.
2. Re-run the same chain with `household_size <- 4` and then `household_size <- 7`, and confirm you get `"small"` and `"medium"`.
3. Set `cash_unknown <- NA` and write a one-line `if () ... else ...` guarded by `isTRUE()` that assigns `"needs review"` when the cash eligibility test cannot be evaluated.

## Exercise 2 - if as an expression (Easy)

1. Use the one-line form `result <- if (score >= 65) "credit" else "pass"` with `score <- 74`, and print `result`.
2. Re-run with `score <- 91` and `score <- 48`.
3. Assign a label with a braced `if` that also prints a message, and confirm the assignment still works.

## Exercise 3 - The vectorized trap (Medium)

1. Given the starter vector, run the comparison and note its type and length:

```r
cash <- c(7500, 1200, 5000)
```

2. Attempt `if (cash >= 5000) "eligible" else "review"`, read the error, and explain it in a comment.
3. Solve the same problem with `ifelse()` and with `dplyr::if_else()`, and confirm the two agree.
4. Given `interviews <- as.Date(c("2026-10-15", "2026-11-05"))`, shift every date after 2026-10-31 forward by one day twice: once with `ifelse()` and once with `if_else()`. Print the class of each result and comment on the difference.

## Exercise 4 - case_when on gapminder (Medium)

1. Load the course gapminder extract: `source(file.path("data", "gapminder", "load_data.R"))`.
2. Add a `life_exp_band` column with `case_when()`: under 50, 50 to 65, 65 to 75, and 75 and over, using `TRUE ~` as the final branch.
3. `count()` the bands and verify the counts sum to the number of rows in gapminder.
4. In a comment, explain what the `TRUE ~` branch guarantees and what would happen without it.

## Exercise 5 - Warning status and skip logic (Medium)

1. Load the survey and build `warning_status` with `case_when()`, exactly three real statuses (`"warned with cash"`, `"warned without cash"`, `"not warned"`) plus `TRUE ~ NA_character_`.
2. `count(warning_status)`.
3. Add `lead_time_clean` with `if_else()` so that only warned households keep a lead time, and verify with `filter()` plus `summarize()` that every not-warned row is still `NA`.
4. In comments, explain why a blank lead time must not be filled with 0.

## Exercise 6 - Routing with switch (Medium)

1. Write a `switch()` that maps `"Kilifi"` to its hub town and test it.
2. Test the same `switch()` with `"Wajir"`, first without and then with a default argument, and comment on the two results.
3. In one comment, state why `switch()` cannot recode a whole column and name the vectorized alternative.

## Exercise 7 - A transfer-band classifier (Hard)

1. Write a function `band <- function(cash_kes, warned)` using early returns: `NA` cash gives `NA_character_`, an unwarned household gives `"not eligible"`, cash under 5000 gives `"review"`, and everything else gives `"full transfer"`.
2. Test it on `cash_kes` values `NA`, `1200`, and `7500` with `warned` set to both `TRUE` and `FALSE`.
3. Vectorize over the survey: first create `cash_num <- as.numeric(gsub(",", "", as.character(cash_amount_kes), fixed = TRUE))` inside `mutate()`, then add `transfer_band` with `case_when()`, using an `is.na()` branch first so missing cash stays missing.
4. `count(transfer_band)` and comment on how the function and the `case_when()` encode the same rules.
