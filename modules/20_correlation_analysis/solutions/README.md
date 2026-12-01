# Module 20 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(ggplot2)
library(dplyr)
library(tidyr)
library(readr)

source(file.path("data", "gapminder", "load_data.R"))
binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
gap_2007 <- gapminder |> filter(year == 2007)
```

## Exercise 1 - First correlations

```r
cor(binti$respondent_age, binti$household_size, use = "complete.obs")
cov(binti$respondent_age, binti$household_size, use = "complete.obs")
```

The correlation's sign tells the direction (older respondents tending toward larger or smaller households) and its distance from 0 tells the strength. Covariance is correlation multiplied by both standard deviations, so its size depends on the units of the two variables; that is why you can compare r values across pairs of variables but never raw covariances.

## Exercise 2 - Pearson versus Spearman

```r
cor(gap_2007$gdpPercap, gap_2007$lifeExp, method = "pearson")
cor(gap_2007$gdpPercap, gap_2007$lifeExp, method = "spearman")

cor(binti$respondent_age, binti$displacement_days, use = "complete.obs",
    method = "pearson")
cor(binti$respondent_age, binti$displacement_days, use = "complete.obs",
    method = "spearman")
```

Compare the printed values within each pair. The Pearson-Spearman gap is usually widest for the income pair, because gdpPercap is strongly right-skewed and a few very rich countries pull the Pearson value while leaving the rank-based Spearman value untouched.

## Exercise 3 - cor.test() and reporting

```r
ct <- cor.test(gap_2007$lifeExp, log10(gap_2007$gdpPercap))
ct

ct$estimate
ct$p.value
ct$conf.int
```

A complete reporting sentence reads, with your printed numbers inserted: "In 2007, national life expectancy was positively associated with GDP per capita on the log10 income scale across 142 countries (Pearson r = <estimate>, 95% CI <low> to <high>, p < 0.001)." Naming the scale matters, because the raw-scale and log-scale correlations are different summaries of the same scatter.

## Exercise 4 - Outlier stress test

```r
base_x <- 1:10
base_y <- 2 * base_x + c(0.1, -0.1, 0.2, -0.2, 0.1, -0.1, 0.2, -0.2, 0.1, 0.3)

cor(base_x, base_y, method = "pearson")    # essentially 1: near-perfect line
cor(base_x, base_y, method = "spearman")   # 1: ranks perfectly ordered

x2 <- c(base_x, 10)
y2 <- c(base_y, 60)

cor(x2, y2, method = "pearson")
cor(x2, y2, method = "spearman")

ggplot(data.frame(x = x2, y = y2), aes(x, y)) +
  geom_point() +
  geom_smooth(method = "lm") +
  labs(x = "x", y = "y", title = "One point, one lever arm")
```

The Pearson value drops noticeably while the Spearman value barely moves, because the added point changes the raw distances that Pearson feeds on but changes only one rank. The scatter plot shows the same story: the single high point tilts the regression line toward itself.

## Exercise 5 - Correlation heatmap

```r
numeric_cols <- c("respondent_age", "household_size", "girls_enrolled",
                  "lead_time_hours", "cash_amount_kes", "displacement_days",
                  "asset_loss_kes", "school_materials_lost")

cor_mat <- cor(binti[numeric_cols], use = "pairwise.complete.obs")

cor_long <- data.frame(var1 = rownames(cor_mat), cor_mat, check.names = FALSE) |>
  pivot_longer(-var1, names_to = "var2", values_to = "r")

cor_heatmap <- ggplot(cor_long, aes(var1, var2, fill = r)) +
  geom_tile(color = "white") +
  scale_fill_gradient2(low = "#B2182B", mid = "white", high = "#2166AC",
                       midpoint = 0, limits = c(-1, 1)) +
  labs(x = NULL, y = NULL, fill = "r") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

cor_heatmap
```

The deepest blue cell off the diagonal is your strongest positive pair and the deepest red cell your strongest negative pair; name the two variables in your comment. Remember the matrix is symmetric, so each pair appears twice, and the diagonal of 1s carries no information.

## Exercise 6 - Within-continent correlations

```r
gap_2007 |>
  group_by(continent) |>
  summarise(
    n     = n(),
    r_raw = cor(gdpPercap, lifeExp),
    r_log = cor(log10(gdpPercap), lifeExp)
  )

cor(gap_2007$gdpPercap, gap_2007$lifeExp)
cor(log10(gap_2007$gdpPercap), gap_2007$lifeExp)
```

Oceania's `n = 2` means its r joins exactly two points: any two distinct points have a perfect correlation of 1 or -1, so the number is mathematically forced and substantively empty. Trust the within-continent r values only where `n` is comfortable, and compare them with the pooled values to see how much of the pooled association comes from differences between continents rather than within them.

## Exercise 7 - Range restriction and causal writing

```r
cor(gap_2007$gdpPercap, gap_2007$lifeExp)

gap_2007 |>
  filter(gdpPercap < median(gdpPercap)) |>
  summarise(r_low = cor(gdpPercap, lifeExp))

gap_2007 |>
  filter(gdpPercap >= median(gdpPercap)) |>
  summarise(r_high = cor(gdpPercap, lifeExp))
```

Range restriction in plain language: the pooled correlation feeds on the full contrast between poor and rich countries, so slicing the sample into narrower income bands removes most of that contrast and the r values shrink. Your three-sentence causal comment should name a specific pair from the heatmap, propose one confounder that plausibly drives both variables (for example, overall household resources standing behind both cash receipts and asset values), and close by stating that a correlation, however strong, cannot by itself separate that confounded story from a direct effect; Module 21's regression adds adjustment, still not proof.

## Where to go next

Tick Module 20 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 21.
