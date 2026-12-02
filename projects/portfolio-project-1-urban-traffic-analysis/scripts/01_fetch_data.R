# Portfolio Project 1 - Urban Traffic Analysis
# Step 1: fetch and verify every input; extract the Nairobi road network
# from OpenStreetMap (the big-data step of the pipeline).
#
# Run from the project root. Relative paths only. Downloads are cached: an
# existing file is reused after sanity checks, so re-runs are cheap.

library(httr2)
library(sf)
library(osmdata)

dir.create("data/raw", showWarnings = FALSE, recursive = TRUE)
dir.create("data/tidy", showWarnings = FALSE, recursive = TRUE)

# ---- 1. Kenya Road Accidents database (HDX, CC BY) -------------------------
crash_url <- paste0(
  "https://data.humdata.org/dataset/8288bf4a-1ec3-454d-a201-3b7e4c623063/",
  "resource/bcd9ef77-cf9f-4dc0-b3f8-75ad238fb433/download/kenya-accidents-database.xlsx"
)
crash_path <- "data/raw/kenya-accidents-database.xlsx"
if (!file.exists(crash_path)) {
  request(crash_url) |>
    req_retry(max_tries = 3, max_seconds = 60) |>
    req_download(crash_path)
}
if (file.size(crash_path) <= 100000) {
  stop("Crash workbook looks truncated - delete it and re-run.")
}

# ---- 2. County boundaries, COD-AB admin level 1 (HDX, CC BY-IGO) -----------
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

# ---- 3. County population, 2019 census (HDX COD-PS, CC BY-IGO) -------------
pop_url <- paste0(
  "https://data.humdata.org/dataset/26801642-7088-4149-9605-6ae282897937/",
  "resource/d4fed43d-8abe-48d2-987a-35c101292af3/download/ken_admpop_adm1_2019.csv"
)
pop_path <- "data/raw/ken_admpop_adm1_2019.csv"
if (!file.exists(pop_path)) {
  request(pop_url) |>
    req_retry(max_tries = 3, max_seconds = 60) |>
    req_download(pop_path)
}
if (file.size(pop_path) <= 10000) {
  stop("Population CSV looks truncated - delete it and re-run.")
}

# ---- 4. Nairobi road network from OpenStreetMap (ODbL) ---------------------
# A live Overpass query over a Nairobi bounding box; bbox = c(xmin, ymin,
# xmax, ymax) in WGS84. Expect 10^5-scale line features; allow minutes.
nairobi_bbox <- c(36.65, -1.45, 37.10, -1.16)
roads_path <- "data/raw/nairobi_roads_osm.gpkg"

if (!file.exists(roads_path)) {
  message("Querying Overpass for the Nairobi road network (2-6 minutes)...")
  roads <- opq(bbox = nairobi_bbox) |>
    add_osm_feature(key = "highway", value = c(
      "motorway", "motorway_link", "trunk", "trunk_link",
      "primary", "primary_link", "secondary", "secondary_link",
      "tertiary", "tertiary_link", "residential"
    )) |>
    osmdata_sf()

  nairobi_roads <- roads$osm_lines |>
    select(highway, name, maxspeed, lanes, geometry)

  if (nrow(nairobi_roads) <= 20000) {
    stop("Overpass returned too few features - the API may be throttled; retry later.")
  }
  st_write(nairobi_roads, roads_path, delete_dsn = TRUE)
}

nairobi_roads <- st_read(roads_path, quiet = TRUE)
message(sprintf(
  "Inputs verified. Nairobi network: %d line features across %d classes.",
  nrow(nairobi_roads), length(unique(nairobi_roads$highway))
))
