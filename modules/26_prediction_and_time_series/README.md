# Module 26 - Prediction and time series basics

**Estimated time:** 3-6 hours
**Prerequisites:** Module 25 (Clustering)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain why time-ordered data demands temporal train/test splits and why shuffling rows would leak the future into the past.
2. Build and inspect time series objects with `ts()`, `frequency`, and `start`, using the built-in `nottem` dataset of 240 monthly mean temperatures for Nottingham, 1920-1939.
3. Visualize trend and seasonality with `plot()`, `cycle()`, and month-wise boxplots.
4. Smooth a series with `stats::filter(x, rep(1/12, 12), sides = 1)` and explain exactly which values are missing and why.
5. Decompose a series into trend, seasonal, and residual components with `decompose()` and interpret each part.
6. Build naive and seasonal-naive baseline forecasts and score them with hand-rolled MAE and RMSE functions on a temporal split (train 1920-1936, test 1937-1939).
7. Fit an exponential smoothing model with `HoltWinters()`, forecast 12 months ahead with prediction intervals, and extrapolate a regression trend with honest caveats about stationarity, seasonality, and overconfidence.

## 1. What makes time series prediction different

Modules 21 and 25 treated rows as independent snapshots: regression predicted across countries, clustering grouped them. A time series breaks that assumption in the most interesting way possible. Observations arrive in order, neighbors are related, and the calendar repeats itself. Three consequences drive everything in this module. First, order carries information, so you may never shuffle rows when splitting: the past must train and the future must test. Second, a forecast is only honest if it is built from information available before the period it predicts. Third, seasonality repeats on a calendar rhythm, and a forecast that copies the rhythm beats one that ignores it.

We work with two datasets. `nottem` ships with base R: 240 monthly mean temperatures (in degrees Fahrenheit) recorded at Nottingham from 1920 to 1939. The gapminder panel you met in Module 21 contributes a country-level trend to forecast.

```r
# install.packages("ggplot2")     # run once, first time only
library(ggplot2)
# install.packages("dplyr")       # run once, first time only
library(dplyr)

data(nottem)    # ships with base R; nothing to install
```

## 2. Time series objects: ts() and nottem

A `ts` object is a numeric vector plus a time index: where the series starts, where it ends, and how many observations make up one period. That index is what lets R align series, slice by date, and repeat calculations by season.

```r
data(nottem)
class(nottem)       # "ts": a vector with a time index attached
length(nottem)      # 240 monthly values: 20 years x 12 months
tsp(nottem)         # 1920.000 1939.917 12: start, end, frequency
time(nottem)[1:3]   # 1920.000 1920.083 1920.167: month fractions

window(nottem, start = c(1935, 1), end = c(1935, 3))
#> the values for January to March 1935 alone

nottem_manual <- ts(as.numeric(nottem),
                    start = c(1920, 1),
                    frequency = 12)
all.equal(nottem_manual, nottem)   # TRUE
```

`start = c(1920, 1)` reads "year 1920, month 1" and `frequency = 12` means twelve observations per year. A yearly series uses `frequency = 1`; quarterly data uses 4. `window()` slices a series by date, which is exactly how you will build train/test splits later in this module.

## 3. Seeing the seasonal pattern

Always look before you forecast. Nottingham's temperatures repeat the same wave twenty times: warm months in the middle of each year, cool months at the ends. A `cycle()` call converts the time index into the month-in-year, which makes month-wise summaries easy.

```r
plot(nottem,
     main = "Monthly mean temperature, Nottingham 1920-1939",
     ylab = "Temperature (degrees Fahrenheit)")

boxplot(nottem ~ cycle(nottem),
        names = month.abb,     # "Jan" to "Dec", built into R
        xlab = "Month",
        ylab = "Temperature (degrees Fahrenheit)",
        main = "The seasonal pattern, month by month")

cycle(nottem)[1:13]   # 1 2 3 ... 12 1: the month-in-year index
```

The boxes rise to a mid-year peak and fall to a winter trough, and the shape is stable across all 20 years. That stability is the reason simple seasonal forecasts work at all.

## 4. Moving averages with stats::filter()

A moving average replaces each value with the weighted average of a window of neighbors. With `sides = 1` the window looks backward only, which is what a real-time forecaster is allowed to do; `rep(1/12, 12)` gives each of the last 12 months an equal twelfth of the weight.

```r
temp_ma <- stats::filter(nottem, rep(1/12, 12), sides = 1)

head(temp_ma, 13)
#> the first 11 entries are NA: a 12-term causal average needs
#> 12 observations, so December 1920 is the first defined value

plot(nottem, col = "grey60",
     main = "Raw series (grey) and 12-month moving average (black)")
lines(temp_ma, lwd = 2)
```

The black line strips out the annual wave and traces the slower multi-year movement underneath. Count the missing values: a 12-term backward average cannot exist before the twelfth observation, hence exactly 11 leading NA values.

## 5. Decomposition with decompose()

`decompose()` splits a series into three additive parts: a smooth trend, a repeating seasonal component, and whatever is left over.

```r
temp_decomp <- decompose(nottem)    # additive by default

names(temp_decomp)      # "x" "seasonal" "trend" "random" "figure" "type"
head(temp_decomp$trend, 7)
#> 6 NA values, then the first defined trend at July 1920

sum(temp_decomp$figure)
#> 0, up to floating-point noise: the 12 monthly effects balance
#> out over a full year

plot(temp_decomp)
#> four stacked panels: raw series, trend, seasonal, random
```

The trend is a centered 12-month average, so it cannot be computed for the first and last 6 months of the data. The seasonal component is the same 12 monthly adjustments repeated every year, scaled to sum to zero. The random part is what neither trend nor seasonality explains; if it still shows structure, the decomposition has more to learn.

## 6. Baseline forecasts: naive and seasonal-naive

Every forecast needs a rival before it can impress. The naive forecast repeats the most recent value as a flat line. The seasonal-naive forecast repeats the last full season, which for monthly data means last year's months, reused. Both are two-line functions, and on strongly seasonal data the seasonal-naive version is embarrassingly hard to beat.

```r
naive_forecast <- function(y, horizon) {
  rep(as.numeric(y)[length(y)], times = horizon)
}

seasonal_naive_forecast <- function(y, horizon, frequency) {
  last_season <- as.numeric(tail(y, frequency))
  rep(last_season, times = ceiling(horizon / frequency))[seq_len(horizon)]
}

naive_forecast(nottem, 12)
#> 12 copies of the December 1939 value: a flat line for 1940

seasonal_naive_forecast(nottem, 12, frequency = 12)
#> the 12 monthly values of 1939, reused as the 1940 forecast
```

## 7. A temporal train/test split with MAE and RMSE

Here is the discipline that separates forecasting from curve-fitting: freeze the training window, forecast the years that follow, and score only those. We train on 1920-1936 (17 years, 204 months) and test on 1937-1939 (3 years, 36 months). The two error metrics are worth writing by hand once so that you own them.

```r
train_temp <- window(nottem, start = c(1920, 1), end = c(1936, 12))
test_temp  <- window(nottem, start = c(1937, 1), end = c(1939, 12))

length(train_temp)   # 204 = 17 years x 12 months
length(test_temp)    # 36  = 3 years x 12 months

mae <- function(actual, predicted) {
  mean(abs(actual - predicted))
}
rmse <- function(actual, predicted) {
  sqrt(mean((actual - predicted)^2))
}

fc_naive  <- naive_forecast(train_temp, 36)
fc_snaive <- seasonal_naive_forecast(train_temp, 36, frequency = 12)

mae(test_temp, fc_naive)
rmse(test_temp, fc_naive)
mae(test_temp, fc_snaive)
rmse(test_temp, fc_snaive)
#> four numbers, all in degrees Fahrenheit; for this strongly
#> seasonal series the seasonal-naive errors are far smaller
#> than the naive ones
```

Run the comparison and the conclusion is immediate: a flat line misses every seasonal swing, while repeating last year's months rides the wave. RMSE is never smaller than MAE, because squaring punishes the largest misses hardest.

## 8. Exponential smoothing with HoltWinters()

`HoltWinters()` learns three things from the training window: how quickly the level adapts (`alpha`), whether there is a trend (`beta`), and how the seasons behave (`gamma`). With monthly data it fits an additive seasonal model by default, and `predict()` extends it forward with an interval.

```r
hw_fit <- HoltWinters(train_temp)
names(hw_fit$coefficients)
#> "alpha" "beta" "gamma", then the seasonal states a1 to a12
#> and the trend state b

plot(hw_fit)
#> the observed line plus a fitted line that tracks it closely

hw_pred <- predict(hw_fit, n.ahead = 12, prediction.interval = TRUE)
hw_pred
#> 12 monthly forecasts for 1937 with lower and upper bounds
#> (columns fit, lwr, upr; the default interval level is 0.80)
```

Score the 12-month-ahead point forecasts against the true 1937 values, and check how often the interval contained the truth:

```r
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
#> the share of true 1937 months inside the 80% interval

ggplot(hw_df, aes(month)) +
  geom_ribbon(aes(ymin = lwr, ymax = upr), alpha = 0.2) +
  geom_line(aes(y = fit), linewidth = 1) +
  geom_point(aes(y = actual)) +
  labs(x = "Month of 1937", y = "Temperature (degrees Fahrenheit)",
       title = "Holt-Winters 12-month forecast with 80% interval")
```

## 9. Forecasting a country trend: Kenya's life expectancy

Time series ideas apply beyond monthly temperatures. The gapminder panel gives every country 12 observations, one every five years from 1952 to 2007. A linear trend on Kenya's series is simple, transparent, and exactly the kind of model whose limits you must state out loud.

```r
source(file.path("data", "gapminder", "load_data.R"))

gapminder
#> 1704 rows x 6 columns: country, continent, year, lifeExp,
#> pop, gdpPercap; 142 countries across 5 continents; years
#> 1952-2007 in steps of 5; no missing values

kenya <- gapminder |> filter(country == "Kenya")
nrow(kenya)    # 12 rows: one observation every 5 years, 1952-2007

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
```

An honest forecast paragraph writes the caveats next to the numbers. This model assumes the 1952-2007 average yearly gain continues unchanged for two more decades, and that assumption is fragile: epidemics, conflicts, and economic shocks all bend human trends. Gapminder itself supplies the cautionary tale, Rwanda's 1992 life expectancy of 23.6, far below anything a pre-1992 trend line would have predicted. Three more habits keep forecasting honest. Check stationarity: a forecast is safest when the series hovers around a stable mean, and if the mean itself drifts you must model the drift and say so. Respect seasonality: never forecast monthly data with a flat line, as the two baselines in section 7 demonstrated. Distrust overconfidence: prediction intervals quantify sampling noise, not regime change, so report them and still hedge in words.

## Key Takeaways

- Time series rows are ordered and dependent: split train/test in time order, never at random, and never let the model see the future it is scoring.
- `ts()` attaches a time index (start, end, frequency); `window()` slices by date; `nottem` is 240 monthly temperatures spanning 1920 to 1939.
- Moving averages and `decompose()` separate trend, seasonality, and noise; for monthly data the centered trend leaves 6 NA values at each end.
- Judge every forecast against cheap baselines, the naive flat line and the seasonal-naive repeat, scored with hand-rolled MAE and RMSE.
- `HoltWinters()` learns level, trend, and seasonality and forecasts with prediction intervals; the 12-month-ahead default interval level is 0.80.
- Extrapolation needs explicit caveats: trends break, and Rwanda's 1992 life expectancy of 23.6 is the standing reminder.

## Checklist before Module 27

- [ ] I can build a `ts()` object with `start` and `frequency` and slice it with `window()`.
- [ ] I can explain why the 12-month causal moving average starts with 11 NA values and why `decompose()`'s trend has 6 NAs at each end.
- [ ] I built naive and seasonal-naive forecasts and scored them with my own `mae()` and `rmse()` on the 1920-1936 / 1937-1939 split.
- [ ] I fitted `HoltWinters()` on the training years and produced a 12-month forecast with an 80% prediction interval.
- [ ] I projected Kenya's life expectancy to 2027 and wrote at least one honest caveat sentence about extrapolation.
- [ ] I ran the exercises and checked my answers against the solutions.

**Next:** Module 27 - Model evaluation and validation, where cross-validation replaces a single held-out stretch with a far steadier measure of model skill.

## Free YouTube video and hands-on practice

Open the [free Module 26 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-26-prediction-and-time-series). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
