# ============================================================
# Module 17 - ggplot2 fundamentals
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# ---- 1. Packages and data -----------------------------------
# install.packages("tidyverse")  # run once, first time only
# (scales ships with the tidyverse as a ggplot2 dependency)

library(tidyverse)

# gapminder: 1704 rows x 6 columns, 142 countries, 5 continents,
# years 1952-2007
source(file.path("data", "gapminder", "load_data.R"))

gapminder_2007 <- gapminder |> filter(year == 2007)

# The grammar of graphics: data + aesthetics (aes) + geoms, then
# scales, facets, and theme, assembled with +.
ggplot(data = gapminder_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point()
#> A scatterplot appears in the Plots pane.

# ---- 2. Mapping versus setting ------------------------------
# Inside aes(): map a VARIABLE to a visual role.
p_mapped <- ggplot(gapminder_2007, aes(x = gdpPercap, y = lifeExp, color = continent)) +
  geom_point()
p_mapped
#> A legend appears: color now carries information from the data.

# Outside aes(): SET a constant for every mark.
p_set <- ggplot(gapminder_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point(color = "grey40")
p_set
#> Every point is the same grey: a constant, not a mapping.

# ---- 3. geom_point and geom_smooth --------------------------
# Figure 1: the 2007 gapminder scatter, colored by continent,
# with population mapped to size.
p_scatter <- ggplot(
  gapminder_2007,
  aes(x = gdpPercap, y = lifeExp, color = continent, size = pop)
) +
  geom_point(alpha = 0.7)
p_scatter
#> alpha keeps overlapping points readable.

# A smoother shows the trend plus its uncertainty band:
ggplot(gapminder_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point(color = "grey40") +
  geom_smooth()
#> ggplot2 prints a message about the smoothing method; that is normal.
#> The shaded band is the uncertainty of the smooth, not a fact.

# ---- 4. geom_line: Kenya over time --------------------------
# Figure 2: Kenya's life expectancy, one row per survey year.
kenya <- gapminder |> filter(country == "Kenya")
nrow(kenya)
#> [1] 12

p_kenya <- ggplot(kenya, aes(x = year, y = lifeExp)) +
  geom_line(linewidth = 1, color = "forestgreen") +
  geom_point(size = 2)
p_kenya
#> Lines take linewidth, never size; size is a deprecated older spelling.

# ---- 5. geom_col, geom_histogram, geom_boxplot --------------
# Figure 3: warned households per county, counts computed with dplyr.
binti_raw <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
survey <- binti_raw |> filter(!duplicated(submission_id))

warned_by_county <- survey |>
  filter(early_warning_received == "yes") |>
  count(county, name = "warned_households")
warned_by_county

p_bar <- ggplot(warned_by_county, aes(x = county, y = warned_households)) +
  geom_col(fill = "steelblue")
p_bar
#> geom_col() draws the heights you computed; geom_bar() counts rows itself.

ggplot(survey, aes(x = respondent_age)) +
  geom_histogram(binwidth = 5, fill = "steelblue", color = "white")
#> The Module 16 histogram, now with a fill you control.

ggplot(survey, aes(x = county, y = displacement_days)) +
  geom_boxplot(fill = "lightblue")
#> The Module 16 boxplot, now with a fill you control.

# ---- 6. Labels: labs ----------------------------------------
p_kenya <- p_kenya +
  labs(
    title = "Life expectancy in Kenya has climbed since 1952",
    subtitle = "One observation per survey year, 1952-2007",
    x = "Survey year",
    y = "Life expectancy at birth (years)",
    caption = "Source: Gapminder data bundled with this course"
  )
p_kenya
#> Title for the finding, subtitle for context, labels in spoken units,
#> caption for the source.

# ---- 7. Scales: log10 x-axis and comma labels ---------------
p_scatter_final <- p_scatter +
  scale_x_log10() +
  labs(
    title = "Wealthier countries live longer",
    subtitle = "142 countries in 2007; the x-axis uses a log10 scale",
    x = "GDP per capita, US dollars (log10 scale)",
    y = "Life expectancy at birth (years)",
    caption = "Source: Gapminder data bundled with this course"
  )
p_scatter_final
#> The log10 scale un-bunches the skewed gdpPercap axis (Module 16).

p_bar_final <- p_bar +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    title = "Households that received an early warning, by county",
    x = NULL,
    y = "Warned households"
  )
p_bar_final
#> label_comma() adds thousands separators; indispensable once the axis
#> carries populations or KES amounts.

# ---- 8. Facets and themes -----------------------------------
p_scatter_final + facet_wrap(~ continent)
#> One panel per continent; Oceania's panel holds two points
#> (Australia and New Zealand). Shared scales keep panels comparable.

p_final <- p_scatter_final +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )
p_final
#> Start from a complete theme, then override only what needs overriding.

# ---- 9. Saving plots with ggsave ----------------------------
dir.create("outputs", showWarnings = FALSE)

ggsave(
  file.path("outputs", "fig_gapminder_2007.png"),
  plot = p_final,
  width = 7, height = 5, dpi = 300
)

ggsave(
  file.path("outputs", "fig_kenya_lifeexp.png"),
  plot = p_kenya,
  width = 7, height = 5, dpi = 300
)
#> Both PNGs now sit in outputs/. Always pass plot = explicitly; without
#> it, ggsave() writes the last plot displayed.

# Done. Tick Module 17 in PROGRESS.md and move to the exercises.
