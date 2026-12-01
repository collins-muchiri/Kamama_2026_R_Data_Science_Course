# ggplot2 Cheatsheet

Every ggplot is built from layers on a data frame: mapping, geoms, scales, facets, and theme. Substitute your own data frame in the examples.

## The layer grammar

```r
ggplot(survey, aes(x = household_size, y = cash_amount_kes)) +
  geom_point() +
  labs(
    title = "Cash assistance by household size",
    x = "Household size",
    y = "Cash received (KES)",
    caption = "Source: synthetic Kobo household survey, 2026"
  )
```

## Mapping versus setting

| Code | Meaning |
|---|---|
| `aes(color = county)` | map color to a variable; ggplot2 picks colors and draws a legend |
| `color = "steelblue"` | set one fixed color for the whole layer |
| `aes(size = pop)` | map size to a variable |
| `size = 2` | set a fixed size |

Mappings go inside `aes()`; constants go outside it.

## Geoms

| Geom | Shows |
|---|---|
| `geom_point()` | scatterplot |
| `geom_line()` | lines, ordered by x |
| `geom_col()` | bar heights from values |
| `geom_bar()` | bar heights from counts |
| `geom_histogram()` | distribution of one numeric |
| `geom_boxplot()` | distribution by group |
| `geom_density()` | smooth distribution |
| `geom_smooth(method = "lm")` | fitted line with a band |
| `geom_jitter()` | points with a little noise |
| `geom_tile()` | heat-map grid |

## Scales

```r
scale_x_log10()                                        # log axis
scale_y_continuous(labels = scales::label_comma())     # 15,000
scale_y_continuous(labels = scales::label_percent())   # 42%
scale_color_brewer(palette = "Set2")                   # categorical colors
scale_x_continuous(breaks = seq(0, 100, 25))
```

## Facets

```r
facet_wrap(~ county)                     # one panel per county
facet_wrap(~ county, nrow = 2)
facet_grid(rows = vars(gender), cols = vars(county))
```

## Themes and polish

```r
theme_minimal()                          # or theme_bw(), theme_classic()
theme(
  legend.position = "bottom",
  plot.title = element_text(face = "bold")
)
coord_flip()
```

## Saving

```r
ggsave(
  here::here("outputs", "cash_by_county.png"),
  width = 6, height = 4, dpi = 300
)
```

---

Official function documentation: https://www.rdocumentation.org/ and the tidyverse style guide: https://style.tidyverse.org/
