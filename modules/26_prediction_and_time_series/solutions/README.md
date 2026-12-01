# Module 26 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1

```r
data(nottem)

tsp(nottem)          # 1920.000 1939.917 12: start, end, frequency
frequency(nottem)    # 12 observations per year
time(nottem)[1:3]    # 1920.000 1920.083 1920.167

temp_1925 <- ts(as.numeric(window(nottem, start = c(1925, 1), end = c(1925, 12))),
                start = c(1925, 1), frequency = 12)

all.equal(temp_1925,
          window(nottem, start = c(1925, 1), end = c(1925, 12)))
#> TRUE

window(nottem, start = c(1939, 6), end = c(1939, 8))
```

The `ts()` constructor and `window()` are inverses here: one builds a time index, the other slices by it. Rebuilding a slice confirms you understand both arguments.

## Exercise 2

```r
boxplot(nottem ~ cycle(nottem),
        names = month.abb,
        xlab = "Month",
        ylab = "Temperature (degrees Fahrenheit)",
        main = "Monthly temperatures, Nottingham 1920-1939")

monthly_means <- tapply(nottem, cycle(nottem), mean)
round(monthly_means, 1)
```

The mid-year boxes sit high and the winter boxes sit low; a season-free series would show twelve boxes at roughly the same height with no calendar rhythm.

## Exercise 3

```r
ma6  <- stats::filter(nottem, rep(1/6, 6),   sides = 1)
ma12 <- stats::filter(nottem, rep(1/12, 12), sides = 1)

sum(is.na(ma6))     # 5: a 6-term average needs 6 observations
sum(is.na(ma12))    # 11: a 12-term average needs 12 observations

plot(nottem, col = "grey70",
     main = "Raw series with 6- and 12-month moving averages")
lines(ma6,  lwd = 2, col = "steelblue")
lines(ma12, lwd = 2)
```

A backward filter of length k leaves exactly k-1 leading NA values, because the average is undefined until the window fills. The 12-month line is smoother but slower to react; the 6-month line responds faster at the cost of choppier output.

## Exercise 4

```r
d30 <- decompose(window(nottem, end = c(1930, 12)))

sum(is.na(d30$trend))    # 12: 6 months at each end of the window

sum(d30$figure)          # 0, up to floating-point noise
sd(d30$random, na.rm = TRUE)
```

The centered trend needs 6 months on each side, so the window loses exactly 12 trend values. The figure sums to zero by construction, meaning the seasonal effects cancel over a full year, and the random standard deviation summarizes the typical size of what trend and seasonality cannot explain.

## Exercise 5

```r
kenya_train <- kenya |> filter(year <= 1997)
kenya_test  <- kenya |> filter(year >= 2002)

nrow(kenya_train)    # 10 rows: 1952 to 1997 in steps of 5
nrow(kenya_test)     # 2 rows: 2002 and 2007

mae  <- function(actual, predicted) mean(abs(actual - predicted))
rmse <- function(actual, predicted) sqrt(mean((actual - predicted)^2))

fc_naive <- rep(as.numeric(tail(kenya_train$lifeExp, 1)),
                times = nrow(kenya_test))
mae(kenya_test$lifeExp, fc_naive)
rmse(kenya_test$lifeExp, fc_naive)

kenya_fit <- lm(lifeExp ~ year, data = kenya_train)
fc_lm <- as.numeric(predict(kenya_fit,
                            newdata = data.frame(year = kenya_test$year)))
mae(kenya_test$lifeExp, fc_lm)
rmse(kenya_test$lifeExp, fc_lm)
```

The linear trend generally wins here, but with only two test rows each metric is a two-number average: one lucky or unlucky year can flip the ranking, so read the scores as a demonstration of the split discipline rather than as strong evidence.

## Exercise 6

```r
train_temp <- window(nottem, start = c(1920, 1), end = c(1936, 12))
test_temp  <- window(nottem, start = c(1937, 1), end = c(1939, 12))

mae  <- function(actual, predicted) mean(abs(actual - predicted))
rmse <- function(actual, predicted) sqrt(mean((actual - predicted)^2))

hw_fit <- HoltWinters(train_temp)
hw36   <- predict(hw_fit, n.ahead = 36, prediction.interval = TRUE)

mae(test_temp, hw36[, "fit"])
rmse(test_temp, hw36[, "fit"])

fc_snaive <- rep(as.numeric(tail(train_temp, 12)), times = 3)
mae(test_temp, fc_snaive)
rmse(test_temp, fc_snaive)

mae(test_temp, mean(train_temp))
rmse(test_temp, mean(train_temp))

race_df <- data.frame(
  month  = seq(as.Date("1937-01-01"), by = "month", length.out = 36),
  fit    = as.numeric(hw36[, "fit"]),
  lwr    = as.numeric(hw36[, "lwr"]),
  upr    = as.numeric(hw36[, "upr"]),
  actual = as.numeric(test_temp)
)

ggplot(race_df, aes(month)) +
  geom_ribbon(aes(ymin = lwr, ymax = upr), alpha = 0.2) +
  geom_line(aes(y = fit), linewidth = 1, colour = "steelblue") +
  geom_line(aes(y = actual), linewidth = 1) +
  labs(x = "Month", y = "Temperature (degrees Fahrenheit)",
       title = "Holt-Winters 36-month forecast versus reality")
```

The seasonal-naive and Holt-Winters forecasts track the wave and sit far ahead of the two flat baselines; watch whether the Holt-Winters errors grow with the horizon, which is the expected cost of forecasting further from the training window.

## Where to go next

Tick Module 26 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 27.
