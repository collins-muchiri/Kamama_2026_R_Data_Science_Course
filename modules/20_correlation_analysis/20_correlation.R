# ============================================================
# Module 20 - Correlation analysis
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("ggplot2")     # run once, first time only
library(ggplot2)
# install.packages("dplyr")       # run once, first time only
library(dplyr)
# install.packages("tidyr")       # run once, first time only
library(tidyr)

# ---- 1. Setup: packages and data --------------------------

source(file.path("data", "gapminder", "load_data.R"))

gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)    # 142: one row per country

# ---- 2. Covariance and correlation: cov() and cor() -------

hours <- c(2, 4, 6, 8, 10)
score <- c(50, 55, 65, 70, 80)
cov(hours, score)    # 37.5: units are hours times points
cor(hours, score)    # 0.9934: unit-free, always between -1 and 1

# On real data: 2007 life expectancy and GDP per capita
cor(gap_2007$lifeExp, gap_2007$gdpPercap)

# cor() on several columns at once returns a matrix
gap_2007 |>
  select(lifeExp, pop, gdpPercap) |>
  cor()

gap_2007 |>
  select(lifeExp, pop, gdpPercap) |>
  cov()   # same shape, but the entries mix incompatible units

# ---- 3. Pearson versus Spearman ---------------------------

# Pearson measures LINEAR association on raw values; Spearman
# correlates the RANKS, so it resists outliers and detects any
# monotonic (consistently rising or falling) pattern.

x <- 1:10
y_outlier <- 2 * x + c(0, 0, 0, 0, 0, 0, 0, 0, 0, 25)  # one extreme value
cor(x, y_outlier, method = "pearson")     # 0.834: dragged down by the outlier
cor(x, y_outlier, method = "spearman")    # 1: the ranks are still perfectly ordered

y_curve <- 2^x    # perfectly monotonic but strongly curved
cor(x, y_curve, method = "pearson")     # below 1: the pattern is not linear
cor(x, y_curve, method = "spearman")    # 1: perfectly monotonic

# Both methods on the right-skewed 2007 income data
cor(gap_2007$gdpPercap, gap_2007$lifeExp, method = "pearson")
cor(gap_2007$gdpPercap, gap_2007$lifeExp, method = "spearman")
# compare the two printed values: ranks remove the leverage of
# the very largest incomes

# ---- 4. Inside cor.test() ---------------------------------

ct <- cor.test(gap_2007$lifeExp, gap_2007$gdpPercap)
ct

ct$estimate     # r, the correlation estimate
ct$statistic    # the t statistic behind the test
ct$parameter    # degrees of freedom: 140 = 142 countries - 2
ct$p.value      # chance of |r| this large if the true correlation were 0
ct$conf.int     # 95% confidence interval for the true correlation

# The rank-based version of the test
cor.test(gap_2007$gdpPercap, gap_2007$lifeExp, method = "spearman")

# Reporting template (fill the slots from your own output):
# "In 2007, national life expectancy was positively associated with
#  GDP per capita across 142 countries (Pearson r = <estimate>,
#  95% CI <low> to <high>, p < 0.001)."

# ---- 5. Visualizing relationships -------------------------

ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  scale_x_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy",
       title = "One straight-line summary")

ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "loess") +
  scale_x_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy",
       title = "A flexible local summary (loess)")

# Without the log transform, the straight-line summary bends
ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  labs(x = "GDP per capita", y = "Life expectancy")

# ---- 6. A correlation matrix as a heatmap -----------------

gap_num <- gapminder |> select(year, lifeExp, pop, gdpPercap)
cor_mat <- cor(gap_num)
cor_mat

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

# ---- 7. Transforming before correlating -------------------

cor(gap_2007$gdpPercap, gap_2007$lifeExp)            # raw scale
cor(log10(gap_2007$gdpPercap), gap_2007$lifeExp)     # log10 scale
# compare the two printed values, then compare the two scatters

ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  labs(x = "GDP per capita", y = "Life expectancy")

ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  scale_x_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy")

# ---- 8. Correlations within groups ------------------------

gap_2007 |>
  group_by(continent) |>
  summarise(
    n     = n(),
    r_raw = cor(gdpPercap, lifeExp),
    r_log = cor(log10(gdpPercap), lifeExp)
  )
# Oceania has only n = 2 countries (Australia and New Zealand),
# so its r is a two-point line and carries no information

# ---- 9. Cautions: confounding, restriction, aggregation ----

# (a) Confounding: pooling continents mixes baselines together.
# Continent (a bundle of development-level factors) shapes both
# income and life expectancy.
afr_2007 <- gap_2007 |> filter(continent == "Africa")
cor(afr_2007$gdpPercap, afr_2007$lifeExp)     # within Africa only
cor(gap_2007$gdpPercap, gap_2007$lifeExp)     # pooled across continents

# Classic non-data example: among schoolchildren, shoe size
# correlates with reading skill, because age drives both.

# (b) Range restriction: a narrower range weakens r
q75  <- quantile(gap_2007$gdpPercap, 0.75)
rich <- gap_2007 |> filter(gdpPercap >= q75)
cor(rich$gdpPercap, rich$lifeExp)

# (c) Aggregated data: averages correlate differently than
# individual observations
continent_means <- gap_2007 |>
  group_by(continent) |>
  summarise(mean_gdp = mean(gdpPercap), mean_life = mean(lifeExp))

cor(continent_means$mean_gdp, continent_means$mean_life)
# a correlation of 5 continent averages, not of 142 countries

# Save the heatmap for your notes
dir.create("outputs", showWarnings = FALSE)
ggsave(
  file.path("outputs", "gapminder_correlation_heatmap.png"),
  plot = cor_heatmap,
  width = 6, height = 5, dpi = 300
)
# -> a 1800 x 1500 pixel PNG (6 x 5 inches at 300 dpi)

# Done. Tick Module 20 in PROGRESS.md and move to the exercises.
