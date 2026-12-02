# Portfolio Project 1 - Urban Traffic Analysis
# Step 2: clean both crash sheets, derive a crash typology from the free-text
# descriptions, join casualties to counties and census population, and build
# every table the report uses. Run after 01_fetch_data.R, from the root.

library(readxl)
library(dplyr)
library(tidyr)
library(stringr)
library(lubridate)
library(sf)

# ---- helpers ---------------------------------------------------------------
squash_names <- function(df) {
  nm <- str_to_lower(names(df))
  nm <- str_replace_all(nm, "[^a-z0-9]+", "_")
  nm <- str_replace_all(nm, "^_+|_+$", "")
  setNames(df, nm)
}

# The date column mixes real Excel dates and text; parse both safely.
parse_crash_date <- function(x) {
  if (inherits(x, "POSIXct") || inherits(x, "Date")) return(as.Date(x))
  s <- as.character(x)
  dplyr::coalesce(
    suppressWarnings(lubridate::dmy(s)),
    suppressWarnings(lubridate::mdy(s))
  )
}

# Cause codes ship as bare integers with no legend, so the typology is
# derived from the free-text accident description. Keyword rules are ordered
# by precedence; unclassified text stays visible rather than silently merged.
classify_crash <- function(text) {
  t <- str_to_upper(str_replace_na(text, ""))
  case_when(
    str_detect(t, "HEAD[- ]?ON")                             ~ "Head-on collision",
    str_detect(t, "KNOCKED?( DOWN| BY)|RAN OVER|PEDESTRIAN")  ~ "Pedestrian struck",
    str_detect(t, "LOS[TES]+ CONTROL")                        ~ "Loss of control",
    str_detect(t, "OVERTURN|ROLLED|TIPPED")                   ~ "Overturn / rollover",
    str_detect(t, "REAR")                                     ~ "Rear-end collision",
    str_detect(t, "SIDE[- ]?SWIPE|SIDE[- ]?IMPACT|OBLIQUE")   ~ "Side / oblique impact",
    str_detect(t, "FELL|FALL")                                ~ "Fell from vehicle",
    str_detect(t, "HIT |KNOCK")                               ~ "Struck fixed / other object",
    TRUE                                                      ~ "Other / unclassified"
  )
}

# ---- load and standardise the two sheets -----------------------------------
crash_cols <- c(
  "time_24_hours", "county", "road", "place", "brief_accident_details",
  "gender", "age", "victim", "date_dd_mm_yyyy"
)

sheet_2016 <- read_excel("data/raw/kenya-accidents-database.xlsx", sheet = "2016")
sheet_2017 <- read_excel("data/raw/kenya-accidents-database.xlsx", sheet = "2017")

tidy_sheet <- function(sheet_df) {
  sheet_df |>
    squash_names() |>
    select(any_of(crash_cols)) |>
    mutate(across(where(is.character), str_trim))
}

casualties <- bind_rows(
  tidy_sheet(sheet_2016) |> mutate(source_year = 2016L),
  tidy_sheet(sheet_2017) |> mutate(source_year = 2017L)
)

casualties <- casualties |>
  mutate(
    county_std  = str_to_title(coalesce(county, "")),
    road_std    = str_to_upper(coalesce(road, "")),
    place_std   = str_to_title(coalesce(place, "")),
    victim_std  = str_to_upper(coalesce(victim, "")),
    age_num     = suppressWarnings(as.numeric(age)),
    hour_of_day = suppressWarnings(
      as.integer(floor(as.numeric(time_24_hours) / 100))
    ),
    crash_date  = parse_crash_date(date_dd_mm_yyyy),
    crash_type  = classify_crash(brief_accident_details)
  ) |>
  mutate(hour_of_day = if_else(between(hour_of_day, 0, 23), hour_of_day, NA_integer_))

message(sprintf(
  "Casualty records: %d (2016: %d, 2017: %d); dates parsed: %d of %d",
  nrow(casualties),
  sum(casualties$source_year == 2016L),
  sum(casualties$source_year == 2017L),
  sum(!is.na(casualties$crash_date)), nrow(casualties)
))

# ---- county joins: casualties x population x boundaries --------------------
county_pop <- read.csv("data/raw/ken_admpop_adm1_2019.csv", check.names = FALSE) |>
  transmute(
    adm1_name  = str_to_title(str_trim(ADM1_NAME)),
    adm1_pcode = ADM1_PCODE,
    population = as.numeric(T_TL)
  ) |>
  filter(population > 0, adm1_name != "") |>
  distinct(adm1_name, .keep_all = TRUE)

counties <- st_read(
  "data/raw/ken_admin_boundaries/ken_admin1.geojson", quiet = TRUE
) |>
  transmute(
    adm1_name = str_to_title(str_trim(adm1_name)),
    adm1_pcode,
    area_sqkm,
    geometry
  )

county_stats <- casualties |>
  filter(county_std != "") |>
  count(county_std, name = "casualties") |>
  left_join(county_pop, by = c("county_std" = "adm1_name")) |>
  left_join(st_drop_geometry(counties), by = c("county_std" = "adm1_name"))

unmatched <- county_stats |> filter(is.na(population))
if (nrow(unmatched) > 0) {
  message(
    "Crash counties with no boundary/population match (left out of rates): ",
    paste(unmatched$county_std, collapse = ", ")
  )
}

county_stats <- county_stats |>
  mutate(casualties_per_100k = round(casualties / population * 1e5, 1))

# ---- national tables -------------------------------------------------------
top_roads <- casualties |>
  filter(road_std != "") |>
  count(road_std, name = "casualties") |>
  arrange(desc(casualties)) |>
  slice_head(n = 15)

victim_levels <- casualties |>
  filter(victim_std != "") |>
  count(victim_std, name = "n") |>
  filter(n >= 20) |>
  pull(victim_std)

hour_victim <- casualties |>
  filter(!is.na(hour_of_day), victim_std %in% victim_levels) |>
  count(hour_of_day, victim_std, name = "casualties") |>
  complete(
    hour_of_day = 0:23,
    victim_std  = victim_levels,
    fill = list(casualties = 0)
  )

type_by_year <- casualties |>
  count(source_year, crash_type, name = "casualties") |>
  pivot_wider(
    names_from = source_year,
    values_from = casualties,
    values_fill = 0,
    names_prefix = "year_"
  ) |>
  arrange(desc(year_2016 + year_2017))

# ---- Nairobi case study: network profile + local hot places ----------------
nairobi_roads <- st_read("data/raw/nairobi_roads_osm.gpkg", quiet = TRUE)

network_km <- nairobi_roads |>
  st_transform(32637) |>                # WGS84 / UTM zone 37N, metres
  mutate(len_km = as.numeric(st_length(geometry)) / 1000) |>
  st_drop_geometry() |>
  group_by(highway) |>
  summarise(
    total_km = round(sum(len_km), 1),
    n_features = n(),
    .groups = "drop"
  ) |>
  arrange(desc(total_km))

nairobi_top_places <- casualties |>
  filter(county_std == "Nairobi", place_std != "") |>
  count(place_std, name = "casualties") |>
  arrange(desc(casualties)) |>
  slice_head(n = 10)

# ---- write tidy outputs ----------------------------------------------------
write.csv(county_stats, "data/tidy/county_casualty_stats.csv", row.names = FALSE)
write.csv(top_roads, "data/tidy/top_roads_national.csv", row.names = FALSE)
write.csv(hour_victim, "data/tidy/casualties_hour_by_victim.csv", row.names = FALSE)
write.csv(type_by_year, "data/tidy/crash_type_by_year.csv", row.names = FALSE)
write.csv(network_km, "data/tidy/nairobi_network_length_by_class.csv", row.names = FALSE)
write.csv(nairobi_top_places, "data/tidy/nairobi_top_places.csv", row.names = FALSE)

message("Analysis tables written to data/tidy/.")
print(county_stats |> arrange(desc(casualties_per_100k)) |> slice_head(n = 10))


// ---- recent official national context (separate aggregate series) ----------
knbs_path <- "data/reference/knbs_2026_economic_survey_traffic_summary.csv"
if (!file.exists(knbs_path)) {
  stop("Missing KNBS reference extract. See data/README.md for its source and licence.")
}
knbs_traffic <- read.csv(knbs_path, stringsAsFactors = FALSE)
required_knbs <- c(
  "year", "reported_accidents", "persons_killed_or_injured",
  "killed", "seriously_injured", "slightly_injured", "provisional"
)
if (!all(required_knbs %in% names(knbs_traffic))) {
  stop("KNBS reference table is missing one or more documented columns.")
}
if (nrow(knbs_traffic) != 5L ||
    !identical(sort(as.integer(knbs_traffic$year)), 2021:2025)) {
  stop("Expected exactly one KNBS national aggregate row for each year 2021-2025.")
}
casualty_components <- with(
  knbs_traffic,
  killed + seriously_injured + slightly_injured
)
if (any(casualty_components != knbs_traffic$persons_killed_or_injured)) {
  stop("KNBS casualty components do not reconcile to persons killed or injured.")
}
if (!is.logical(knbs_traffic$provisional)) {
  knbs_traffic$provisional <- tolower(as.character(knbs_traffic$provisional)) == "true"
}
write.csv(knbs_traffic, "data/tidy/national_traffic_2021_2025.csv", row.names = FALSE)
message("KNBS national aggregate series validated and written separately.")
