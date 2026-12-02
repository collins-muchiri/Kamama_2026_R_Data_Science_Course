# Module 18 - Data visualization II: customization and multi-panel figures

**Estimated time:** 3-6 hours
**Prerequisites:** Module 17 (Data visualization I: ggplot2 fundamentals)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Rescale and relabel axes with `scale_x_log10()`, `scale_y_log10()`, and the label helpers from the scales package (`scales::label_comma()`, `scales::label_percent()`).
2. Choose deliberate color systems with `scale_color_manual()`, `scale_color_brewer()`, `scale_color_viridis_d()`, and `scale_fill_viridis_c()`.
3. Reorder categorical bars by a computed value with `forcats::fct_reorder()` and rebalance long labels with `coord_flip()`.
4. Arrange grouped bars with position adjustments such as `position_dodge()`.
5. Build small-multiple displays with `facet_wrap()` (including `scales = "free_y"`) and `facet_grid()`.
6. Compose a tagged, titled multi-panel figure with patchwork and cite data sources in figure captions.
7. Apply built-in and custom themes, add text and annotations with `geom_text()` and `annotate()`, and export publication-quality files with `ggsave()`.

## 1. Setup: packages and data

Module 17 taught you to build plots quickly with ggplot2 defaults. This module teaches you to finish them: controlling scales, colors, ordering, panels, themes, text, and export. We continue with the two datasets used throughout the course: the `gapminder` data frame of country-year indicators (1704 rows and 6 columns, 142 countries, 5 continents, 1952-2007 in 5-year steps, no missing values) and the binti-rising synthetic household survey created for this course.

```r
# install.packages("ggplot2")    # installed in earlier modules
library(ggplot2)
# install.packages("dplyr")
library(dplyr)
# install.packages("readr")
library(readr)
# install.packages("forcats")
library(forcats)
# install.packages("scales")
library(scales)
# install.packages("patchwork")
library(patchwork)

source(file.path("data", "gapminder", "load_data.R"))
binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

dim(gapminder)                    # 1704 6
n_distinct(gapminder$country)     # 142
n_distinct(gapminder$continent)   # 5

gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)                    # 142, one row per country
```

## 2. Scales deep dive: log axes and formatted labels

Scales map data values to visual properties. ggplot2 picks sensible defaults, but defaults often hide structure. Two families matter most in practice: position scales for the axes, and the label functions from the scales package that format the numbers those axes print.

The most important position scale for our data is the logarithm. Income-type variables are right-skewed: a handful of very large values stretches the axis and crowds everything else to the left. Taking `log10` spreads values across decades and often reveals an almost straight-line relationship.

```r
# On a linear axis, most countries crowd the left edge
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.4) +
  labs(x = "GDP per capita", y = "Life expectancy")

# The same points on a log10 x-axis
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.4) +
  scale_x_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy")

# scale_y_log10() works identically for skewed y variables
ggplot(gap_2007, aes(gdpPercap, pop)) +
  geom_point(alpha = 0.4) +
  scale_x_log10() +
  scale_y_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Population (log10 scale)")
```

The scales package also formats the tick labels themselves. `scales::label_comma()` adds thousands separators to large counts such as population; `scales::label_percent()` converts proportions such as 0.62 into "62%".

```r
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

# Proportion of households with at least one girl enrolled, per county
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
```

## 3. Color systems you can defend

Default colors are fine for exploring on your own, but figures for reports and publications deserve a color system chosen on purpose. Four workhorses cover almost every need:

- `scale_color_manual()`: you name a hex value for every level. Use it when colors must match a brand, a report, or prior figures. The vector must be **named** with the exact level values, and must cover every level present in the data.
- `scale_color_brewer()`: palettes from ColorBrewer, designed for print and maps.
- `scale_color_viridis_d()`: the viridis palette for discrete (categorical) data; perceptually uniform and readable for color-vision-deficient readers.
- `scale_fill_viridis_c()`: the same idea for continuous fills, such as a two-dimensional histogram.

```r
# scale_color_manual(): one named hex per continent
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

# scale_color_brewer(): a print-friendly palette
ggplot(ea_2007, aes(gdpPercap, lifeExp, color = country)) +
  geom_point(size = 3) +
  scale_x_log10() +
  scale_color_brewer(palette = "Dark2")

# scale_color_viridis_d(): colorblind-safe discrete colors
ggplot(gap_2007, aes(gdpPercap, lifeExp, color = continent)) +
  geom_point() +
  scale_x_log10() +
  scale_color_viridis_d()

# scale_fill_viridis_c(): continuous fill for a 2-D histogram
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_bin_2d(bins = 20) +
  scale_x_log10() +
  scale_fill_viridis_c(option = "mako", direction = -1)
```

A useful habit: define palette vectors like `continent_hex` once at the top of an analysis script and reuse them in every figure, so the same category is always the same color.

## 4. Ordered and grouped bars: fct_reorder, coord_flip, and position_dodge

Bars sorted alphabetically usually bury the message. The factor-manipulation package forcats gives you `fct_reorder()`, which sorts a categorical variable by a numeric value you compute. Combined with `coord_flip()`, which swaps the x and y axes, it produces the horizontal ranked bar chart that is the workhorse of policy briefs.

```r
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

# Long category names? Put categories on x, values on y, then flip
ggplot(displacement_by_county,
       aes(fct_reorder(county, mean_days), mean_days)) +
  geom_col(fill = "#8338EC") +
  coord_flip() +
  labs(x = NULL, y = "Mean displacement days")
```

When a bar chart compares two groups side by side within each category, the groups can sit dodged (beside each other) or stacked (piled). The position adjustment controls this. `position_dodge()` is the one you will use most; `position_stack()` is the default for `geom_bar()`.

```r
# Dodged: compare genders within each county
ggplot(binti, aes(county, fill = respondent_gender)) +
  geom_bar(position = position_dodge(width = 0.9), width = 0.8) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    x = NULL, y = "Households surveyed", fill = "Respondent gender",
    caption = "Source: binti-rising synthetic export created for this course."
  )

# Stacked: emphasize the county totals
ggplot(binti, aes(county, fill = respondent_gender)) +
  geom_bar() +
  labs(x = NULL, y = "Households surveyed")
```

## 5. Faceting: facet_wrap and facet_grid

Faceting splits one plot into small multiples, one panel per group. `facet_wrap()` takes a single variable and flows panels into rows and columns; `facet_grid()` crosses two variables into rows and columns so you can compare along both dimensions at once.

```r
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
```

Use `scales = "free_y"` when group sizes differ so much that a shared axis makes small groups unreadable. Be careful: free scales make panels easier to read but break cross-panel comparison of magnitude, so say so in the caption when you use them.

## 6. Multi-panel figures with patchwork

Some figures are stories told across panels. The patchwork package lets you combine ggplot objects with arithmetic-like operators: `+` or `|` places panels side by side, `/` starts a new row, and parentheses control grouping. The flagship figure of this module is a 2-by-2 patchwork of life-expectancy lines for Kenya, Uganda, Tanzania, and Rwanda.

```r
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

# annotate() adds a drawing or a note on top of a panel:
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
```

Notice three pieces of craft in that figure: `tag_levels = "A"` labels the panels A, B, C, D so text can refer to them; the overall `title` and `caption` live in `plot_annotation()`, not in any single panel; and the annotation on the Rwanda panel tells the story the eye would otherwise miss.

## 7. Themes: built-ins and a custom theme

Themes control the non-data ink: backgrounds, gridlines, fonts, legend placement. Three built-ins cover most needs: `theme_bw()` (white panel with a border, good for reports), `theme_minimal()` (light and clean), and `theme_void()` (nothing but the data, good for maps and diagrams). You customize any theme by adding a `theme()` call with `element_text()`, `element_blank()`, and friends.

```r
base_plot <- ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(aes(color = continent), show.legend = FALSE) +
  scale_x_log10()

base_plot + theme_bw()       # white panel, gray border and gridlines
base_plot + theme_minimal()  # no border, light gridlines
base_plot + theme_void()     # nothing but the data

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
```

Wrapping your theme choices in a function means every figure in a report looks related, and changing house style later means editing one function.

## 8. Text and annotations on plots

Labels and notes turn a picture into an argument. `geom_text()` prints a text label for each row of data; `check_overlap = TRUE` quietly drops labels that would collide, which keeps crowded plots readable. `annotate()` adds standalone text, shapes, or reference marks at coordinates you choose.

```r
# Label every country; check_overlap drops the colliding labels
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.3) +
  scale_x_log10() +
  geom_text(aes(label = country), check_overlap = TRUE, size = 2.8) +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy")

# Shade and name a region worth noticing
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.4) +
  scale_x_log10() +
  annotate("rect", xmin = 200, xmax = 1000, ymin = 40, ymax = 80,
           fill = "#FFB703", alpha = 0.15) +
  annotate("text", x = 240, y = 76, hjust = 0, size = 3.2,
           label = "Low income, high life expectancy") +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy")
```

Captions are annotations too, and they carry an obligation: every figure you share should state where the data came from. In this course we cite "gapminder.org data compiled by Jennifer Bryan" for the gapminder data and "binti-rising synthetic export created for this course" for the survey, because the survey is synthetic teaching data, not real fieldwork.

```r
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
```

## 9. Saving figures with ggsave

`ggsave()` writes the last (or any named) plot to a file. Key arguments: `width` and `height` (in inches by default), `dpi` (dots per inch, for raster formats), and `device`, which is inferred from the file extension unless you set it yourself. Raster formats (PNG) are for web and slides; vector formats (PDF, SVG) are for print, because they stay sharp at any size.

```r
dir.create("outputs", showWarnings = FALSE)   # safe if the folder exists

# Device inferred from .png; 8 x 6 inches at 300 dpi
ggsave(
  file.path("outputs", "east_africa_life_expectancy.png"),
  plot = flagship,
  width = 8, height = 6, dpi = 300
)
# -> a 2400 x 1800 pixel PNG

# Set device explicitly when you want to be sure
ggsave(
  file.path("outputs", "mean_displacement_by_county.pdf"),
  plot = binti_plot,
  width = 8, height = 5, device = "pdf"
)

list.files("outputs")
```

The `scale` argument is a handy shortcut: `ggsave("fig.png", scale = 2)` doubles every dimension without touching your width and height settings.

## Key Takeaways

- Scales control both the geometry of an axis (`scale_x_log10()`, `scale_y_log10()`) and the formatting of its labels (`scales::label_comma()`, `scales::label_percent()`).
- Color should be a decision, not a default: named hex vectors for consistency, ColorBrewer for print, viridis for accessibility, on both color and fill aesthetics.
- `fct_reorder()` plus `coord_flip()` turns alphabetical bar charts into ranked stories; `position_dodge()` compares groups within categories.
- `facet_wrap()` makes small multiples from one variable; `facet_grid()` crosses two; `scales = "free_y"` trades comparability for readability.
- Patchwork composes panels with `|` and `/`, tags them with `tag_levels = "A"`, and takes figure-level titles and captions; `&` restyles all panels at once.
- Every shared figure needs a theme applied consistently, honest source information in its caption, and an export call to `outputs/` with explicit width, height, and dpi.

## Checklist before Module 19

- [ ] I can explain what a scale does and demonstrate a log10 axis plus a comma- or percent-formatted label scale.
- [ ] I reordered bars by a computed value with `fct_reorder()` and used `coord_flip()` on a plot with long labels.
- [ ] I built dodged grouped bars with `position_dodge()` and a faceted plot with `scales = "free_y"`.
- [ ] I assembled the 4-panel East Africa patchwork with tags, a title, and a caption, and saved it with `ggsave()` at 300 dpi.
- [ ] I defined and reused a custom theme function instead of restyling every plot by hand.
- [ ] I can state the data source in the caption of every figure I plan to share.

**Next:** Module 19 - Descriptive statistics and distributions, where the plots you can now customize become the visual side of numbers that summarize center, spread, and shape.

## Free YouTube video and hands-on practice

Open the [free Module 18 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-18-ggplot2-customization). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
