# Module 26 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(ggplot2)
library(dplyr)

data(nottem)

source(file.path("data", "gapminder", "load_data.R"))
kenya <- gapminder |> filter(country == "Kenya") |> arrange(year)
```

## Exercise 1 - Build and slice a ts object (Easy)

1. Print `tsp(nottem)`, `frequency(nottem)`, and `time(nottem)[1:3]`, and add a comment for each explaining what it reports.
2. Build `temp_1925 <- ts(as.numeric(window(nottem, start = c(1925, 1), end = c(1925, 12))), start = c(1925, 1), frequency = 12)` and verify with `all.equal()` that it matches the window it was built from.
3. Extract the June to August 1939 temperatures with `window()`.

## Exercise 2 - The seasonal fingerprint (Easy)

1. Draw `boxplot(nottem ~ cycle(nottem), names = month.abb)` with axis labels and a title.
2. Compute the monthly means with `tapply(nottem, cycle(nottem), mean)` and round them to one decimal.
3. Add a comment: which months are warmest and coolest, and what would the boxplot look like for a series with no seasonality?

## Exercise 3 - Two moving averages (Medium)

1. Compute `ma6` with `stats::filter(nottem, rep(1/6, 6), sides = 1)` and `ma12` with `rep(1/12, 12)`.
2. Count the NA values in each with `sum(is.na())` and explain both counts in a comment.
3. Plot the raw series in grey and add both averages with `lines(..., lwd = 2)`; in a comment, say which average tracks the underlying movement more smoothly and what the shorter window buys you.

## Exercise 4 - Decompose a shorter window (Medium)

1. Build `d30 <- decompose(window(nottem, end = c(1930, 12)))`.
2. Print `sum(is.na(d30$trend))` and explain the exact count in a comment.
3. Print `sum(d30$figure)` and `sd(d30$random, na.rm = TRUE)` and write one sentence on what each number describes.

## Exercise 5 - A temporal split for Kenya (Medium)

1. Split `kenya` into `kenya_train` (rows with `year <= 1997`) and `kenya_test` (rows with `year >= 2002`) and print `nrow()` for each.
2. Hand-roll `mae()` and `rmse()` exactly as in the lesson.
3. Forecast both test years with the naive rule (repeat the 1997 value) and score both metrics.
4. Fit `lm(lifeExp ~ year, data = kenya_train)`, predict the test years with `predict()`, and score again; add a comment on which forecast wins and on what is statistically dangerous about a 2-row test set.

## Exercise 6 - The forecast horse race (Hard)

1. Rebuild `train_temp` (1920-1936) and `test_temp` (1937-1939) from the lesson.
2. Fit `HoltWinters(train_temp)`, predict `n.ahead = 36` with intervals, and score the point forecasts against `test_temp` with `mae()` and `rmse()`.
3. Score the seasonal-naive forecast and the mean-of-training baseline (`mae(test_temp, mean(train_temp))`) on the same test years.
4. Rank all four forecasts in a comment, then build a data frame with columns `month`, `fit`, `lwr`, `upr`, and `actual` (the true test values) and plot the 36-month Holt-Winters forecast with `geom_ribbon()` and `geom_line(linewidth = 1)`.
