# Module 08 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Numbered dashboards (Easy)

```r
counties <- c("Turkana", "Kilifi", "Garissa", "Samburu")
```

1. Write a `for` loop that prints "Preparing dashboard for X" for each county.
2. Rewrite the loop with `seq_along()` so the output reads "1. Turkana", "2. Kilifi", and so on.
3. Set `empty <- character(0)` and print both `1:length(empty)` and `seq_along(empty)`, then comment on which one keeps a loop from running on nothing.

## Exercise 2 - Pre-allocation (Easy)

1. Fill a pre-allocated `numeric(10)` with the squares of 1 to 10 using a `for` loop and `seq_len()`.
2. In the same loop, or a second one, fill a second vector with the cubes of 1 to 10.
3. Print both vectors, then comment in one sentence on why `results <- c(results, value)` inside a loop is slow.

## Exercise 3 - Savings on repeat (Medium)

1. Write a `while` loop with `balance <- 500`, a monthly deposit of 200, and a target of 2000. Print how many months it took and the final balance.
2. Rewrite the same task with `repeat` and `break`.
3. Start with `balance <- 2500` instead, run both loops again, and comment on what the counts and balances show when the target is already met.

## Exercise 4 - Margins on a matrix (Medium)

```r
savings <- matrix(
  c(120, 250, 90,
    200, 150, 110),
  nrow = 2, byrow = TRUE,
  dimnames = list(c("mombasa_team", "kisumu_team"),
                  c("jan", "feb", "mar"))
)
```

1. Use `apply()` to get each team's total (row sums).
2. Use `apply()` to get each month's average (column means).
3. Use `apply()` to get each month's best team deposit (column maxima).
4. In a comment, state what margin `1` and margin `2` mean.

## Exercise 5 - lapply and vapply (Medium)

```r
teams <- list(
  mombasa = c(120, 250, 90),
  kisumu = c(200, 150, 110),
  eldoret = c(80)
)
```

1. Compute each team's total with `lapply()` and note the returned class.
2. Compute the same with `vapply()` declaring `numeric(1)`, and note the class now.
3. Get each team's length with `vapply()` declaring `integer(1)`.
4. Predict what `vapply(teams, sum, integer(1))` does, run it, and comment on the error.

## Exercise 6 - tapply on gapminder (Medium)

1. Load the gapminder extract: `source(file.path("data", "gapminder", "load_data.R"))`.
2. Use `tapply()` to compute mean life expectancy by continent for 2007.
3. Use `tapply()` to compute the largest population by continent for 2007.
4. Use `tapply()` with `\(x) length(unique(x))` to count the countries represented per continent in 2007, and comment on how many the five counts sum to.

## Exercise 7 - The purrr pipeline (Hard)

1. Split the 2007 gapminder rows by continent with `split()`.
2. Use `map()` to build a one-row data frame per continent holding `continent`, `n_countries`, and `mean_life_exp`.
3. Bind the results with `list_rbind()` and arrange by descending `mean_life_exp`.
4. Wrap `sqrt()` with `possibly()` using `otherwise = NA_real_`, and test it on `16` and on `"16"`.
5. Wrap `sqrt()` with `safely()`, call it on `"abc"`, and print both the `$result` and `$error` components.
