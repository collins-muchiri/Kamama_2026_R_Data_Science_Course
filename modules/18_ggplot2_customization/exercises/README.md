# Module 18 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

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
```

## Exercise 1 - Format a population axis (Easy)

1. Filter `gap_2007` to the countries `c("Kenya", "Uganda", "Tanzania", "Rwanda", "Ethiopia")`.
2. Draw population (`pop`) as a bar chart with `geom_col()`, country on the x-axis.
3. Format the y-axis with `scales::label_comma()`, and add a title, axis labels, and the caption `"Source: gapminder.org data compiled by Jennifer Bryan."`.
4. Save the figure to `file.path("outputs", "ea_population_2007.png")` with `width = 7`, `height = 5`, `dpi = 300`, then confirm it exists with `list.files("outputs")`.

## Exercise 2 - Recolor with purpose (Easy)

1. Build a scatter of `gdpPercap` versus `lifeExp` for 2007 with `scale_x_log10()`, colored by `continent`.
2. Produce three versions: one with `scale_color_viridis_d()`, one with `scale_color_brewer(palette = "Dark2")`, and one with `scale_color_manual(values = continent_hex)` using the named hex vector below.
3. Save the viridis version to `file.path("outputs", "continents_viridis.png")` at 300 dpi.
4. Add a comment: which version would you publish, and why in one sentence?

```r
continent_hex <- c(
  Africa   = "#E69F00",
  Americas = "#56B4E9",
  Asia     = "#009E73",
  Europe   = "#F0E442",
  Oceania  = "#0072B2"
)
```

## Exercise 3 - Sorted, flipped county bars (Medium)

1. Compute the mean `asset_loss_kes` per county from `binti` (use `na.rm = TRUE`).
2. Plot the result as bars sorted with `fct_reorder(county, mean_loss)` so the largest loss is at the top.
3. Use `coord_flip()` and format the value axis with `scales::label_comma()`.
4. Give the plot a title and the caption `"Source: binti-rising synthetic export created for this course."`.

## Exercise 4 - Dodged grouped bars (Medium)

1. Compute `gender_counts <- binti |> count(county, respondent_gender)`.
2. Plot `geom_col(aes(county, n, fill = respondent_gender), position = position_dodge(width = 0.9))`.
3. Make a second version with `position = "stack"` and add a comment answering: what question does each version answer best?
4. Apply a house style to both: `theme_bw()` plus `panel.grid.minor = element_blank()` and `legend.position = "bottom"`.

## Exercise 5 - Small multiples (Medium)

1. Plot a histogram of `displacement_days` from `binti`, faceted by `county` with `facet_wrap(~ county, ncol = 3, scales = "free_y")`.
2. Plot a histogram of `household_size` with `facet_grid(respondent_gender ~ early_warning_received)`.
3. Add a comment explaining when `scales = "free_y"` is honest and when it can mislead a reader.

## Exercise 6 - A publication figure from scratch (Hard)

1. Write a `make_panel(df, country_name)` function that draws `gdpPercap` (y) versus `year` (x) as a line for one country, with `scale_y_log10()` and a small title.
2. Build the four panels for `c("Kenya", "Ghana", "Senegal", "South Africa")` and combine them as `(a | b) / (c | d)` with patchwork.
3. Add `tag_levels = "A"`, an overall title, and the caption `"Source: gapminder.org data compiled by Jennifer Bryan."` via `plot_annotation()`.
4. Apply one theme to all panels with `&`: bold plot tags and no minor gridlines.
5. Save to `file.path("outputs", "four_country_gdp_trend.png")` with `width = 8`, `height = 6`, `dpi = 300`, print `list.files("outputs")`, and add one sentence describing the trend you see.
