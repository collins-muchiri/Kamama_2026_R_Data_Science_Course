# Portfolio Project 2 - Climate Impact Assessment
# Step 3: county choropleths and computed climate findings. Run after 02_analysis.R.

library(dplyr)
library(ggplot2)
library(sf)

dir.create("outputs", showWarnings = FALSE)
fig_caption <- paste(
  "ERA5 reanalysis via Open-Meteo (CC BY 4.0), 1980-2025;",
  "county boundaries: HDX COD-AB (CC BY-IGO).",
  "Centroid values are grid-point estimates, not county-wide observations."
)
counties <- st_read("data/raw/ken_admin_boundaries/ken_admin1.geojson", quiet = TRUE) |>
  transmute(county = adm1_name, geometry)

rainfall_trends <- read.csv("data/tidy/county_rainfall_trends.csv")
drought <- read.csv("data/tidy/county_drought_metrics.csv")
rainfall_period <- read.csv("data/tidy/county_baseline_vs_recent.csv")
spi_monthly <- read.csv("data/tidy/spi12_monthly.csv") |> mutate(month = as.Date(month))
temperature_trends <- read.csv("data/tidy/county_temperature_trends.csv")
hot_day_trends <- read.csv("data/tidy/county_hot_day_trends.csv")

map_rainfall <- counties |> left_join(rainfall_trends, by = "county")
p1 <- ggplot(map_rainfall) +
  geom_sf(aes(fill = trend_rho), color = "white", linewidth = 0.15) +
  scale_fill_viridis_c(name = "Spearman rho\n(annual rainfall)", na.value = "grey88") +
  theme_minimal(base_size = 11) +
  labs(title = "Long-term rainfall trend by Kenyan county",
       subtitle = "Annual precipitation, 1980-2025; incomplete county-years excluded",
       caption = fig_caption)
ggsave("outputs/fig1_rainfall_trend_map.png", p1, width = 9, height = 8, dpi = 300)

map_drought <- counties |> left_join(drought, by = "county")
p2 <- ggplot(map_drought) +
  geom_sf(aes(fill = pct_moderate_drought), color = "white", linewidth = 0.15) +
  scale_fill_viridis_c(name = "% valid months\nwith SPI-12 <= -1", na.value = "grey88") +
  theme_minimal(base_size = 11) +
  labs(title = "Moderate-or-worse drought frequency by county",
       subtitle = "Share of valid SPI-12 months; missing calendar windows are not bridged",
       caption = fig_caption)
ggsave("outputs/fig2_drought_frequency_map.png", p2, width = 9, height = 8, dpi = 300)

map_change <- counties |> left_join(rainfall_period, by = "county")
p3 <- ggplot(map_change) +
  geom_sf(aes(fill = pct_change), color = "white", linewidth = 0.15) +
  scale_fill_viridis_c(name = "% change\nin mean annual rainfall", na.value = "grey88") +
  theme_minimal(base_size = 11) +
  labs(title = "Recent rainfall versus the climate reference period",
       subtitle = "2016-2025 compared with 1981-2010; complete annual totals only",
       caption = fig_caption)
ggsave("outputs/fig3_baseline_vs_recent_map.png", p3, width = 9, height = 8, dpi = 300)

selected <- c("Turkana", "Marsabit", "Garissa", "Kitui", "Makueni", "Nyeri", "Kiambu")
series <- spi_monthly |> filter(county %in% selected, !is.na(precip_12m))
p4 <- ggplot(series, aes(x = month, y = precip_12m)) +
  geom_line(linewidth = 0.55, colour = "#2a7f62") +
  facet_wrap(~county, scales = "free_y") +
  theme_minimal(base_size = 10) +
  labs(title = "Twelve-month rolling rainfall: selected ASAL and highland counties",
       subtitle = "Any missing calendar month invalidates each 12-month window that includes it",
       x = NULL, y = "Trailing 12-month precipitation (mm)", caption = fig_caption)
ggsave("outputs/fig4_rolling12_selected_counties.png", p4, width = 10, height = 6, dpi = 300)

map_temp <- counties |> left_join(temperature_trends, by = "county")
p5 <- ggplot(map_temp) +
  geom_sf(aes(fill = trend_rho), color = "white", linewidth = 0.15) +
  scale_fill_viridis_c(name = "Spearman rho\n(annual mean temperature)", na.value = "grey88") +
  theme_minimal(base_size = 11) +
  labs(title = "Annual mean temperature trend by county",
       subtitle = "ERA5 2 m daily mean temperature, 1980-2025",
       caption = fig_caption)
ggsave("outputs/fig5_temperature_trend_map.png", p5, width = 9, height = 8, dpi = 300)

map_hot <- counties |> left_join(hot_day_trends, by = "county")
p6 <- ggplot(map_hot) +
  geom_sf(aes(fill = mean_hot_day_pct_2016_2025), color = "white", linewidth = 0.15) +
  scale_fill_viridis_c(name = "% days above\nmonth-specific q90", na.value = "grey88") +
  theme_minimal(base_size = 11) +
  labs(title = "Recent hot-day frequency relative to the 1981-2010 reference",
       subtitle = "2016-2025 mean share of days above each county/month maximum-temperature q90",
       caption = fig_caption)
ggsave("outputs/fig6_recent_hot_day_frequency_map.png", p6, width = 9, height = 8, dpi = 300)

findings <- bind_rows(
  rainfall_trends |> filter(!is.na(trend_rho)) |> arrange(trend_rho) |> slice_head(n = 5) |>
    transmute(metric = "lowest rainfall trend rho", entity = county, value = trend_rho,
              detail = sprintf("p = %.4g", trend_p_value)),
  temperature_trends |> filter(!is.na(trend_rho)) |> arrange(desc(trend_rho)) |> slice_head(n = 5) |>
    transmute(metric = "highest temperature trend rho", entity = county, value = trend_rho,
              detail = sprintf("p = %.4g", trend_p_value)),
  hot_day_trends |> arrange(desc(mean_hot_day_pct_2016_2025)) |> slice_head(n = 5) |>
    transmute(metric = "highest recent hot-day frequency percent", entity = county,
              value = mean_hot_day_pct_2016_2025, detail = "2016-2025 mean; q90 baseline 1981-2010"),
  drought |> arrange(desc(pct_moderate_drought)) |> slice_head(n = 5) |>
    transmute(metric = "highest moderate drought share percent", entity = county,
              value = pct_moderate_drought, detail = sprintf("%d valid SPI-12 months", months_scored)),
  rainfall_period |> arrange(pct_change) |> slice_head(n = 5) |>
    transmute(metric = "largest rainfall decline versus reference percent", entity = county,
              value = pct_change, detail = "2016-2025 versus 1981-2010")
)
write.csv(findings, "outputs/key_findings.csv", row.names = FALSE)
message("Six climate figures and computed key findings written to outputs/.")
print(findings)
