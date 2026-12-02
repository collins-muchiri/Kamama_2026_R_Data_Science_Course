# Portfolio Project 2 - Climate Change Impact Assessment
# Step 1: fetch and verify county boundaries; pull 45 years of daily
# precipitation (1980-2024) for all 47 county centroids from the Open-Meteo
# ERA5 archive API. The result is cached as one CSV; re-runs reuse it.
#
# Run from the project root. Relative paths only.

library(httr2)
library(sf)
library(dplyr)

dir.create("data/raw", showWarnings = FALSE, recursive = TRUE)
dir.create("data/tidy", showWarnings = FALSE, recursive = TRUE)

# ---- 1. County boundaries, COD-AB admin level 1 (HDX, CC BY-IGO) -----------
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
if (file.size(bnd_zip) <= 1000000) {
  stop("Boundary zip looks truncated - delete it and re-run.")
}
if (!dir.exists("data/raw/ken_admin_boundaries")) {
  unzip(bnd_zip, exdir = "data/raw/ken_admin_boundaries")
}
counties <- st_read("data/raw/ken_admin_boundaries/ken_admin1.geojson", quiet = TRUE)
if (nrow(counties) != 47L) {
  stop(sprintf("Expected 47 county polygons, got %d.", nrow(counties)))
}

# ---- 2. County centroids ---------------------------------------------------
# Prefer the boundary file's own centre fields; fall back to a geometric
# centroid (computed in projected coordinates, reported in WGS84).
county_pts <- counties |>
  st_drop_geometry() |>
  transmute(
    county     = adm1_name,
    adm1_pcode,
    center_lat = as.numeric(center_lat),
    center_lon = as.numeric(center_lon)
  )

missing <- county_pts |> filter(is.na(center_lat) | is.na(center_lon))
if (nrow(missing) > 0) {
  fb <- counties |> filter(adm1_pcode %in% missing$adm1_pcode)
  fb <- st_transform(fb, 32637) |> st_centroid() |> st_transform(4326)
  fb_coords <- as.data.frame(st_coordinates(fb))
  fb_df <- data.frame(
    adm1_pcode = fb$adm1_pcode,
    center_lon = fb_coords$X,
    center_lat = fb_coords$Y
  )
  county_pts <- county_pts |>
    select(-center_lat, -center_lon) |>
    left_join(fb_df, by = "adm1_pcode")
  message(sprintf("Computed geometric centroids for %d counties.", nrow(missing)))
}

# ---- 3. Daily precipitation per county, 1980-2024 (Open-Meteo, CC BY 4.0) --
start_date <- "1980-01-01"
end_date   <- "2024-12-31"
out_path   <- "data/tidy/daily-precipitation-county-centroids_open-meteo-era5_2024.csv"

fetch_county_precip <- function(county_name, pcode, lat, lon) {
  req <- request("https://archive-api.open-meteo.com/v1/archive") |>
    req_url_query(
      latitude   = lat,
      longitude  = lon,
      start_date = start_date,
      end_date   = end_date,
      daily      = "precipitation_sum",
      timezone   = "Africa/Nairobi"
    ) |>
    req_retry(max_tries = 4, max_seconds = 90)

  body <- req_perform(req) |> resp_body_json(simplifyVector = TRUE)
  if (is.null(body$daily) || is.null(body$daily$time)) {
    stop(sprintf("Open-Meteo returned no daily data for %s.", county_name))
  }

  data.frame(
    county     = county_name,
    adm1_pcode = pcode,
    date       = as.Date(body$daily$time),
    precip_mm  = as.numeric(body$daily$precipitation_sum)
  )
}

if (!file.exists(out_path)) {
  message(sprintf(
    "Fetching %d counties x 45 years of daily precipitation (about 5 minutes)...",
    nrow(county_pts)
  ))
  parts <- vector("list", nrow(county_pts))
  for (i in seq_len(nrow(county_pts))) {
    parts[[i]] <- fetch_county_precip(
      county_pts$county[i], county_pts$adm1_pcode[i],
      county_pts$center_lat[i], county_pts$center_lon[i]
    )
    Sys.sleep(0.6)   # stay a polite API citizen
  }
  precip_raw <- do.call(rbind, parts)

  # Completeness gate: allow a small slack for edge months, fail loudly on
  # counties that came back short.
  expected_days <- as.integer(as.Date(end_date) - as.Date(start_date)) + 1L
  days_per_county <- precip_raw |> count(county)
  short <- days_per_county |> filter(n < expected_days - 31)
  if (nrow(short) > 0) {
    stop(sprintf("Incomplete fetch for: %s", paste(short$county, collapse = ", ")))
  }

  write.csv(precip_raw, out_path, row.names = FALSE)
}

precip_raw <- read.csv(out_path) |> mutate(date = as.Date(date))
n_na <- sum(is.na(precip_raw$precip_mm))
message(sprintf(
  "Climate table ready: %d rows, %d counties, %d missing daily values (%.2f%%).",
  nrow(precip_raw), nrow(county_pts), n_na, 100 * n_na / nrow(precip_raw)
))
