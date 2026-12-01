# Module 18 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(ggplot2)
library(dplyr)
library(readr)
library(forcats)
library(scales)
library(patchwork)

source(file.path("data", "gapminder", "load_data.R"))
binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
gap_2007 <- gapminder |> filter(year == 2007)
dir.create("outputs", showWarnings = FALSE)
```

## Exercise 1 - Format a population axis

```r
ea5 <- gap_2007 |>
  filter(country %in% c("Kenya", "Uganda", "Tanzania", "Rwanda", "Ethiopia"))

p_pop <- ggplot(ea5, aes(country, pop)) +
  geom_col(fill = "#2C6E49") +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    title = "Population in 2007, five African countries",
    x = NULL, y = "Population",
    caption = "Source: gapminder.org data compiled by Jennifer Bryan."
  )

p_pop

ggsave(
  file.path("outputs", "ea_population_2007.png"),
  plot = p_pop, width = 7, height = 5, dpi = 300
)
list.files("outputs")
# -> "ea_population_2007.png" appears alongside anything you saved earlier
```

The whole exercise is scale discipline: the bar geometry was already known from Module 17; `scales::label_comma()` makes large population numbers readable, and `ggsave()` fixes the export size and resolution so the figure is reproducible.

## Exercise 2 - Recolor with purpose

```r
continent_hex <- c(
  Africa   = "#E69F00",
  Americas = "#56B4E9",
  Asia     = "#009E73",
  Europe   = "#F0E442",
  Oceania  = "#0072B2"
)

base_scatter <- ggplot(gap_2007, aes(gdpPercap, lifeExp, color = continent)) +
  geom_point() +
  scale_x_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy")

base_scatter + scale_color_viridis_d()
base_scatter + scale_color_brewer(palette = "Dark2")
base_scatter + scale_color_manual(values = continent_hex)

ggsave(
  file.path("outputs", "continents_viridis.png"),
  plot = base_scatter + scale_color_viridis_d(),
  width = 6, height = 4.5, dpi = 300
)
```

Any one-sentence defense is fine; the strongest general case is for viridis, because it is perceptually uniform and readable for color-vision-deficient audiences, while the manual palette is the right choice when a report needs consistent brand or series colors.

## Exercise 3 - Sorted, flipped county bars

```r
loss_by_county <- binti |>
  group_by(county) |>
  summarise(mean_loss = mean(asset_loss_kes, na.rm = TRUE))

p_loss <- ggplot(loss_by_county,
                 aes(fct_reorder(county, mean_loss), mean_loss)) +
  geom_col(fill = "#8338EC") +
  coord_flip() +
  scale_x_continuous(labels = scales::label_comma()) +
  labs(
    title = "Mean asset loss per household, by county",
    x = NULL, y = "Mean asset loss (KES)",
    caption = "Source: binti-rising synthetic export created for this course."
  )

p_loss
```

Because `coord_flip()` swaps the axes, the comma labels go on the x scale here. `fct_reorder(county, mean_loss)` sorts counties by the value they carry, so the ranking is the first thing the reader sees.

## Exercise 4 - Dodged grouped bars

```r
gender_counts <- binti |> count(county, respondent_gender)

p_dodge <- ggplot(gender_counts,
                  aes(county, n, fill = respondent_gender)) +
  geom_col(position = position_dodge(width = 0.9), width = 0.8) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(x = NULL, y = "Households surveyed", fill = "Respondent gender") +
  theme_bw() +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom")

p_stack <- ggplot(gender_counts,
                  aes(county, n, fill = respondent_gender)) +
  geom_col(position = "stack") +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(x = NULL, y = "Households surveyed", fill = "Respondent gender") +
  theme_bw() +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom")

p_dodge
p_stack
```

The dodged version answers "within each county, how do gender groups compare?"; the stacked version answers "how large is each county total, and how does it split?". Neither is wrong; the question you are asked determines the position adjustment.

## Exercise 5 - Small multiples

```r
ggplot(binti, aes(displacement_days)) +
  geom_histogram(bins = 15, fill = "#FF006E", color = "white") +
  facet_wrap(~ county, ncol = 3, scales = "free_y") +
  labs(x = "Displacement days", y = "Households")

ggplot(binti, aes(household_size)) +
  geom_histogram(bins = 12, fill = "#3A86FF", color = "white") +
  facet_grid(respondent_gender ~ early_warning_received) +
  labs(x = "Household size", y = "Households")
```

`scales = "free_y"` is honest when you want each panel's shape (its distribution) to be readable despite very different group sizes, and when you say in the caption that y axes differ. It misleads when a reader compares bar heights across panels as if they shared a scale; keep `scales = "fixed"` whenever cross-panel magnitude comparison is the point.

## Exercise 6 - A publication figure from scratch

```r
four_countries <- c("Kenya", "Ghana", "Senegal", "South Africa")
trend_lines <- gapminder |> filter(country %in% four_countries)

make_panel <- function(df, country_name) {
  ggplot(df |> filter(country == country_name), aes(year, gdpPercap)) +
    geom_line(color = "#1D3557", linewidth = 1) +
    scale_y_log10() +
    labs(title = country_name, x = NULL, y = NULL) +
    theme_bw(base_size = 11)
}

p1 <- make_panel(trend_lines, "Kenya")
p2 <- make_panel(trend_lines, "Ghana")
p3 <- make_panel(trend_lines, "Senegal")
p4 <- make_panel(trend_lines, "South Africa")

figure6 <- (p1 | p2) / (p3 | p4) +
  plot_annotation(
    title = "GDP per capita on a log scale, 1952-2007",
    caption = "Source: gapminder.org data compiled by Jennifer Bryan.",
    tag_levels = "A",
    theme = theme_bw(base_size = 13)
  ) &
  theme(plot.tag = element_text(face = "bold"),
        panel.grid.minor = element_blank())

figure6

ggsave(
  file.path("outputs", "four_country_gdp_trend.png"),
  plot = figure6, width = 8, height = 6, dpi = 300
)
list.files("outputs")
# -> "four_country_gdp_trend.png"
```

All four series rise over the period; the log scale shows that this means steady proportional growth, with visible interruptions around the late 1970s to early 1990s before growth resumes. Any observation along those lines is a correct reading; the point of the exercise is the pipeline (function, patchwork, tags, theme, save), not the exact wording.

## Where to go next

Tick Module 18 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 19.
