# Module 17 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Mapping or setting? (Easy)

```r
library(tidyverse)
source(file.path("data", "gapminder", "load_data.R"))

gapminder_2007 <- gapminder |> filter(year == 2007)

ggplot(gapminder_2007, aes(x = lifeExp, y = pop, color = continent)) +
  geom_point()

ggplot(gapminder_2007, aes(x = lifeExp, y = pop)) +
  geom_point(color = "grey40")

ggplot(gapminder_2007, aes(x = lifeExp, y = pop, size = pop)) +
  geom_point()
```

The first version shows a legend because `color = continent` maps a variable: ggplot2 assigns one color per continent and must explain its choices. The second shows none, because `color = "grey40"` outside `aes()` sets a constant that needs no explanation. In the third version the size legend communicates that larger dots mean more people.

## Exercise 2 - The Kenya line, restyled (Easy)

```r
kenya <- gapminder |> filter(country == "Kenya")

p_kenya <- ggplot(kenya, aes(x = year, y = lifeExp)) +
  geom_line(linewidth = 1.5, color = "darkorange3") +
  geom_point(size = 2) +
  labs(
    title = "Kenya's life expectancy across 12 survey years",
    subtitle = "1952-2007, one observation every five years",
    x = "Survey year",
    y = "Life expectancy at birth (years)",
    caption = "Source: Gapminder data bundled with this course"
  )
p_kenya

dir.create("outputs", showWarnings = FALSE)
ggsave(
  file.path("outputs", "ex2_kenya_lifeexp.png"),
  plot = p_kenya,
  width = 7, height = 5, dpi = 300
)
```

`linewidth` (not `size`) is the correct aesthetic for line thickness, and passing `plot = p_kenya` guarantees the file matches the object you inspected rather than whatever happened to be plotted last.

## Exercise 3 - A bar chart of cash recipients (Medium)

```r
library(tidyverse)

binti_raw <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
survey <- binti_raw |> filter(!duplicated(submission_id))

cash_by_county <- survey |>
  filter(early_action_cash_received == "yes") |>
  count(county, name = "cash_households")
cash_by_county

p_cash <- ggplot(cash_by_county, aes(x = county, y = cash_households)) +
  geom_col(fill = "steelblue") +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    title = "Households that received early-action cash, by county",
    x = NULL,
    y = "Cash recipient households"
  )
p_cash
```

Filtering before counting keeps the counting logic in dplyr where it can be checked, and `geom_col()` then draws exactly the computed values. `label_comma()` costs one argument now and saves confusion the day the axis carries KES amounts or population figures.

## Exercise 4 - Binwidths tell different stories (Medium)

```r
library(tidyverse)

binti_raw <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
survey <- binti_raw |> filter(!duplicated(submission_id))

ggplot(survey, aes(x = displacement_days)) +
  geom_histogram(binwidth = 1, fill = "steelblue", color = "white")

ggplot(survey, aes(x = displacement_days)) +
  geom_histogram(binwidth = 5, fill = "steelblue", color = "white")
```

The one-day binwidth emphasizes the exact counts per day, which suits a small whole-number variable where individual days matter; the five-day binwidth emphasizes the overall shape at the cost of merging distinct days into single bars. Neither is wrong; the honest choice is the one you state in your caption.

## Exercise 5 - Faceted boxplots (Medium)

```r
library(tidyverse)
source(file.path("data", "gapminder", "load_data.R"))

two_years <- gapminder |> filter(year %in% c(1952, 2007))

ggplot(two_years, aes(x = factor(year), y = lifeExp)) +
  geom_boxplot() +
  facet_wrap(~ continent)

life_exp_change <- two_years |>
  group_by(continent, year) |>
  summarise(mean_life_exp = mean(lifeExp), .groups = "drop") |>
  pivot_wider(
    names_from = year,
    values_from = mean_life_exp,
    names_prefix = "mean_"
  ) |>
  mutate(change = mean_2007 - mean_1952)
life_exp_change
```

`factor(year)` treats the survey years as two categories so `geom_boxplot()` draws one box per year, and the facets keep continents comparable on shared scales. The summarised table pairs each faceted picture with the exact numbers behind it; the pivot from Module 15 lines the two years up so the change is one subtraction.

## Exercise 6 - Log scales (Medium)

```r
library(tidyverse)
source(file.path("data", "gapminder", "load_data.R"))

gapminder_2007 <- gapminder |> filter(year == 2007)

p_pop <- ggplot(gapminder_2007, aes(x = gdpPercap, y = pop)) +
  geom_point() +
  scale_x_log10() +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    title = "Population against GDP per capita in 2007",
    x = "GDP per capita, US dollars (log10 scale)",
    y = "Population"
  )
p_pop
```

Module 16 measured a large mean-minus-median gap in 2007 gdpPercap, the numeric signature of right skew: a few very wealthy economies stretch the raw axis so most countries bunch at the left edge. The log10 scale compresses the stretched tail and spreads the bunched mass, which is why it is the default lens for money variables.

## Exercise 7 - A publication-ready figure (Hard)

```r
library(tidyverse)
source(file.path("data", "gapminder", "load_data.R"))

gapminder_2007 <- gapminder |> filter(year == 2007)

p_ex7 <- ggplot(
  gapminder_2007,
  aes(x = gdpPercap, y = lifeExp, color = continent, size = pop)
) +
  geom_point(alpha = 0.7) +
  scale_x_log10() +
  labs(
    title = "Wealthier countries live longer",
    subtitle = "142 countries in 2007; dot size shows population",
    x = "GDP per capita, US dollars (log10 scale)",
    y = "Life expectancy at birth (years)",
    caption = "The pattern rises steeply at low incomes and flattens at high incomes. Source: Gapminder data bundled with this course."
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "bottom"
  )
p_ex7

dir.create("outputs", showWarnings = FALSE)
ggsave(
  file.path("outputs", "ex7_publication_figure.png"),
  plot = p_ex7,
  width = 8, height = 6, dpi = 300
)
```

Storing the finished object in `p_ex7` before saving means the figure you inspected is exactly the figure on disk. The caption states the pattern in words so the figure survives being read without a presenter, which is the practical test of publication readiness.

## Where to go next

Tick Module 17 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 18.
