# ============================================================
# Module 26 - Prediction and time series basics
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("ggplot2")     # run once, first time only
library(ggplot2)
# install.packages("dplyr")       # run once, first time only
library(dplyr)

# ---- 1. What makes time series prediction different --------

# Regression and clustering (Modules 21 and 25) treated rows as
# independent snapshots. A time series is different in three
# ways that change how you must build and judge a forecast:
#
# 1. Order carries information: yesterday helps predict today,
#    so you may never shuffle rows when splitting the data.
# 2. "New data" only counts if it comes later in time: train on
#    the past, test on what actually happened afterwards.
# 3. Seasonality repeats on a calendar rhythm, and a forecast
#    that ignores the rhythm loses to one that copies it.
#
# This module uses two datasets: nottem, a real built-in series
# of 240 monthly mean temperatures for Nottingham covering
# 1920-1939, and the gapminder panel you met in Module 21.

# ---- 2. Time series objects: ts() and nottem ---------------

data(nottem)
class(nottem)       # "ts": a vector with a time index attached
length(nottem)      # 240 monthly values: 20 years x 12 months
tsp(nottem)         # 1920.000 1939.917 12: start, end, frequency
time(nottem)[1:3]   # 1920.000 1920.083 1920.167: month fractions

head(nottem, 4)
#> the January to April 1920 temperatures

window(nottem, start = c(1935, 1), end = c(1935, 3))
#> just the values for January to March 1935

# ts() builds the same structure from raw values. Rebuild nottem
# from its own numbers to see every argument at work:
nottem_manual <- ts(as.numeric(nottem),
                    start = c(1920, 1),
                    frequency = 12)
all.equal(nottem_manual, nottem)   # TRUE

# start = c(1920, 1) reads "year 1920, month 1". frequency = 12
# means twelve observations per year. A yearly series would use
# frequency = 1; quarterly data would use 4.

# ---- 3. Seeing the seasonal pattern ------------------------

plot(nottem,
     main = "Monthly mean temperature, Nottingham 1920-1939",
     ylab = "Temperature (degrees Fahrenheit)")
# a repeating wave: warm mid-year months, cool months at each
# end of the calendar year, twenty times in a row

boxplot(nottem ~ cycle(nottem),
        names = month.abb,        # "Jan" to "Dec", built into R
        xlab = "Month",
        ylab = "Temperature (degrees Fahrenheit)",
        main = "The seasonal pattern, month by month")
#> 12 boxes; the mid-year boxes sit high, the January and
#> December boxes sit low, and the shape is stable across
#> the 20 years

cycle(nottem)[1:13]   # 1 2 3 ... 12 1: the month-in-year index

# ---- 4. Moving averages with stats::filter() ---------------

# A moving average replaces each value with the average of a
# window of neighbors. With sides = 1 the window looks backward
# only, which is what a real-time forecast is allowed to do.
# rep(1/12, 12) gives each of the last 12 months an equal weight.

temp_ma <- stats::filter(nottem, rep(1/12, 12), sides = 1)

head(temp_ma, 13)
#> the first 11 entries are NA: a 12-term causal average needs
#> 12 observations, so December 1920 is the first defined value

plot(nottem, col = "grey60",
     main = "Raw series (grey) and 12-month moving average (black)")
lines(temp_ma, lwd = 2)
#> the black line strips out the annual wave and traces the
#> slower multi-year movement underneath

# ---- 5. Decomposition with decompose() ---------------------

temp_decomp <- decompose(nottem)    # additive model by default

names(temp_decomp)    # "x" "seasonal" "trend" "random" "figure" "type"
temp_decomp$type      # "additive"

head(temp_decomp$trend, 7)
#> the first 6 entries are NA: the centered 12-month average
#> needs 6 months on each side, so July 1920 is the first
#> defined trend value

temp_decomp$seasonal[1:12]
#> 12 monthly effects that repeat every year

sum(temp_decomp$figure)
#> 0, up to floating-point noise: the monthly effects balance
#> out over a full year

plot(temp_decomp)
#> four stacked panels: the raw series, the smooth trend, the
#> repeating seasonal effect, and the leftover noise

# Reading the parts:
# - trend:    the slow multi-year movement (a smoothed average)
# - seasonal: the same 12 monthly adjustments, year after year
# - random:   whatever trend and seasonality cannot explain

# ---- 6. Baseline forecasts: naive and seasonal-naive -------

# Every forecast needs a rival before it can impress. These two
# baselines cost nothing and are surprisingly hard to beat on
# strongly seasonal data.

# Naive: the future is a flat line at the most recent value.
naive_forecast <- function(y, horizon) {
  rep(as.numeric(y)[length(y)], times = horizon)
}

# Seasonal-naive: the future repeats the last full season.
seasonal_naive_forecast <- function(y, horizon, frequency) {
  last_season <- as.numeric(tail(y, frequency))
  rep(last_season, times = ceiling(horizon / frequency))[seq_len(horizon)]
}

naive_forecast(nottem, 12)
#> 12 copies of the December 1939 value: a flat line for 1940

seasonal_naive_forecast(nottem, 12, frequency = 12)
#> the 12 monthly values of 1939, reused as the 1940 forecast

# ---- 7. A temporal train/test split with MAE and RMSE ------

# Train on 1920-1936 (17 years = 204 months) and test on what
# came later, 1937-1939 (3 years = 36 months). The split
# respects time order; nothing from the test years touches the
# forecasts.

train_temp <- window(nottem, start = c(1920, 1), end = c(1936, 12))
test_temp  <- window(nottem, start = c(1937, 1), end = c(1939, 12))

length(train_temp)   # 204 = 17 years x 12 months
length(test_temp)    # 36  = 3 years x 12 months

# Two hand-rolled error metrics, in the units of the data
# (degrees Fahrenheit). Lower is better for both.
mae <- function(actual, predicted) {
  mean(abs(actual - predicted))
}
rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

fc_naive  <- naive_forecast(train_temp, 36)
fc_snaive <- seasonal_naive_forecast(train_temp, 36, frequency = 12)

mae(test_temp, fc_naive)
#> the naive MAE (computed)
rmse(test_temp, fc_naive)
#> never smaller than the MAE: squaring punishes big misses

mae(test_temp, fc_snaive)
rmse(test_temp, fc_snaive)
#> compare the four numbers: for a strongly seasonal series
#> like this one, repeating last year's months wins by a wide
#> margin over a flat line

plot(window(nottem, start = c(1935, 1)),
     main = "Forecasts for 1937-1939, fitted on 1920-1936 only",
     ylab = "Temperature (degrees Fahrenheit)")
lines(ts(fc_naive,  start = c(1937, 1), frequency = 12), col = "red",  lwd = 2)
lines(ts(fc_snaive, start = c(1937, 1), frequency = 12), col = "blue", lwd = 2)
legend("topleft", legend = c("naive", "seasonal-naive"),
       col = c("red", "blue"), lwd = 2)
#> the red flat line misses every seasonal swing; the blue line
#> rides the wave

# ---- 8. Exponential smoothing with HoltWinters() -----------

# HoltWinters() learns three things from the training data: a
# level (alpha), a trend (beta), and a seasonal pattern (gamma).
# With monthly data it fits an additive seasonal model by
# default.

hw_fit <- HoltWinters(train_temp)
names(hw_fit$coefficients)
#> "alpha" "beta" "gamma", then the seasonal states a1 to a12
#> and the trend state b

plot(hw_fit)
#> the observed line plus a fitted line that tracks it closely

hw_pred <- predict(hw_fit, n.ahead = 12, prediction.interval = TRUE)
hw_pred
#> 12 monthly forecasts for 1937, each with a lower and upper
#> bound (columns fit, lwr, upr). The default interval level
#> is 0.80.

# Score the 12-month-ahead point forecasts against the true
# 1937 values, and check interval coverage:
hw_df <- data.frame(
  month  = seq(as.Date("1937-01-01"), by = "month", length.out = 12),
  fit    = as.numeric(hw_pred[, "fit"]),
  lwr    = as.numeric(hw_pred[, "lwr"]),
  upr    = as.numeric(hw_pred[, "upr"]),
  actual = as.numeric(window(test_temp, end = c(1937, 12)))
)

mae(hw_df$actual, hw_df$fit)
rmse(hw_df$actual, hw_df$fit)
#> compare with the baselines from section 7 (computed)

mean(hw_df$actual >= hw_df$lwr & hw_df$actual <= hw_df$upr)
#> the share of true 1937 months that fell inside the interval

ggplot(hw_df, aes(month)) +
  geom_ribbon(aes(ymin = lwr, ymax = upr), alpha = 0.2) +
  geom_line(aes(y = fit), linewidth = 1) +
  geom_point(aes(y = actual)) +
  labs(x = "Month of 1937", y = "Temperature (degrees Fahrenheit)",
       title = "Holt-Winters 12-month forecast with 80% interval")
#> the forecast line inside its shaded interval, with the true
#> 1937 values as points

# ---- 9. Forecasting a country trend: Kenya's life expectancy

source(file.path("data", "gapminder", "load_data.R"))

gapminder
#> 1704 rows x 6 columns: country, continent, year, lifeExp,
#> pop, gdpPercap; 142 countries across 5 continents; years
#> 1952-2007 in steps of 5; no missing values

kenya <- gapminder |> filter(country == "Kenya")
nrow(kenya)    # 12 rows: one observation every 5 years, 1952-2007
kenya |> select(year, lifeExp)

# A linear trend on 12 points is simple, transparent, and
# exactly the kind of model whose limits you must state.
kenya_fit <- lm(lifeExp ~ year, data = kenya)
coef(kenya_fit)
#> intercept and slope; the slope is the average yearly change
#> in life expectancy over 1952-2007 (computed)

future_years <- data.frame(year = seq(2012, 2027, by = 5))

predict(kenya_fit, newdata = future_years, interval = "prediction")
#> projections with fit, lwr and upr columns; note how the
#> bounds widen as the years move away from the data

future_years$pred <- as.numeric(predict(kenya_fit, newdata = future_years))
future_years
#> four projected rows: 2012, 2017, 2022 and 2027 (computed)

ggplot() +
  geom_point(data = kenya, aes(year, lifeExp)) +
  geom_line(data = kenya, aes(year, lifeExp)) +
  geom_line(data = future_years, aes(year, pred),
            linetype = "dashed", linewidth = 1) +
  labs(x = "Year", y = "Life expectancy",
       title = "Kenya: observed to 2007, linear projection to 2027")

# Honest extrapolation caveats, in plain language:
#
# 1. The model assumes the 1952-2007 average yearly gain
#    continues unchanged for 20 more years. Epidemics,
#    conflicts, and economic shocks all break that assumption.
# 2. gapminder itself supplies the cautionary tale: Rwanda's
#    1992 life expectancy of 23.6 sits far below anything a
#    pre-1992 trend line would have predicted.
# 3. Stationarity matters: a forecast is safest when the series
#    hovers around a stable mean. If the mean itself drifts,
#    model the drift and say so.
# 4. Seasonality matters: never forecast monthly data with a
#    flat line (compare the two baselines in section 7).
# 5. Beware overconfidence: prediction intervals quantify
#    sampling noise, not regime change. Report them, and still
#    hedge in words.

# Done. Tick Module 26 in PROGRESS.md and move to the exercises.
