# Module 17 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Set up with the lesson loaders, then keep every figure you save under `outputs/`:

```r
library(tidyverse)
source(file.path("data", "gapminder", "load_data.R"))
```

## Exercise 1 - Mapping or setting? (Easy)

1. Filter gapminder to 2007 and build two scatterplots of `pop` (y) against `lifeExp` (x): in the first, map `color = continent` inside `aes()`; in the second, set `color = "grey40"` outside `aes()`.
2. State in one sentence which version shows a legend, and why.
3. Add a third version with `size = pop` mapped, and describe in one sentence what the new legend communicates.

## Exercise 2 - The Kenya line, restyled (Easy)

1. Rebuild the Kenya life expectancy line with a color of your choice and `linewidth = 1.5`.
2. Add `labs()` with your own title, subtitle, x label, y label, and caption.
3. Save it with `ggsave()` to `file.path("outputs", "ex2_kenya_lifeexp.png")` at 300 dpi, passing `plot =` explicitly.

## Exercise 3 - A bar chart of cash recipients (Medium)

1. From the deduplicated binti export, count the households that received cash per county (filter on `early_action_cash_received == "yes"` before counting).
2. Draw the counts with `geom_col()` and a single fixed `fill` color.
3. Add `labs()` (including `x = NULL`) and `scale_y_continuous(labels = scales::label_comma())`.

## Exercise 4 - Binwidths tell different stories (Medium)

1. Plot a histogram of `displacement_days` from the binti survey with `binwidth = 1`.
2. Redraw it with `binwidth = 5`.
3. Write one sentence on what each binwidth emphasizes about the same variable.

## Exercise 5 - Faceted boxplots (Medium)

1. Filter gapminder to the years 1952 and 2007, and boxplot `lifeExp` by year, mapping `x = factor(year)` so the two years sit on the x-axis.
2. Facet the plot by `continent` with `facet_wrap(~ continent)`.
3. Compute the change in mean `lifeExp` per continent between 1952 and 2007 in one summarised table, and print it.

## Exercise 6 - Log scales (Medium)

1. Scatterplot the 2007 gapminder countries with `gdpPercap` on x and `pop` on y, adding `scale_x_log10()` and `scale_y_continuous(labels = scales::label_comma())`.
2. Add `labs()` with a title and axis labels.
3. Write one sentence explaining why the log10 scale suits `gdpPercap` (recall the skew you measured in Module 16).

## Exercise 7 - A publication-ready figure (Hard)

1. Rebuild the Figure 1 scatter: 2007 gapminder, `x = gdpPercap`, `y = lifeExp`, `color = continent`, `size = pop`, `alpha = 0.7`, plus `scale_x_log10()`.
2. Add `labs()` with a title, subtitle, axis labels, and a one-sentence caption that states the pattern in words.
3. Apply `theme_minimal()` and at least two `theme()` tweaks (for example a bold title and a repositioned legend).
4. Save the finished object with `ggsave()` to `file.path("outputs", "ex7_publication_figure.png")` at width 8, height 6, dpi 300, passing `plot =` explicitly.
5. Store the plot in an object before saving, so the file and the object cannot drift apart.
