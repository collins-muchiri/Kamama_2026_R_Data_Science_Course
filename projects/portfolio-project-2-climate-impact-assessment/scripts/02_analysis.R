# Portfolio Project 2 - Climate Change Impact Assessment
# Step 2: monthly aggregation, SPI-12 drought index, county trend tests,
# drought frequency and baseline-vs-recent comparison. Run after
# 01_fetch_data.R, from the project root.

library(dplyr)
library(tidyr)
library(lubridate)
library(zoo)

precip_raw <- read.csv(
  "data/tidy/daily-precipitation-county-centroids_open-meteo-era5_2024.csv"
) |>
  mutate(date = as.Date(date))

# ---- monthly totals, with a completeness guard ------------------------------
# A month only enters the SPI chain when at least 80% of its days were
# observed, so partial months cannot distort the rolling sums.
monthly_ok <- precip_raw |>
  mutate(month = floor_date(date, "month")) |>
  group_by(county, adm1_pcode, month) |>
  summarise(
    precip_mm = sum(precip_mm, na.rm = TRUE),
    days_observed = n(),
    .groups = "drop"
  ) |>
  filter(days_observed >= 0.8 * as.numeric(days_in_month(month)))

# ---- SPI-12: zero-inflated gamma, method of moments, per end-month ----------
# For each county and each end-month (Jan..Dec) the distribution of 12-month
# rolling sums is fitted independently; zeros get the standard mixed CDF
# H(x) = q + (1 - q) * pgamma(x). Groups that are too short or nearly all
# zero return NA, never a fake index.
spi_gamma <- function(x) {
  n     <- sum(!is.na(x))
  n_pos <- sum(x > 0, na.rm = TRUE)
  if (n < 20 || n_pos < 5) return(rep(NA_real_, length(x)))
  q   <- mean(x == 0, na.rm = TRUE)
  pos <- x[x > 0]
  v   <- var(pos)
  if (is.na(v) || v <= 0) return(rep(NA_real_, length(x)))
  shape <- (mean(pos)^2) / v
  scale <- v / mean(pos)
  p <- pgamma(pos, shape = shape, scale = scale)
  h <- ifelse(x == 0, q, q + (1 - q) * p)
  h <- pmin(pmax(h, 1e-9), 1 - 1e-9)
  qnorm(h)
}

spi_monthly <- monthly_ok |>
  select(county, month, precip_mm) |>
  arrange(county, month) |>
  group_by(county) |>
  mutate(precip_12m = zoo::rollsumr(precip_mm, k = 12, fill = NA)) |>
  ungroup() |>
  mutate(end_month = month(month)) |>
  group_by(county, end_month) |>
  mutate(spi12 = spi_gamma(precip_12m)) |>
  ungroup()

# ---- county trend tests on complete years -----------------------------------
rank_trend <- function(yr, val) {
  if (length(yr) < 10 || length(unique(yr)) < 2) {
    return(c(rho = NA_real_, p = NA_real_))
  }
  ct <- suppressWarnings(cor.test(yr, val, method = "spearman", exact = FALSE))
  c(rho = unname(ct$estimate), p = ct$p.value)
}

annual <- precip_raw |>
  mutate(year = year(date)) |>
  group_by(county, year) |>
  summarise(
    annual_mm = sum(precip_mm, na.rm = TRUE),
    days = n(),
    .groups = "drop"
  ) |>
  filter(days >= 360)

trends <- annual |>
  group_by(county) |>
  summarise(
    years_observed = n(),
    mean_annual_mm = round(mean(annual_mm), 0),
    trend_rho = rank_trend(year, annual_mm)[["rho"]],
    trend_p_value = round(rank_trend(year, annual_mm)[["p"]], 4),
    .groups = "drop"
  ) |>
  arrange(trend_rho)

# ---- drought frequency -------------------------------------------------------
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

# ---- baseline vs recent decade ----------------------------------------------
period_cmp <- annual |>
  mutate(period = case_when(
    year <= 1999 ~ "baseline",
    year >= 2015 ~ "recent",
    TRUE ~ NA_character_
  )) |>
  filter(!is.na(period)) |>
  group_by(county, period) |>
  summarise(mean_annual_mm = mean(annual_mm), .groups = "drop") |>
  pivot_wider(names_from = period, values_from = mean_annual_mm) |>
  mutate(pct_change = if_else(
    baseline > 0,
    round((recent / baseline - 1) * 100, 1),
    NA_real_
  )) |>
  arrange(pct_change)

# ---- write tidy outputs ------------------------------------------------------
write.csv(trends, "data/tidy/county_rainfall_trends.csv", row.names = FALSE)
write.csv(drought_metrics, "data/tidy/county_drought_metrics.csv", row.names = FALSE)
write.csv(period_cmp, "data/tidy/county_baseline_vs_recent.csv", row.names = FALSE)
write.csv(spi_monthly, "data/tidy/spi12_monthly.csv", row.names = FALSE)

message("Analysis tables written to data/tidy/.")
print(trends |> slice_head(n = 8))
print(drought_metrics |> slice_head(n = 8))
