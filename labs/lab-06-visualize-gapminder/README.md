# Lab 06 - Visualize gapminder

Supports Module 17 (ggplot2 fundamentals) and Module 18 (customization).
Estimated time: 75-90 minutes.

## The story

Three figures, one dataset. The 2007 scatter asks "is money health?" - and
shows why the x axis must be logged to see the answer. The Kenya line asks
"what happened here since independence?" (Kenya appears 12 times, once per
survey year 1952-2007). The continent bar chart asks "who is ahead in 2007?",
with a sorting trick so the bars read at a glance.

## What you will practice

- Building each figure layer by layer: data, `aes()`, geoms, scales
- `scale_x_log10()` for right-skewed income data
- `linewidth` (not `size`) for line thickness in modern ggplot2
- `fct_reorder()` to sort bars by value rather than alphabetically
- `labs()` for titles, subtitles, axis labels, and a source caption
- Saving with `ggsave()` into outputs/ at publication-friendly dimensions

## The data

Load gapminder with `source(file.path("data", "gapminder", "load_data.R"))`
from the course project root. Filter to `year == 2007` for the scatter and
the bar chart, and to `country == "Kenya"` (12 rows) for the line. Cite the
data source in the captions: the gapminder dataset, from gapminder.org,
compiled by Jennifer Bryan.

## Tasks

1. **Scatter.** Plot `lifeExp` against `gdpPercap` for 2007, one point per
   country, colored by continent, with `scale_x_log10()`. Give it a title, a
   subtitle that mentions the log scale, axis labels with units, and the
   source caption. Save to `outputs/gapminder_2007_scatter.png`.
2. **Kenya line.** Plot Kenya's `lifeExp` against `year` with `geom_line()`
   (set `linewidth = 1.2`) plus `geom_point()`. Save to
   `outputs/kenya_lifeexp_line.png` with full `labs()`, caption included.
3. **Sorted bars.** Summarize mean `lifeExp` per continent in 2007, then
   draw `geom_col(fill = "steelblue")` with the x axis ordered by
   `fct_reorder(continent, mean_life_exp)` - a constant fill means no
   redundant legend. Save to
   `outputs/continent_lifeexp_bar_2007.png`.
4. **Verify.** Run `list.files("outputs")` and confirm the three PNG files
   exist.

## Hints

- Module 17 builds the grammar in order: data, aesthetics, geoms, then
  scales and facets. Module 18 covers `labs()`, themes, and the caption.
- `color = continent` belongs inside `aes()` because it maps data to
  visuals; `linewidth = 1.2` and `fill = "steelblue"` belong outside because
  they are constants.
- `ggsave()` writes the last printed plot by default; passing `plot =`
  explicitly makes the save independent of what you printed last.

## Starter and solution

Work through the numbered `# TODO` markers in `starter.R` top to bottom.
Open `solution.R` only after you have attempted the step, and compare with
the `#>` comments, which show the expected printed output.

## Expected output

- Three saved PNG files inside outputs/, each with a title, labeled axes
  with units, and the source caption.
- The scatter shows five continent colors and the characteristic curve that
  straightens out once income is logged.
- The Kenya line has 12 points connected by one smooth line.
- The bar chart has five bars ordered by value rather than alphabetically -
  the ordering is the point.

## Self-check questions

1. Why does `scale_x_log10()` make the 2007 relationship readable, and what
   happens to the point cloud when you remove it?
2. `color = continent` sits inside `aes()`, but `linewidth = 1.2` sits
   outside. Why?
3. What exactly does `fct_reorder()` change, and how would you reverse the
   resulting order?
4. What do the `width`, `height`, and `dpi` arguments of `ggsave()` control,
   and why do the files live in outputs/?
