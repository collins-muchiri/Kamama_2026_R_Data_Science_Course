# ============================================================
# Lab 06 - Visualize gapminder
# Course: Kamama_2026_R_Data_Science_Course
#
# Replace every # TODO below with working code, then run the
# file top to bottom (Ctrl+Enter line by line, or select all
# and click Run). A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(tidyverse)

source(file.path("data", "gapminder", "load_data.R"))

dir.create("outputs", showWarnings = FALSE)
gap_caption <- "Source: gapminder dataset, gapminder.org, compiled by Jennifer Bryan"

# ---- 1. Scatter ----------------------------------------------
gap_2007 <- gapminder |> dplyr::filter(year == 2007)

# TODO 1a: build p_scatter: aes(x = gdpPercap, y = lifeExp,
#          color = continent), geom_point(alpha = 0.8, size = 2),
#          scale_x_log10(), and full labs() with gap_caption

# TODO 1b: print the plot

# TODO 1c: ggsave() to outputs/gapminder_2007_scatter.png with
#          width = 7, height = 5, dpi = 300

# ---- 2. Kenya line -------------------------------------------

# TODO 2a: filter country == "Kenya" into kenya and check
#          nrow(kenya)

# TODO 2b: build p_kenya: geom_line(linewidth = 1.2) +
#          geom_point(size = 2) + labs() with gap_caption

# TODO 2c: ggsave() to outputs/kenya_lifeexp_line.png

# ---- 3. Sorted bars ------------------------------------------

# TODO 3a: summarize mean lifeExp per continent from gap_2007
#          into continent_2007

# TODO 3b: build p_bars with geom_col(fill = "steelblue") and
#          the x axis ordered by fct_reorder(continent,
#          mean_life_exp)

# TODO 3c: ggsave() to outputs/continent_lifeexp_bar_2007.png

# ---- 4. Verify -----------------------------------------------

# TODO 4: run list.files("outputs") and confirm the three PNG
#         files exist
