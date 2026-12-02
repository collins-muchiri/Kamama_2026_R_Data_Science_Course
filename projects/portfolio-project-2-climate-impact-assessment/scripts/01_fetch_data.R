# Portfolio Project 2 - Climate Impact Assessment
# Fetch ERA5 daily precipitation and temperature at all 47 county centroids.
# Model is pinned to ERA5 for multi-decadal consistency. Run from project root.

library(httr2)
library(sf)
library(dplyr)

dir.create("data/raw", showWarnings = FALSE, recursive = TRUE)
dir.create("data/tidy", showWarnings = FALSE, recursive = TRUE)

bnd_url <- paste0(
  "https://data.humdata.org/dataset/2c0b7571-4bef-4347-9b81-b2174c13f9ef/",
  "resource/674ea496-5451-4312-bcab-8aa95fa3f36c/download/ken_admin_boundaries.geojson.zip"
)
bnd_zip <- "data/raw/ken_admin_boundaries.geojson.zip"
if (!file.exists(bnd_zip)) {
  request(bnd_url) |>
    req_retry(max_tries = 3, max_seconds = 90) |>
    req_download(bnd_zip)
}
if (file.size(bnd_zip) <= 1000000) stop("Boundary zip looks truncated - delete and re-run.")
if (!dir.exists("data/raw/ken_admin_boundaries")) {
  unzip(bnd_zip, exdir = "data/raw/ken_admin_boundaries")
}
counties <- st_read("data/raw/ken_admin_boundaries/ken_admin1.geojson", quiet = TRUE)
if (nrow(counties) != 47L) stop(sprintf("Expected 47 county polygons, got %d.", nrow(counties)))

county_pts <- counties |>
  st_drop_geometry() |>
  transmute(
    county = adm1_name, adm1_pcode,
    center_lat = as.numeric(center_lat),
    center_lon = as.numeric(center_lon)
  )

missing <- county_pts |> filter(is.na(center_lat) | is.na(center_lon))
if (nrow(missing) > 0) {
  fb <- counties |> filter(adm1_pcode %in% missing$adm1_pcode)
  fb <- st_transform(fb, 32637) |> st_centroid() |> st_transform(4326)
  fb_coords <- as.data.frame(st_coordinates(fb))
  fb_df <- data.frame(adm1_pcode = fb$adm1_pcode,
                      center_lon = fb_coords$X, center_lat = fb_coords$Y)
  county_pts <- county_pts |>
    select(-center_lat, -center_lon) |>
    left_join(fb_df, by = "adm1_pcode")
}
if (any(!is.finite(county_pts$center_lat)) || any(!is.finite(county_pts$center_lon))) {
  stop("One or more county centroids are missing or non-finite.")
}

# Fixed data snapshot. Update end_date and this project's provenance note
# together when refreshing a new year; do not silently move the endpoint.
start_date <- "1980-01-01"
end_date <- "2025-12-31"
out_path <- "data/tidy/daily-climate-county-centroids_open-meteo-era5_1980-2025.csv"

fetch_county_climate <- function(county_name, pcode, lat, lon) {
  req <- request("https://archive-api.open-meteo.com/v1/archive") |>
    req_url_query(
      latitude = lat, longitude = lon,
      start_date = start_date, end_date = end_date,
      daily = paste(
        "precipitation_sum", "temperature_2m_mean",
        "temperature_2m_max", "temperature_2m_min", sep = ","
      ),
      timezone = "Africa/Nairobi",
      models = "era5"
    ) |>
    req_retry(max_tries = 4, max_seconds = 90)

  body <- req_perform(req) |> resp_body_json(simplifyVector = TRUE)
  if (is.null(body$daily) || is.null(body$daily$time)) {
    stop(sprintf("Open-Meteo returned no daily data for %s.", county_name))
  }
  daily <- body$daily
  required <- c(
    "time", "precipitation_sum", "temperature_2m_mean",
    "temperature_2m_max", "temperature_2m_min"
  )
  if (!all(required %in% names(daily))) {
    stop(sprintf("Open-Meteo response for %s is missing required variables.", county_name))
  }
  data.frame(
    county = county_name, adm1_pcode = pcode,
    date = as.Date(daily$time),
    precip_mm = as.numeric(daily$precipitation_sum),
    temp_mean_c = as.numeric(daily$temperature_2m_mean),
    temp_max_c = as.numeric(daily$temperature_2m_max),
    temp_min_c = as.numeric(daily$temperature_2m_min)
  )
}

if (!file.exists(out_path)) {
  message(sprintf("Fetching ERA5 data for %d counties (%s to %s).",
                  nrow(county_pts), start_date, end_date))
  parts <- vector("list", nrow(county_pts))
  for (i in seq_len(nrow(county_pts))) {
    parts[[i]] <- fetch_county_climate(
      county_pts$county[i], county_pts$adm1_pcode[i],
      county_pts$center_lat[i], county_pts$center_lon[i]
    )
    Sys.sleep(0.6)
  }
  climate_raw <- bind_rows(parts)
  expected_days <- as.integer(as.Date(end_date) - as.Date(start_date)) + 1L
  completeness <- climate_raw |>
    group_by(county, adm1_pcode) |>
    summarise(days_returned = n_distinct(date), .groups = "drop")
  incomplete <- completeness |> filter(days_returned < ceiling(0.98 * expected_days))
  if (nrow(incomplete) > 0) {
    stop(sprintf("Incomplete daily ERA5 response for: %s",
                 paste(incomplete$county, collapse = ", ")))
  }
  write.csv(climate_raw, out_path, row.names = FALSE)
}

climate_raw <- read.csv(out_path) |> mutate(date = as.Date(date))
expected_days <- as.integer(as.Date(end_date) - as.Date(start_date)) + 1L
expected_rows <- 47L * expected_days
if (nrow(climate_raw) != expected_rows) {
  stop(sprintf("Expected %d county-day rows; found %d. Check cached data.", expected_rows, nrow(climate_raw)))
}
message(sprintf(
  "ERA5 table ready: %d rows, %d counties; missing precipitation %.2f%%; missing mean temperature %.2f%%.",
  nrow(climate_raw), dplyr::n_distinct(climate_raw$adm1_pcode),
  100 * mean(is.na(climate_raw$precip_mm)),
  100 * mean(is.na(climate_raw$temp_mean_c))
))
