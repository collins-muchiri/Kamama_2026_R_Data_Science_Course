# Portfolio Project 1 - Urban Traffic Analysis
# Step 3: figures and computed key findings. Run after 02_clean_analyse.R,
# from the project root. Every finding printed here is computed from the
# tidy tables, never hard-coded.

library(dplyr)
library(stringr)
library(ggplot2)
library(sf)

dir.create("outputs", showWarnings = FALSE)

fig_caption <- paste(
  "Sources: HDX Kenya Road Accidents database (CC BY);",
  "HDX COD-AB county boundaries (CC BY-IGO);",
  "HDX COD-PS 2019 census population (CC BY-IGO)."
)

# ---- Figure 1: county casualty density choropleth --------------------------
counties <- st_read(
  "data/raw/ken_admin_boundaries/ken_admin1.geojson", quiet = TRUE
) |>
  transmute(adm1_name = str_to_title(adm1_name), geometry) |>
  left_join(
    read.csv("data/tidy/county_casualty_stats.csv"),
    by = c("adm1_name" = "county_std")
  )

p1 <- ggplot(counties) +
  geom_sf(aes(fill = casualties_per_100k), color = "white", linewidth = 0.15) +
  scale_fill_viridis_c(
    name = "Casualties per\n100,000 residents\n(2016-2017)",
    na.value = "grey88"
  ) +
  theme_minimal(base_size = 11) +
  labs(
    title = "Road-crash casualties across Kenyan counties",
    subtitle = paste(
      "Victim records from the national open crash database,",
      "normalised by 2019 census population"
    ),
    caption = fig_caption
  )
ggsave("outputs/fig1_county_casualty_density.png", p1,
       width = 9, height = 8, dpi = 300)

# ---- Figure 2: top high-casualty roads -------------------------------------
top_roads <- read.csv("data/tidy/top_roads_national.csv") |>
  mutate(road_std = stats::reorder(road_std, casualties))

p2 <- ggplot(top_roads, aes(x = casualties, y = road_std)) +
  geom_col(fill = "#2a7f62") +
  labs(
    title = "Top 15 roads by casualty records",
    subtitle = "National crash database, 2016-2017 victim records",
    x = "Casualty records", y = NULL,
    caption = fig_caption
  ) +
  theme_minimal(base_size = 11)
ggsave("outputs/fig2_top_roads.png", p2, width = 8, height = 6, dpi = 300)

# ---- Figure 3: hour-of-day x road-user profile -----------------------------
hour_victim <- read.csv("data/tidy/casualties_hour_by_victim.csv") |>
  mutate(victim_std = stats::reorder(victim_std, casualties, FUN = sum))

p3 <- ggplot(hour_victim, aes(x = hour_of_day, y = casualties, color = victim_std)) +
  geom_line(linewidth = 0.9) +
  scale_x_continuous(breaks = seq(0, 23, 3)) +
  scale_color_viridis_d(name = "Road-user role") +
  labs(
    title = "When casualties happen: hour of day by road-user role",
    subtitle = "Roles with fewer than 20 records excluded",
    x = "Hour of day (24h)", y = "Casualty records",
    caption = fig_caption
  ) +
  theme_minimal(base_size = 11)
ggsave("outputs/fig3_hour_by_victim.png", p3, width = 9, height = 5.5, dpi = 300)

# ---- Figure 4: Nairobi network profile -------------------------------------
network_km <- read.csv("data/tidy/nairobi_network_length_by_class.csv") |>
  mutate(highway = stats::reorder(highway, total_km))

p4 <- ggplot(network_km, aes(x = total_km, y = highway)) +
  geom_col(fill = "#7a5230") +
  labs(
    title = "Nairobi road network extracted from OpenStreetMap",
    subtitle = "Total length (km) by road class; OSM extract, ODbL",
    x = "Length (km)", y = NULL,
    caption = "Source: OpenStreetMap via osmdata/Overpass (ODbL)."
  ) +
  theme_minimal(base_size = 11)
ggsave("outputs/fig4_nairobi_network_profile.png", p4,
       width = 8, height = 6, dpi = 300)

# ---- computed key findings --------------------------------------------------
county_stats <- read.csv("data/tidy/county_casualty_stats.csv")

key_findings <- bind_rows(
  county_stats |>
    filter(!is.na(casualties_per_100k)) |>
    arrange(desc(casualties_per_100k)) |>
    slice_head(n = 5) |>
    transmute(
      metric = "highest casualty rate (per 100k residents)",
      entity = county_std,
      value = casualties_per_100k
    ),
  county_stats |>
    arrange(desc(casualties)) |>
    slice_head(n = 5) |>
    transmute(
      metric = "most casualty records (count)",
      entity = county_std,
      value = as.numeric(casualties)
    ),
  read.csv("data/tidy/top_roads_national.csv") |>
    slice_head(n = 5) |>
    transmute(
      metric = "most casualty records on one road",
      entity = road_std,
      value = as.numeric(casualties)
    )
)

write.csv(key_findings, "outputs/key_findings.csv", row.names = FALSE)
message("Figures written to outputs/; key findings computed from the tidy tables.")
print(key_findings)
