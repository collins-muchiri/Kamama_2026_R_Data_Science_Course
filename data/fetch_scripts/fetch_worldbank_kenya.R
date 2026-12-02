# ============================================================
# fetch_worldbank_kenya.R
# Fetches World Bank Open Data indicators for Kenya and caches
# them as CSVs. Demonstrates the course's data-fetching pattern:
#   - no raw downloads are ever committed to git
#   - everything lands in a git-ignored cache folder
#   - the script is idempotent and safe to re-run
#
# Requires: jsonlite (install.packages("jsonlite"))
# Usage (from the course project root):
#   Rscript data/fetch_scripts/fetch_worldbank_kenya.R
#
# Source: World Bank Open Data API v2 (no key required)
# License: CC-BY 4.0 per World Bank Terms of Use - see
#          data/DATASETS.md entry 1 and the World Bank terms page.
#
# HONESTY NOTE: this script is documented and reviewed, but was
# not executed in the authoring environment (no network access).
# Verify on first run and report issues via CONTRIBUTING.md.
# ============================================================

if (!requireNamespace("jsonlite", quietly = TRUE)) {
  stop("Install jsonlite first: install.packages('jsonlite')")
}

indicators <- c(
  SP.DYN.LE00.IN = "life_expectancy",
  NY.GDP.PCAP.CD = "gdp_per_capita_usd",
  SP.POP.TOTL    = "population",
  SH.DYN.MORT    = "under5_mortality"
)

cache_dir <- file.path("data", "fetch_scripts", "cache")
dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)

# Keep the cache out of git: drop a local .gitignore inside it
gi <- file.path(cache_dir, ".gitignore")
if (!file.exists(gi)) writeLines("*", gi)

fetch_one <- function(code, label) {
  url <- sprintf(
    "https://api.worldbank.org/v2/country/KEN/indicator/%s?format=json&per_page=200",
    code
  )
  message("Fetching: ", label, " (", code, ")")
  res <- tryCatch(jsonlite::fromJSON(url), error = function(e) {
    message("FAILED: ", conditionMessage(e))
    return(NULL)
  })
  if (is.null(res) || length(res) < 2 || is.null(res[[2]])) {
    message("No data returned for ", code, " - skipping (check connectivity).")
    return(invisible(NULL))
  }
  d <- res[[2]]
  out <- data.frame(
    year            = as.integer(d$date),
    value           = as.numeric(d$value),
    country         = d$country$value,
    indicator_code  = code,
    indicator_label = d$indicator$value
  )
  out <- out[order(out$year), ]
  path <- file.path(cache_dir, paste0("worldbank-kenya_", label, ".csv"))
  write.csv(out, path, row.names = FALSE)
  message(sprintf("Cached %d rows -> %s", nrow(out), path))
  invisible(out)
}

results <- lapply(names(indicators), function(code) fetch_one(code, indicators[[code]]))
obtained <- sum(!vapply(results, is.null, logical(1)))
message(sprintf("Done: %d of %d indicators cached in %s",
                obtained, length(indicators), cache_dir))
message("Remember: values are CC-BY 4.0 World Bank data - attribute in any report.")
