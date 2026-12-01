# Module 03 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Build and repeat (Easy)

1. Create `survey_years <- seq(1952, 2007, by = 5)` and print it.
2. Print `length(survey_years)`.
3. Create `rep("KES", times = 3)` and `rep(1:3, each = 2)`.
4. Create `rep(c("bus", "matatu"), times = c(2, 3))`.
5. Print `seq_len(4)` and `seq_len(0)`.

## Exercise 2 - Indexing drill (Easy)

Using `prices <- c(650, 720, 690)`:

1. Print `prices[1]`.
2. Print `prices[-2]`.
3. Print `prices[c(3, 1)]`.
4. Print `prices[prices > 700]`.
5. Print the last element using `length()` instead of the number 3.
6. Print `prices[10]` and explain in a comment why it does not error.

## Exercise 3 - Names and coercion (Medium)

```r
sales <- c(120, 85, 60)
day_names <- c("Monday", "Tuesday", "Wednesday")
```

1. Name `sales` with `day_names` and print the vector.
2. Extract Tuesday's sales by name.
3. Extract Monday's and Wednesday's sales by name in one call.
4. Predict the class of `c(sales, "rest day")` in a comment, then check with `class()`.

## Exercise 4 - The recycling rule (Medium)

1. Predict the result of `c(100, 200, 300) + c(1, 2)` in a comment before running it.
2. Run it and confirm both the values and the warning.
3. Rewrite the call so the same intent (add one to each element in turn) runs without a warning.
4. Explain in a comment why `c(100, 200, 300) + 5` never warns.

## Exercise 5 - NA-aware summaries (Medium)

```r
temps <- c(29, 31, NA, 27, 25)
```

1. Print `mean(temps)` and explain the result in a comment.
2. Print `mean(temps, na.rm = TRUE)`.
3. Print `sum(temps, na.rm = TRUE)`.
4. Print `max(temps, na.rm = TRUE)` and `range(temps, na.rm = TRUE)`.
5. Use `which(is.na(temps))` to report where the missing value sits.

## Exercise 6 - Meet gapminder (Medium)

Run the loader from the course project root first:

```r
source(file.path("data", "gapminder", "load_data.R"))
```

1. Print `nrow(gapminder)` and `ncol(gapminder)`.
2. Print `names(gapminder)`.
3. Compute the number of distinct countries with `length(unique(gapminder$country))`.
4. Print `unique(gapminder$year)`.
5. Print `anyNA(gapminder)` and state in a comment what that means for `na.rm` in this dataset.

## Exercise 7 - Kenya only (Medium)

Continuing from Exercise 6:

1. Build `is_kenya <- gapminder$country == "Kenya"` and print `sum(is_kenya)`.
2. Create `kenya <- gapminder[is_kenya, ]` and print `nrow(kenya)`.
3. Print `kenya$year`.
4. Print `mean(kenya$lifeExp)` and read it off the console.
5. Print `tail(kenya$pop, 1)` for Kenya's 2007 population, and `tail(kenya$gdpPercap, 1)`.

## Exercise 8 - Three neighbours (Hard)

Continuing from Exercise 6:

1. Create `east_africa <- gapminder[gapminder$country %in% c("Kenya", "Uganda", "Tanzania"), ]` and print `nrow(east_africa)`.
2. Build three vectors with logical subsetting: `kenya_gdp <- east_africa$gdpPercap[east_africa$country == "Kenya"]`, and the same for Uganda and Tanzania.
3. Combine the three means into a named vector `means` (names `Kenya`, `Uganda`, `Tanzania`) and print it.
4. Print `sort(means)` to rank them from lowest to highest.
5. Use `names(means)[which.max(means)]` to name the country with the highest average gdpPercap.
6. Bonus: verify your means with `tapply(east_africa$gdpPercap, east_africa$country, mean)`.
