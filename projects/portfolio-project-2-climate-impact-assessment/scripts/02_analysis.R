# Portfolio Project 2 - Climate Impact Assessment
# Calendar-aware monthly precipitation, SPI-12, rainfall and temperature trends.
# Run after 01_fetch_data.R from this project root.

library(dplyr)
library(tidyr)
library(lubridate)
library(zoo)

climate_raw <- read.csv(
  "data/tidy/daily-climate-county-centroids_open-meteo-era5_1980-2025.csv"
) |>
  mutate(date = as.Date(date))

# Monthly precipitation: keep incomplete months visible; never drop a missing
# month before applying the rolling 12-calendar-month calculation.
monthly_raw <- climate_raw |>
  mutate(month = floor_date(date, "month")) |>
  group_by(county, adm1_pcode, month) |>
  summarise(
    days_expected = days_in_month(first(month)),
    days_returned = n_distinct(date),
    valid_precip_days = sum(!is.na(precip_mm)),
    precip_sum_valid = sum(precip_mm, na.rm = TRUE),
    .groups = "drop"
  )

all_months <- seq.Date(as.Date("1980-01-01"), as.Date("2025-12-01"), by = "month")
monthly_complete <- monthly_raw |>
  group_by(county, adm1_pcode) |>
  complete(month = all_months) |>
  ungroup() |>
  mutate(
    days_expected = coalesce(days_expected, days_in_month(month)),
    days_returned = coalesce(days_returned, 0L),
    valid_precip_days = coalesce(valid_precip_days, 0L),
    precip_mm = if_else(
      valid_precip_days >= ceiling(0.98 * days_expected),
      precip_sum_valid, NA_real_
    )
  ) |>
  arrange(county, month)

spi_gamma <- function(x) {
  out <- rep(NA_real_, length(x))
  valid <- !is.na(x)
  x_valid <- x[valid]
  n_positive <- sum(x_valid > 0)
  if (length(x_valid) < 20 || n_positive < 5) return(out)

  q_zero <- mean(x_valid == 0)
  positive <- x_valid[x_valid > 0]
  variance_positive <- var(positive)
  if (!is.finite(variance_positive) || variance_positive <= 0) return(out)

  shape <- mean(positive)^2 / variance_positive
  scale <- variance_positive / mean(positive)
  cdf <- rep(q_zero, length(x_valid))
  positive_idx <- x_valid > 0
  cdf[positive_idx] <- q_zero +
    (1 - q_zero) * pgamma(x_valid[positive_idx], shape = shape, scale = scale)
  out[valid] <- qnorm(pmin(pmax(cdf, 1e-9), 1 - 1e-9))
  out
}

spi_monthly <- monthly_complete |>
  select(county, adm1_pcode, month, precip_mm) |>
  group_by(county) |>
  arrange(month, .by_group = TRUE) |>
  mutate(precip_12m = zoo::rollsumr(precip_mm, k = 12, fill = NA_real_)) |>
  ungroup() |>
  mutate(end_month = month(month)) |>
  group_by(county, end_month) |>
  mutate(spi12 = spi_gamma(precip_12m)) |>
  ungroup()

# Fixed monthly q90 thresholds from the 1981-2010 temperature reference period.
temp_thresholds <- climate_raw |>
  mutate(year = year(date), month_num = month(date)) |>
  filter(between(year, 1981, 2010), !is.na(temp_max_c)) |>
  group_by(county, month_num) |>
  summarise(
    temp_max_q90_c = as.numeric(quantile(temp_max_c, 0.90, na.rm = TRUE, type = 8)),
    baseline_days = n(), .groups = "drop"
  )

daily_heat <- climate_raw |>
  mutate(year = year(date), month_num = month(date)) |>
  left_join(temp_thresholds, by = c("county", "month_num")) |>
  mutate(
    hot_observed = !is.na(temp_max_c) & !is.na(temp_max_q90_c),
    hot_day = hot_observed & temp_max_c > temp_max_q90_c
  )

annual <- daily_heat |>
  group_by(county, year) |>
  summarise(
    days_expected = if_else(leap_year(first(date)), 366L, 365L),
    days_present = n_distinct(date),
    precip_valid_days = sum(!is.na(precip_mm)),
    annual_mm = if_else(
      precip_valid_days >= ceiling(0.98 * days_expected),
      sum(precip_mm, na.rm = TRUE), NA_real_
    ),
    temp_valid_days = sum(!is.na(temp_mean_c)),
    mean_temp_c = if_else(
      temp_valid_days >= ceiling(0.98 * days_expected),
      mean(temp_mean_c, na.rm = TRUE), NA_real_
    ),
    hot_observed_days = sum(hot_observed),
    hot_days = sum(hot_day),
    hot_day_pct = if_else(
      hot_observed_days >= ceiling(0.98 * days_expected),
      100 * hot_days / hot_observed_days, NA_real_
    ),
    .groups = "drop"
  )

rank_trend <- function(year, value) {
  keep <- is.finite(year) & is.finite(value)
  year <- year[keep]
  value <- value[keep]
  if (length(year) < 10 || length(unique(year)) < 2) {
    return(c(rho = NA_real_, p = NA_real_))
  }
  test <- suppressWarnings(cor.test(year, value, method = "spearman", exact = FALSE))
  c(rho = unname(test$estimate), p = test$p.value)
}

rainfall_trends <- annual |>
  filter(!is.na(annual_mm)) |>
  group_by(county) |>
  summarise(
    years_observed = n(),
    mean_annual_mm = round(mean(annual_mm), 1),
    trend_rho = rank_trend(year, annual_mm)[["rho"]],
    trend_p_value = rank_trend(year, annual_mm)[["p"]],
    .groups = "drop"
  ) |>
  arrange(trend_rho)

drought_metrics <- spi_monthly |>
  filter(!is.na(spi12)) |>
  group_by(county) |>
  summarise(
    months_scored = n(),
    pct_moderate_drought = round(mean(spi12 <= -1) * 100, 1),
    n_severe_drought_months = sum(spi12 <= -2),
    .groups = "drop"
  ) |>
  arrange(desc(pct_moderate_drought))

rainfall_period <- annual |>
  mutate(period = case_when(
    between(year, 1981, 2010) ~ "baseline_1981_2010",
    between(year, 2016, 2025) ~ "recent_2016_2025",
    TRUE ~ NA_character_
  )) |>
  filter(!is.na(period), !is.na(annual_mm)) |>
  group_by(county, period) |>
  summarise(n_years = n(), mean_annual_mm = mean(annual_mm), .groups = "drop") |>
  pivot_wider(names_from = period, values_from = c(n_years, mean_annual_mm)) |>
  mutate(pct_change = if_else(
    mean_annual_mm_baseline_1981_2010 > 0,
    100 * (mean_annual_mm_recent_2016_2025 / mean_annual_mm_baseline_1981_2010 - 1),
    NA_real_
  )) |>
  arrange(pct_change)

temperature_trends <- annual |>
  filter(!is.na(mean_temp_c)) |>
  group_by(county) |>
  summarise(
    years_observed = n(),
    baseline_mean_temp_c = mean(mean_temp_c[between(year, 1981, 2010)], na.rm = TRUE),
    recent_mean_temp_c = mean(mean_temp_c[between(year, 2016, 2025)], na.rm = TRUE),
    change_mean_temp_c = recent_mean_temp_c - baseline_mean_temp_c,
    trend_rho = rank_trend(year, mean_temp_c)[["rho"]],
    trend_p_value = rank_trend(year, mean_temp_c)[["p"]],
    .groups = "drop"
  ) |>
  arrange(desc(trend_rho))

hot_day_trends <- annual |>
  filter(!is.na(hot_day_pct)) |>
  group_by(county) |>
  summarise(
    years_observed = n(),
    mean_hot_day_pct_2016_2025 = mean(hot_day_pct[between(year, 2016, 2025)], na.rm = TRUE),
    trend_rho = rank_trend(year, hot_day_pct)[["rho"]],
    trend_p_value = rank_trend(year, hot_day_pct)[["p"]],
    .groups = "drop"
  ) |>
  arrange(desc(mean_hot_day_pct_2016_2025))

write.csv(annual, "data/tidy/county_annual_climate.csv", row.names = FALSE)
write.csv(rainfall_trends, "data/tidy/county_rainfall_trends.csv", row.names = FALSE)
write.csv(drought_metrics, "data/tidy/county_drought_metrics.csv", row.names = FALSE)
write.csv(rainfall_period, "data/tidy/county_baseline_vs_recent.csv", row.names = FALSE)
write.csv(spi_monthly, "data/tidy/spi12_monthly.csv", row.names = FALSE)
write.csv(temperature_trends, "data/tidy/county_temperature_trends.csv", row.names = FALSE)
write.csv(hot_day_trends, "data/tidy/county_hot_day_trends.csv", row.names = FALSE)
message("Calendar-aware drought, rainfall, temperature and heat-indicator outputs written.")
