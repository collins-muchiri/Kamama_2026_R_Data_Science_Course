# Course development container
# R 4.3.3 satisfies the repository's declared Depends: R (>= 4.3.0).
FROM rocker/r-ver:4.3.3

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libfontconfig1-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff5-dev \
    libjpeg-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libgit2-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
COPY DESCRIPTION /workspace/DESCRIPTION

# Install the teaching packages declared in DESCRIPTION. Package versions are
# resolved from CRAN at image-build time; use renv in a project for exact pins.
RUN Rscript -e 'd <- read.dcf("DESCRIPTION", fields = "Suggests")[1, 1]; d <- gsub("\\n[[:space:]]+", " ", d); pkgs <- trimws(strsplit(d, ",", fixed = TRUE)[[1]]); install.packages(pkgs, repos = "https://cloud.r-project.org", dependencies = TRUE)'

COPY . /workspace
RUN Rscript scripts/parse_check.R
