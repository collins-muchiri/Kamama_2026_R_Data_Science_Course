# Portfolio Project 2 - Climate Change Impact Assessment
# Step 3: county choropleths, drought series and computed key findings.
# Run after 02_analysis.R, from the project root. Every finding printed here
# is computed from the tidy tables, never hard-coded.

library(dplyr)
library(stringr)
library(ggplot2)
library(sf)

dir.create("outputs", showWarnings = FALSE)

fig_caption <- paste(
  "Data: ERA5 reanalysis via Open-Meteo (CC BY 4.0), 1980-2024;",
  "county boundaries: HDX COD-AB (CC BY-IGO)."
)

counties <- st_read(
  "data/raw/ken_admin_boundaries/ken_admin1.geojson", quiet = TRUE
) |>
  transmute(county = adm1_name, geometry)

trends     <- read.csv("data/tidy/county_rainfall_trends.csv")
drought    <- read.csv("data/tidy/county_drought_metrics.csv")
period_cmp <- read.csv("data/tidy/county_baseline_vs_recent.csv")
spi_monthly <- read.csv("data/tidy/spi12_monthly.csv") |>
  mutate(month = as.Date(month))

# ---- Figure 1: rainfall trend -----------------------------------------------
map_trend <- counties |> left_join(trends, by = "county")

p1 <- ggplot(map_trend) +
  geom_sf(aes(fill = trend_rho), color = "white", linewidth = 0.15) +
  scale_fill_viridis_c(
    name = "Spearman rho\n(annual rainfall,\n1980-2024)",
    na.value = "grey88"
  ) +
  theme_minimal(base_size = 11) +
  labs(
    title = "Long-term rainfall trend by Kenyan county",
    subtitle = paste(
      "Rank correlation between year and annual precipitation;",
      "years with fewer than 360 observed days excluded"
    ),
    caption = fig_caption
  )
ggsave("outputs/fig1_rainfall_trend_map.png", p1, width = 9, height = 8, dpi = 300)

# ---- Figure 2: drought frequency --------------------------------------------
map_drought <- counties |> left_join(drought, by = "county")

p2 <- ggplot(map_drought) +
  geom_sf(aes(fill = pct_moderate_drought), color = "white", linewidth = 0.15) +
  scale_fill_viridis_c(
    name = "% months in\nmoderate drought\n(SPI-12 <= -1)",
    na.value = "grey88"
  ) +
  theme_minimal(base_size = 11) +
  labs(
    title = "Drought frequency by Kenyan county",
    subtitle = "Share of scored months with 12-month SPI at or below -1, 1981-2024",
    caption = fig_caption
  )
ggsave("outputs/fig2_drought_frequency_map.png", p2, width = 9, height = 8, dpi = 300)

# ---- Figure 3: baseline vs recent change ------------------------------------
map_change <- counties |> left_join(period_cmp, by = "county")

p3 <- ggplot(map_change) +
  geom_sf(aes(fill = pct_change), color = "white", linewidth = 0.15) +
  scale_fill_viridis_c(
    name = "% change in\nmean annual rainfall\n(2015-2024 vs 1980-1999)",
    na.value = "grey88"
  ) +
  theme_minimal(base_size = 11) +
  labs(
    title = "Recent decade vs baseline rainfall",
    subtitle = "Percent change in mean annual precipitation, 2015-2024 against 1980-1999",
    caption = fig_caption
  )
ggsave("outputs/fig3_baseline_vs_recent_map.png", p3, width = 9, height = 8, dpi = 300)

# ---- Figure 4: rolling 12-month rainfall, ASAL vs highland ------------------
selected <- c("Turkana", "Marsabit", "Garissa", "Kitui", "Makueni", "Nyeri", "Kiambu")
series <- spi_monthly |>
  filter(county %in% selected, !is.na(precip_12m))

p4 <- ggplot(series, aes(x = month, y = precip_12m)) +
  geom_line(linewidth = 0.6, color = "#2a7f62") +
  facet_wrap(~county, scales = "free_y") +
  theme_minimal(base_size = 10) +
  labs(
    title = "Twelve-month rolling rainfall, ASAL vs highland counties",
    subtitle = "Each panel is one county; y-axis scales differ by county",
    x = NULL, y = "Rainfall over trailing 12 months (mm)",
    caption = fig_caption
  )
ggsave("outputs/fig4_rolling12_selected_counties.png", p4, width = 10, height = 6, dpi = 300)

# ---- computed key findings ---------------------------------------------------
sig <- trends |> filter(!is.na(trend_p_value))

key_findings <- bind_rows(
  sig |> arrange(trend_rho) |> slice_head(n = 5) |>
    transmute(
      metric = "strongest drying trend (lowest Spearman rho)",
      entity = county,
      value = trend_rho,
      detail = sprintf("p = %.4f", trend_p_value)
    ),
  sig |> arrange(desc(trend_rho)) |> slice_head(n = 5) |>
    transmute(
      metric = "strongest wetting trend (highest Spearman rho)",
      entity = county,
      value = trend_rho,
      detail = sprintf("p = %.4f", trend_p_value)
    ),
  drought |> slice_head(n = 5) |>
    transmute(
      metric = "most drought-prone (% months SPI-12 <= -1)",
      entity = county,
      value = pct_moderate_drought,
      detail = sprintf("%d severe months", n_severe_drought_months)
    ),
  period_cmp |> arrange(pct_change) |> slice_head(n = 5) |>
    transmute(
      metric = "largest decline vs baseline (%)",
      entity = county,
      value = pct_change,
      detail = sprintf("%.0f mm -> %.0f mm", baseline, recent)
    )
)

write.csv(key_findings, "outputs/key_findings.csv", row.names = FALSE)
message("Figures written to outputs/; key findings computed from the tidy tables.")
print(key_findings)
