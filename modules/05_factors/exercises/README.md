# Module 05 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Your first factor (Easy)

```r
visits <- c("Kilifi", "Turkana", "Kilifi", "Samburu")
```

1. Convert `visits` with `factor()` and print it.
2. Print `levels()` and `nlevels()`.
3. Print `as.integer()` and explain in a comment why the codes are not all 1.
4. Print `table(visits_factor)`.

## Exercise 2 - Levels, labels, and the NA trap (Easy)

1. Create `sev <- factor(c("low", "high", "medium"), levels = c("low", "medium", "high"))` and print `levels(sev)`.
2. Create the same values with `levels = c("L", "M", "H")` and `labels = c("Low", "Medium", "High")` from the raw vector `c("L", "H", "M")`, and print the result.
3. Run `factor("Nairobi", levels = c("Kilifi", "Turkana"))` and explain in a comment what happened and why the warning is useful.

## Exercise 3 - Reordering levels (Medium)

```r
hand_f <- factor(rep(c("Kilifi", "Turkana", "Samburu"), times = c(5, 3, 1)))
county_cash <- data.frame(
  county = factor(c("Kilifi", "Turkana", "Samburu")),
  cash = c(300, 100, 200)
)
```

1. Print `levels(hand_f)` and confirm the alphabetical default.
2. Print `levels(fct_infreq(hand_f))`.
3. Print `levels(fct_relevel(hand_f, "Samburu"))`.
4. Print `levels(fct_reorder(county_cash$county, county_cash$cash))` and state in a comment what ordered first and why.
5. Load the survey data (`readr::read_csv(file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))`), convert `county` with `factor()`, then print `levels(fct_infreq(binti$county))` and read the most common county off the console.

## Exercise 4 - Recoding levels (Medium)

1. Using `hand_f` from Exercise 3, rename `"Kilifi"` to `"Kilifi County"` with `fct_recode()` (remember: new on the left, old on the right) and print `table()` of the result.
2. After step 5 of Exercise 3, rename `"Tana River"` to `"Tana River Delta"` in `binti$county` and print `levels(binti$county)`.
3. Explain in a comment why the other four levels keep their names.

## Exercise 5 - Lump, drop, expand (Medium)

Continuing with `binti` from Exercise 3:

1. Print `levels(fct_lump_n(binti$county, n = 2))` and `table(fct_lump_n(binti$county, n = 2))`.
2. Print `levels(fct_lump_min(binti$county, min = 300))`.
3. Create `small <- factor(c("Kilifi", "Turkana"), levels = c("Kilifi", "Turkana", "Garissa", "Samburu"))`; print `nlevels(small)`.
4. Print `nlevels(fct_drop(small))`.
5. Print `nlevels(fct_expand(fct_drop(small), "Mombasa"))` and `levels(fct_expand(fct_drop(small), "Mombasa"))`.

## Exercise 6 - Missing becomes a level (Medium)

```r
county_na <- factor(c("Kilifi", NA, "Turkana", NA))
```

1. Print `is.na(county_na)` and `table(county_na)`, and note in a comment how many rows the table shows.
2. Create `county_fixed <- fct_na_value_to_level(county_na, "Unknown")` (requires forcats 1.0.0 or newer).
3. Print `table(county_fixed)` and `levels(county_fixed)`.
4. Print `sum(is.na(binti$county))` for the survey data to see how many households lack a county value.

## Exercise 7 - Ordered factors (Medium)

1. Create `severity <- factor(c("low", "high", "medium", "low"), levels = c("low", "medium", "high"), ordered = TRUE)` and print it.
2. Print `class(severity)`.
3. Print `severity[2] > severity[1]`.
4. Print `severity > "medium"` and check each element by hand.
5. Explain in a comment how this differs from comparing plain character strings.

## Exercise 8 - Plot and group (Hard)

Continuing with `binti` (county as a factor):

1. Draw `ggplot(binti, aes(x = county)) + geom_bar(fill = "steelblue") + labs(title = "Households surveyed, by county", x = NULL, y = "Households")` and note the order of the bars.
2. Draw the same chart with `fct_infreq(county)` on the x axis and compare the orders.
3. Build `summary_table <- binti |> group_by(county) |> summarise(rows = n(), mean_age = mean(respondent_age, na.rm = TRUE))` and print it.
4. Use `binti |> filter(county == "Turkana") |> nrow()` to count Turkana households.
5. In comments, explain why the grouped summary's row order matches Exercise 3's level order rather than the counts.
