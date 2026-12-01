# ============================================================
# load_data.R - canonical import for the gapminder dataset
# Course: Kamama_2026_R_Data_Science_Course
#
# Run from anywhere inside the course project. Loads the CSV
# into `gapminder`; falls back to downloading the original
# file if the local copy is missing. Run time: under 1 second.
# ============================================================

# Paths are relative to the course project root
csv_path <- file.path("data", "gapminder", "gapminder_gapminder-org_2007.csv")

if (!file.exists(csv_path)) {
  message("Local copy not found - downloading from jennybc/gapminder ...")
  dir.create(dirname(csv_path), recursive = TRUE, showWarnings = FALSE)
  download.file(
    url = "https://raw.githubusercontent.com/jennybc/gapminder/main/inst/extdata/gapminder.tsv",
    destfile = sub("\\.csv$", ".tsv", csv_path)
  )
  gapminder <- read.delim(sub("\\.csv$", ".tsv", csv_path))
} else {
  gapminder <- read.csv(csv_path, stringsAsFactors = FALSE)
}

gapminder$continent <- factor(gapminder$continent)

# Self-check: run silently, stop loudly if the file changed shape
stopifnot(
  nrow(gapminder) == 1704,
  ncol(gapminder) == 6,
  !any(is.na(gapminder))
)

message(sprintf("gapminder loaded: %d rows x %d cols, years %d-%d",
                nrow(gapminder), ncol(gapminder),
                min(gapminder$year), max(gapminder$year)))
