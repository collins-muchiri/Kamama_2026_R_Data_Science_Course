# ============================================================
# Lab 06 - Visualize gapminder
# Course: Kamama_2026_R_Data_Science_Course
#
# Worked solution for lab-06-visualize-gapminder. Run this file
# top to bottom. Expected outputs are shown as #> comments. A
# fresh session is assumed.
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

p_scatter <- gap_2007 |>
  ggplot(aes(x = gdpPercap, y = lifeExp, color = continent)) +
  geom_point(alpha = 0.8, size = 2) +
  scale_x_log10() +
  labs(
    title = "Income and life expectancy, 2007",
    subtitle = "One point per country; income on a log10 scale",
    x = "GDP per capita (US dollars, log10 scale)",
    y = "Life expectancy (years)",
    color = "Continent",
    caption = gap_caption
  ) +
  theme_minimal()
p_scatter
#> one point per country, five continent colors, and the curve
#> that straightens once income is logged

ggsave(
  file.path("outputs", "gapminder_2007_scatter.png"),
  plot = p_scatter, width = 7, height = 5, dpi = 300
)

# ---- 2. Kenya line -------------------------------------------
kenya <- gapminder |> dplyr::filter(country == "Kenya")
nrow(kenya)
#> 12 (one row per survey year, 1952-2007)

p_kenya <- kenya |>
  ggplot(aes(x = year, y = lifeExp)) +
  geom_line(linewidth = 1.2, color = "darkgreen") +
  geom_point(size = 2, color = "darkgreen") +
  labs(
    title = "Life expectancy in Kenya, 1952-2007",
    subtitle = "Twelve survey years, five years apart",
    x = "Year",
    y = "Life expectancy (years)",
    caption = gap_caption
  ) +
  theme_minimal()
p_kenya
#> 12 points joined by one smooth line; note the linewidth
#> argument, not size, controls the thickness of the line

ggsave(
  file.path("outputs", "kenya_lifeexp_line.png"),
  plot = p_kenya, width = 7, height = 5, dpi = 300
)

# ---- 3. Sorted bars ------------------------------------------
continent_2007 <- gap_2007 |>
  dplyr::group_by(continent) |>
  dplyr::summarize(mean_life_exp = mean(lifeExp), .groups = "drop")

p_bars <- continent_2007 |>
  ggplot(aes(
    x = forcats::fct_reorder(continent, mean_life_exp),
    y = mean_life_exp
  )) +
  geom_col(fill = "steelblue") +
  labs(
    title = "Mean life expectancy by continent, 2007",
    subtitle = "Bars ordered by value with fct_reorder()",
    x = NULL,
    y = "Mean life expectancy (years)",
    caption = gap_caption
  ) +
  theme_minimal()
p_bars
#> five bars ordered by value rather than alphabetically; the
#> constant fill means there is no legend to distract

ggsave(
  file.path("outputs", "continent_lifeexp_bar_2007.png"),
  plot = p_bars, width = 7, height = 5, dpi = 300
)

# ---- 4. Verify ------------------------------------------------
list.files("outputs")
#> the three PNG files, plus anything else saved there earlier

# ---- Takeaways -----------------------------------------------
# Map data with aes(), fix constants outside aes(), transform
# skewed axes with scale_x_log10(), always cite your source in
# the caption, and save figures with explicit dimensions so
# they re-render identically next week.
