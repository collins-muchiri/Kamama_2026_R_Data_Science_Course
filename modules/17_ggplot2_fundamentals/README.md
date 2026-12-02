# Module 17 - Data visualization I: ggplot2 fundamentals

**Estimated time:** 3-6 hours
**Prerequisites:** Module 16 (Exploratory data analysis (EDA))
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Name the components of the grammar of graphics and assemble them into a ggplot2 call.
2. Distinguish mapping (inside `aes()`) from setting (outside `aes()`) and predict the visual result of each.
3. Choose geoms deliberately: `geom_point()`, `geom_line()`, `geom_col()`, `geom_histogram()`, `geom_boxplot()`, and `geom_smooth()`.
4. Title and annotate plots with `labs()`.
5. Rescale axes with `scale_y_continuous()` plus `scales::label_comma()` and `scale_x_log10()`.
6. Split plots with `facet_wrap()` and restyle them with `theme_minimal()` plus a first `theme()` tweak.
7. Save finished plots with `ggsave()` under `outputs/`.

## 1. The grammar of graphics

ggplot2 builds every figure from the same short list of parts:

- **Data**: the tidy table being plotted.
- **Aesthetics**: which variables play which visual roles, declared inside `aes()`.
- **Geoms**: the marks that carry the data, such as points, lines, or bars.
- **Scales**: how data values become axis positions, colors, or sizes.
- **Facets**: splitting one plot into panels by a variable.
- **Theme**: everything that controls appearance but not the data.

Assemble them with the `+` operator, one layer at a time:

```r
library(tidyverse)
source(file.path("data", "gapminder", "load_data.R"))

gapminder_2007 <- gapminder |> filter(year == 2007)

ggplot(data = gapminder_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point()
```

`ggplot(data, aes(...))` lays the foundation, and each `geom_*()` adds a layer on top. Because plots are R objects, you can store them, extend them, and print them later.

## 2. Mapping versus setting

The single most common beginner mistake is putting a constant inside `aes()`. Mapping connects a *variable* to a visual role; setting gives *every mark* the same fixed property.

```r
p_mapped <- ggplot(gapminder_2007, aes(x = gdpPercap, y = lifeExp, color = continent)) +
  geom_point()
p_mapped
#> a legend appears: color now carries information from the data

p_set <- ggplot(gapminder_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point(color = "grey40")
p_set
#> every point is the same grey: a constant, not a mapping
```

The rule: `color = continent` inside `aes()` maps a variable, and one color per continent follows automatically; `color = "grey40"` outside `aes()` sets a constant for all points. The same logic applies to `size`, `fill`, and `linewidth`.

## 3. Geoms for relationships: geom_point() and geom_smooth()

Scatterplots answer "do these two variables move together?", and the Module 16 tour of gapminder becomes Figure 1 of this course. Here is the full version, with continent mapped to color and population mapped to size:

```r
p_scatter <- ggplot(
  gapminder_2007,
  aes(x = gdpPercap, y = lifeExp, color = continent, size = pop)
) +
  geom_point(alpha = 0.7)
p_scatter
```

`alpha = 0.7` keeps overlapping points readable. To see the trend rather than the cloud, add a smoother:

```r
ggplot(gapminder_2007, aes(x = gdpPercap, y = lifeExp)) +
  geom_point(color = "grey40") +
  geom_smooth()
#> ggplot2 prints a message about the smoothing method; that is normal
```

The shaded band around the curve is the uncertainty of the smooth, a visual reminder that a trend line is an estimate, not a fact.

## 4. Geoms for time: geom_line()

When the x-axis is time and order matters, connect the points with a line. Kenya has one row per survey year in gapminder, which makes it a clean teaching case:

```r
kenya <- gapminder |> filter(country == "Kenya")
nrow(kenya)
#> [1] 12

p_kenya <- ggplot(kenya, aes(x = year, y = lifeExp)) +
  geom_line(linewidth = 1, color = "forestgreen") +
  geom_point(size = 2)
p_kenya
```

Twelve rows, twelve years, one line. Note that lines take `linewidth`, not `size`; `size` on a line layer is a deprecated older spelling and will eventually stop working. Pairing `geom_line()` with `geom_point()` shows both the trend and the individual survey years.

## 5. Geoms for amounts and distributions: geom_col(), geom_histogram(), geom_boxplot()

`geom_col()` draws bar heights from values you have already computed - here, warned households per county from the binti survey:

```r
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
```

The division of labor matters: `geom_col()` draws the heights you computed with dplyr, while `geom_bar()` would count rows itself. Computing first keeps the counting logic visible and testable.

Histograms and boxplots come straight from Module 16, now with fills under your control:

```r
ggplot(survey, aes(x = respondent_age)) +
  geom_histogram(binwidth = 5, fill = "steelblue", color = "white")

ggplot(survey, aes(x = county, y = displacement_days)) +
  geom_boxplot(fill = "lightblue")
```

## 6. Labels: labs()

A figure that needs the console open to be understood is not finished. `labs()` attaches the words:

```r
p_kenya <- p_kenya +
  labs(
    title = "Life expectancy in Kenya has climbed since 1952",
    subtitle = "One observation per survey year, 1952-2007",
    x = "Survey year",
    y = "Life expectancy at birth (years)",
    caption = "Source: Gapminder data bundled with this course"
  )
p_kenya
```

Title for the finding, subtitle for the context, axis labels in the units a reader would say out loud, and a caption for the source. The default column names (`year`, `lifeExp`) are for code; the labels are for people.

## 7. Scales: scale_x_log10() and label_comma()

Scales translate data into visuals and are named after the aesthetic they control. Two you will use constantly:

Module 16 found that gdpPercap is strongly right-skewed, and `scale_x_log10()` is the fix:

```r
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
```

`label_comma()` adds thousands separators to axis numbers - a small thing on the bar chart's counts, and indispensable once the axis carries populations or KES amounts:

```r
p_bar_final <- p_bar +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    title = "Households that received an early warning, by county",
    x = NULL,
    y = "Warned households"
  )
p_bar_final
```

`scale_y_continuous()` controls the y axis continuously, and `labels =` hands it a labeling function. Setting `x = NULL` drops a redundant axis title when the subtitle already says everything.

## 8. Facets and themes

`facet_wrap()` splits one plot into panels, one per level of a variable, with shared scales for honest comparison:

```r
p_scatter_final + facet_wrap(~ continent)
#> Oceania's panel holds two points - Australia and New Zealand
```

Compare the faceted view with the single-plot version: facets trade density for clarity, which is usually the right trade when one continent's points hide another's.

Themes restyle everything that is not data. `theme_minimal()` removes chart junk, and `theme()` applies targeted tweaks:

```r
p_final <- p_scatter_final +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )
p_final
```

Each `theme()` argument targets one element, and `element_text()` describes its typography. Start from a complete theme like `theme_minimal()`, then override only what needs overriding.

## 9. Saving plots with ggsave()

A plot object is reusable: store it, extend it, and write it to disk.

```r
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
```

`ggsave()` writes the last plot by default, so always pass `plot =` explicitly; `width` and `height` are in inches, and `dpi = 300` gives print-quality output. The saved files land in `outputs/` alongside your cleaned data, ready for a report.

## Key Takeaways

- Every ggplot2 figure is data, aesthetics, geoms, scales, facets, and theme, assembled with `+`.
- Inside `aes()` means mapping a variable; outside `aes()` means setting a constant. Confusing the two is the most common plotting bug.
- Pick geoms by question: points for relationships, lines for time, columns for computed amounts, histograms and boxplots for distributions, smooths for trends with their uncertainty.
- `labs()` gives every figure a title, subtitle, axis labels, and source; default column names are for code, labels are for people.
- `scale_x_log10()` tames skewed money variables, and `scales::label_comma()` keeps big axis numbers readable; lines use `linewidth`, never `size`.
- `facet_wrap()` splits by a variable, `theme_minimal()` plus `theme()` restyles, and `ggsave()` with an explicit `plot =` writes the finished figure to `outputs/`.

## Checklist before Module 18

- [ ] I ran `17_ggplot2_basics.R` top to bottom and `outputs/fig_gapminder_2007.png` exists.
- [ ] I can explain mapping versus setting with a color example, in one sentence each.
- [ ] I can name all six geoms from this module and the question each one answers.
- [ ] I can build a plot with `labs()`, a log10 x-axis, `facet_wrap()`, `theme_minimal()`, and a `theme()` tweak.
- [ ] I can save a stored plot object with `ggsave()` at 300 dpi.

**Next:** Module 18 - Data visualization II: customization and multi-panel figures, where today's fundamentals grow into polished, publication-ready graphics.

## Free YouTube video and hands-on practice

Open the [free Module 17 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-17-ggplot2-fundamentals). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
