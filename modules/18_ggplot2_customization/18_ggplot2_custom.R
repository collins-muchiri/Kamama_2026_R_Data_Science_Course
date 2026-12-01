# ============================================================
# Module 18 - Data visualization II: ggplot2 customization
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("ggplot2")     # run once, first time only
library(ggplot2)
# install.packages("dplyr")       # run once, first time only
library(dplyr)
# install.packages("readr")       # run once, first time only
library(readr)
# install.packages("forcats")     # run once, first time only
library(forcats)
# install.packages("scales")      # run once, first time only
library(scales)
# install.packages("patchwork")   # run once, first time only
library(patchwork)

# ---- 1. Setup: packages and data --------------------------

# The gapminder loader creates a data.frame named `gapminder`
source(file.path("data", "gapminder", "load_data.R"))

# The binti-rising synthetic household survey created for this course
binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

dim(gapminder)                    # 1704 6
n_distinct(gapminder$country)     # 142 countries
n_distinct(gapminder$continent)   # 5 continents
range(gapminder$year)             # 1952 2007 (one observation every 5 years)

gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)                    # 142: one row per country

nrow(gapminder |> filter(country == "Kenya"))  # 12 (1952-2007, every 5 years)

# ---- 2. Scales deep dive: log axes and formatted labels ----

# On a linear axis, most countries crowd the left edge
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.4) +
  labs(x = "GDP per capita", y = "Life expectancy")

# scale_x_log10() spreads the values across decades
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.4) +
  scale_x_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy")

# scale_y_log10() works the same way for a skewed y variable
ggplot(gap_2007, aes(gdpPercap, pop)) +
  geom_point(alpha = 0.4) +
  scale_x_log10() +
  scale_y_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Population (log10 scale)")

# label_comma() adds thousands separators to big numbers
ea_2007 <- gap_2007 |>
  filter(country %in% c("Kenya", "Uganda", "Tanzania", "Rwanda"))

ggplot(ea_2007, aes(country, pop)) +
  geom_col(fill = "#2C6E49") +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    x = NULL, y = "Population in 2007",
    title = "Population of four East African countries",
    caption = "Source: gapminder.org data compiled by Jennifer Bryan."
  )

# label_percent() turns proportions like 0.62 into "62%"
enrolled_by_county <- binti |>
  group_by(county) |>
  summarise(share_enrolled = mean(girls_enrolled > 0, na.rm = TRUE))

ggplot(enrolled_by_county, aes(share_enrolled, county)) +
  geom_col(fill = "#4062BB") +
  scale_x_continuous(labels = scales::label_percent()) +
  labs(
    x = "Households with at least one girl enrolled", y = NULL,
    title = "School enrollment in binti-rising households",
    caption = "Source: binti-rising synthetic export created for this course."
  )

# ---- 3. Color systems you can defend ----------------------

# scale_color_manual(): name a hex value for EVERY level present
continent_hex <- c(
  Africa   = "#E69F00",
  Americas = "#56B4E9",
  Asia     = "#009E73",
  Europe   = "#F0E442",
  Oceania  = "#0072B2"
)

ggplot(gap_2007, aes(gdpPercap, lifeExp, color = continent)) +
  geom_point() +
  scale_x_log10() +
  scale_color_manual(values = continent_hex)

# scale_color_brewer(): ColorBrewer palettes, designed for print
ggplot(ea_2007, aes(gdpPercap, lifeExp, color = country)) +
  geom_point(size = 3) +
  scale_x_log10() +
  scale_color_brewer(palette = "Dark2")

# scale_color_viridis_d(): discrete viridis, colorblind-safe
ggplot(gap_2007, aes(gdpPercap, lifeExp, color = continent)) +
  geom_point() +
  scale_x_log10() +
  scale_color_viridis_d()

# scale_fill_viridis_c(): continuous viridis for a filled 2-D histogram
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_bin_2d(bins = 20) +
  scale_x_log10() +
  scale_fill_viridis_c(option = "mako", direction = -1)

# ---- 4. Ordered and grouped bars --------------------------

# Mean displacement days per county, computed from the survey
displacement_by_county <- binti |>
  group_by(county) |>
  summarise(mean_days = mean(displacement_days, na.rm = TRUE))

# Alphabetical order hides the ranking
ggplot(displacement_by_county, aes(mean_days, county)) +
  geom_col(fill = "#8338EC") +
  labs(x = "Mean displacement days", y = NULL)

# fct_reorder() sorts the county labels by the value they carry
ggplot(displacement_by_county,
       aes(mean_days, fct_reorder(county, mean_days))) +
  geom_col(fill = "#8338EC") +
  labs(x = "Mean displacement days", y = NULL)

# coord_flip() when category labels are long: categories on x, values on y
ggplot(displacement_by_county,
       aes(fct_reorder(county, mean_days), mean_days)) +
  geom_col(fill = "#8338EC") +
  coord_flip() +
  labs(x = NULL, y = "Mean displacement days")

# Dodged grouped bars: households per county, split by respondent gender
ggplot(binti, aes(county, fill = respondent_gender)) +
  geom_bar(position = position_dodge(width = 0.9), width = 0.8) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    x = NULL, y = "Households surveyed", fill = "Respondent gender",
    caption = "Source: binti-rising synthetic export created for this course."
  )

# The default position = "stack" piles the bars to show totals
ggplot(binti, aes(county, fill = respondent_gender)) +
  geom_bar() +
  labs(x = NULL, y = "Households surveyed")

# ---- 5. Faceting: facet_wrap and facet_grid ---------------

# One life-expectancy panel per continent, three columns
ggplot(gapminder, aes(year, lifeExp, group = country)) +
  geom_line(alpha = 0.3, linewidth = 0.4) +
  facet_wrap(~ continent, ncol = 3) +
  labs(x = "Year", y = "Life expectancy")

# scales = "free_y" lets each panel pick its own y range
ggplot(gapminder, aes(gdpPercap)) +
  geom_histogram(bins = 30, fill = "#3A86FF", color = "white") +
  scale_x_log10() +
  facet_wrap(~ continent, ncol = 3, scales = "free_y") +
  labs(x = "GDP per capita (log10 scale)", y = "Count")

# facet_grid(): gender down the rows, early warning across the columns
ggplot(binti, aes(displacement_days)) +
  geom_histogram(bins = 20, fill = "#FF006E", color = "white") +
  facet_grid(respondent_gender ~ early_warning_received) +
  labs(x = "Displacement days", y = "Households")

# ---- 6. Multi-panel figures with patchwork ----------------

ea_countries <- c("Kenya", "Uganda", "Tanzania", "Rwanda")
ea_lines <- gapminder |> filter(country %in% ea_countries)
nrow(ea_lines)   # 48: 12 five-year observations for each of 4 countries

make_panel <- function(df, country_name) {
  ggplot(df |> filter(country == country_name), aes(year, lifeExp)) +
    geom_line(color = "#1D3557", linewidth = 1) +
    geom_point(color = "#E63946", size = 1.8) +
    labs(title = country_name, x = NULL, y = NULL) +
    theme_bw(base_size = 11)
}

p_kenya    <- make_panel(ea_lines, "Kenya")
p_uganda   <- make_panel(ea_lines, "Uganda")
p_tanzania <- make_panel(ea_lines, "Tanzania")
p_rwanda   <- make_panel(ea_lines, "Rwanda")

# annotate() adds a drawing and a note on one panel:
# Rwanda's life expectancy in 1992 was 23.6 years
p_rwanda <- p_rwanda +
  annotate("curve", x = 1975, y = 33, xend = 1991, yend = 25,
           curvature = 0.3, linewidth = 0.5) +
  annotate("text", x = 1975, y = 35, label = "1992: 23.6 years", hjust = 0)

flagship <- (p_kenya | p_uganda) / (p_tanzania | p_rwanda) +
  plot_annotation(
    title = "Life expectancy in four East African countries, 1952-2007",
    caption = "Source: gapminder.org data compiled by Jennifer Bryan.",
    tag_levels = "A",
    theme = theme_bw(base_size = 13)
  )

flagship

# & applies a theme tweak to every panel at once
flagship & theme(plot.tag = element_text(face = "bold"))

# ---- 7. Themes: built-ins and a custom theme --------------

base_plot <- ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(aes(color = continent), show.legend = FALSE) +
  scale_x_log10()

base_plot + theme_bw()       # white panel, gray border and gridlines
base_plot + theme_minimal()  # no border, light gridlines
base_plot + theme_void()     # nothing but the data (maps, diagrams)

# A reusable house theme for the whole course project
theme_kamama <- function(base_size = 12) {
  theme_bw(base_size = base_size) +
    theme(
      axis.title = element_text(face = "bold"),
      panel.grid.minor = element_blank(),
      legend.position = "bottom"
    )
}

base_plot + theme_kamama()

# ---- 8. Text and annotations on plots ---------------------

# geom_text() labels every row; check_overlap drops colliding labels
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.3) +
  scale_x_log10() +
  geom_text(aes(label = country), check_overlap = TRUE, size = 2.8) +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy")

# annotate("rect", ...) shades a region worth noticing
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.4) +
  scale_x_log10() +
  annotate("rect", xmin = 200, xmax = 1000, ymin = 40, ymax = 80,
           fill = "#FFB703", alpha = 0.15) +
  annotate("text", x = 240, y = 76, hjust = 0, size = 3.2,
           label = "Low income, high life expectancy") +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy")

# Captions carry the data source; every shared figure deserves one
binti_plot <- ggplot(displacement_by_county,
                     aes(fct_reorder(county, mean_days), mean_days)) +
  geom_col(fill = "#06D6A0") +
  coord_flip() +
  labs(
    title = "Mean displacement days by county",
    x = NULL, y = "Mean displacement days",
    caption = "Source: binti-rising synthetic export created for this course."
  ) +
  theme_kamama()

binti_plot

# ---- 9. Saving figures with ggsave ------------------------

dir.create("outputs", showWarnings = FALSE)  # safe if the folder exists

# Device is inferred from the file extension (.png here)
ggsave(
  file.path("outputs", "east_africa_life_expectancy.png"),
  plot = flagship,
  width = 8, height = 6, dpi = 300
)
# -> a 2400 x 1800 pixel PNG (8 x 6 inches at 300 dpi)

# Set the device explicitly when the extension alone is not enough
ggsave(
  file.path("outputs", "mean_displacement_by_county.pdf"),
  plot = binti_plot,
  width = 8, height = 5, device = "pdf"
)

list.files("outputs")
# -> "east_africa_life_expectancy.png" and "mean_displacement_by_county.pdf"

# Done. Tick Module 18 in PROGRESS.md and move to the exercises.
