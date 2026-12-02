# Module 20 - Correlation analysis

**Estimated time:** 3-6 hours
**Prerequisites:** Module 19 (Descriptive statistics and distributions)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Define covariance and correlation and compute both with `cov()` and `cor()`.
2. Choose between Pearson and Spearman correlations and justify the choice from the shape of the data.
3. Read every component of `cor.test()` output (estimate, p-value, confidence interval) and report a correlation in plain language.
4. Visualize a relationship with a scatter plot and `geom_smooth()` using both `method = "lm"` and `method = "loess"`.
5. Build a correlation matrix from selected numeric columns, reshape it to long form, and draw it as a `geom_tile()` heatmap.
6. Apply a `log10` transformation to a skewed predictor and re-examine the gdpPercap-lifeExp relationship in 2007.
7. Compute within-group correlations and explain three cautions: confounding, range restriction, and correlations of aggregated averages.

## 1. Setup: packages and data

Correlation measures how strongly two numeric variables move together. It is the simplest bridge between the descriptive statistics of Module 19 and the modeling of Module 21. We work with the gapminder data frame (1704 rows, 142 countries, 5 continents, 1952-2007 in 5-year steps) and focus on the 142 country rows for 2007.

```r
# install.packages("ggplot2")    # installed in earlier modules
library(ggplot2)
# install.packages("dplyr")
library(dplyr)
# install.packages("tidyr")
library(tidyr)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)    # 142, one row per country
```

## 2. Covariance and correlation: cov() and cor()

Covariance is the average product of two variables' deviations from their means. Its sign tells you the direction of co-movement, but its size depends on the units of measurement, which makes covariances from different variable pairs impossible to compare. Correlation divides covariance by the product of the two standard deviations, producing a unit-free number that always lies between -1 and 1.

```r
hours <- c(2, 4, 6, 8, 10)
score <- c(50, 55, 65, 70, 80)
cov(hours, score)    # 37.5: units are hours times points
cor(hours, score)    # 0.9934: unit-free, comparable across any variables
```

```r
# On real data: 2007 life expectancy and GDP per capita
cor(gap_2007$lifeExp, gap_2007$gdpPercap)

# cor() on several columns at once returns a matrix
gap_2007 |>
  select(lifeExp, pop, gdpPercap) |>
  cor()

gap_2007 |>
  select(lifeExp, pop, gdpPercap) |>
  cov()   # same shape, but the entries mix incompatible units
```

Read the sign first, then the strength. A useful working vocabulary: values near 0 mean no linear association, values around 0.3 to 0.5 (in either direction) are moderate, and values beyond about 0.7 are strong, though the standards depend on the field.

## 3. Pearson versus Spearman

The default `cor()` computes the Pearson correlation, which measures linear association on the raw values. The Spearman correlation first replaces each value with its rank and then correlates the ranks. Two consequences follow: Spearman responds only to the ordering of values, so a single extreme value cannot drag it, and it detects any monotonic relationship, straight or not.

```r
x <- 1:10
y_outlier <- 2 * x + c(0, 0, 0, 0, 0, 0, 0, 0, 0, 25)  # one extreme value
cor(x, y_outlier, method = "pearson")     # 0.834: dragged down by the outlier
cor(x, y_outlier, method = "spearman")    # 1: the ranks are still perfectly ordered

y_curve <- 2^x    # perfectly monotonic but strongly curved
cor(x, y_curve, method = "pearson")     # below 1: the pattern is not linear
cor(x, y_curve, method = "spearman")    # 1: perfectly monotonic
```

```r
# Both methods on the right-skewed 2007 income data
cor(gap_2007$gdpPercap, gap_2007$lifeExp, method = "pearson")
cor(gap_2007$gdpPercap, gap_2007$lifeExp, method = "spearman")
```

Compare the two printed values: with skewed data and heavy tails, the Spearman value typically sits closer to 1 because the extreme incomes lose their leverage once converted to ranks. A good habit is to compute both; when they disagree strongly, there is usually an outlier or a curve worth plotting.

## 4. Inside cor.test(): estimate, p-value, and confidence interval

`cor.test()` wraps the correlation in a hypothesis test: the null hypothesis is that the true correlation is zero. The output has five parts worth naming: the estimate (the sample r), the test statistic, the degrees of freedom (n - 2), the p-value, and a 95 percent confidence interval for the true correlation.

```r
ct <- cor.test(gap_2007$lifeExp, gap_2007$gdpPercap)
ct

ct$estimate     # r, the correlation estimate
ct$statistic    # the t statistic behind the test
ct$parameter    # degrees of freedom: 140 = 142 countries - 2
ct$p.value      # chance of |r| this large if the true correlation were 0
ct$conf.int     # 95% confidence interval for the true correlation
```

```r
# The rank-based version of the test
cor.test(gap_2007$gdpPercap, gap_2007$lifeExp, method = "spearman")
```

A plain-language reporting sentence has four slots: the direction, the strength, the uncertainty, and the sample. For example: "In 2007, national life expectancy was positively associated with GDP per capita across 142 countries (Pearson r = <estimate>, 95% CI <low> to <high>, p < 0.001)." Fill the angle-bracket slots from your own output; never report a p-value without the estimate it belongs to.

## 5. Visualizing relationships: geom_smooth() with "lm" and "loess"

No correlation report is complete without the scatter plot. `geom_smooth()` adds a summary line: `method = "lm"` fits one straight line across all the data, while `method = "loess"` fits many short local lines and follows the bends. When the two disagree, the relationship is not linear and a single r value is hiding structure. The shaded band around either line is the uncertainty of the smooth.

```r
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
```

## 6. A correlation matrix as a heatmap

With more than a few variables, a table of pairwise correlations is hard to scan. Compute the matrix with `cor()`, reshape it to long form with `pivot_longer()`, and let `geom_tile()` map each correlation to a color. The diverging palette below runs from red (negative) through white (zero) to blue (positive).

```r
gap_num  <- gapminder |> select(year, lifeExp, pop, gdpPercap)
cor_mat  <- cor(gap_num)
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
```

The diagonal is always 1 (each variable correlates perfectly with itself), so the information lives off the diagonal. Because the matrix is symmetric, every pair appears twice; that is normal and convenient for eyeballing.

## 7. Transforming before correlating: log10(gdpPercap)

Skewed predictors compress most of the data into one corner of the scatter plot. Taking `log10` spreads the values across decades and usually produces a straighter cloud and a stronger Pearson r. Compute the correlation before and after so the effect of the transformation is visible, not assumed.

```r
cor(gap_2007$gdpPercap, gap_2007$lifeExp)            # raw scale
cor(log10(gap_2007$gdpPercap), gap_2007$lifeExp)     # log10 scale
# Compare the two printed values, then compare the two scatters below

ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  labs(x = "GDP per capita", y = "Life expectancy")

ggplot(gap_2007, aes(gdpPercap, lifeExp)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  scale_x_log10() +
  labs(x = "GDP per capita (log10 scale)", y = "Life expectancy")
```

The transformation changes the question slightly: the logged correlation measures association with income per tenfold bracket, which is usually the more meaningful scale for income-type data. Report clearly which scale your r refers to.

## 8. Correlations within groups

A pooled correlation can mix groups with different baselines. Computing the correlation separately within each continent shows how much of the pooled pattern repeats inside groups, and how much comes from differences between groups.

```r
gap_2007 |>
  group_by(continent) |>
  summarise(
    n     = n(),
    r_raw = cor(gdpPercap, lifeExp),
    r_log = cor(log10(gdpPercap), lifeExp)
  )
```

Read the `n` column before the `r` columns: Oceania contains only two countries in this dataset (Australia and New Zealand), so its correlation is just a two-point line and carries no information. Small-group correlations in general are fragile, which is why this table reports group sizes next to every r.

## 9. Cautions: confounding, range restriction, and aggregated data

Three cautions cover most correlation misreadings. First, correlation is not causation: a third variable can create the association. In gapminder, continent (standing in for a bundle of development-level factors) shapes both income and life expectancy, so pooled and within-continent correlations differ; the classic non-data example is that among schoolchildren, shoe size correlates with reading skill because age drives both.

```r
# (a) Confounding: pooling continents mixes baselines together
afr_2007 <- gap_2007 |> filter(continent == "Africa")
cor(afr_2007$gdpPercap, afr_2007$lifeExp)     # within Africa only
cor(gap_2007$gdpPercap, gap_2007$lifeExp)     # pooled across continents
```

Second, range restriction: correlation depends on how wide the data spread is. Restricting the income range to the top quartile removes most of the contrast the correlation was feeding on, and the r value shrinks.

```r
# (b) Range restriction: a narrower range weakens r
q75  <- quantile(gap_2007$gdpPercap, 0.75)
rich <- gap_2007 |> filter(gdpPercap >= q75)
cor(rich$gdpPercap, rich$lifeExp)
```

Third, the ecological fallacy: correlations of averages are not correlations of individuals. Five continent means produce a different number from 142 countries, and only the country-level correlation describes countries.

```r
# (c) Aggregated data: averages correlate differently than observations
continent_means <- gap_2007 |>
  group_by(continent) |>
  summarise(mean_gdp = mean(gdpPercap), mean_life = mean(lifeExp))

cor(continent_means$mean_gdp, continent_means$mean_life)
# a correlation of 5 continent averages, not of 142 countries
```

## Key Takeaways

- Covariance has units; correlation divides it away, so only correlation values are comparable across variable pairs.
- Pearson measures linear association on raw values; Spearman correlates ranks, making it robust to outliers and sensitive to any monotonic pattern. Compute both when the data are skewed.
- `cor.test()` returns an estimate, a p-value, and a confidence interval; a report sentence names all three plus the sample size.
- Always pair a correlation with its scatter plot, and compare `geom_smooth(method = "lm")` against `method = "loess"` to check that "one line" is a fair summary.
- A log10 transform of a right-skewed predictor such as gdpPercap typically straightens the scatter and strengthens the Pearson r; say which scale your r uses.
- Confounding, range restriction, and aggregated (ecological) correlations are the three standard ways a correct r misleads; group-level `summarise()` with `n` included is your first diagnostic.

## Checklist before Module 21

- [ ] I can compute `cov()` and `cor()` and explain in one sentence why correlation, not covariance, is comparable across variable pairs.
- [ ] I computed Pearson and Spearman correlations on the same skewed pair and can explain any gap between them.
- [ ] I extracted the estimate, p-value, and confidence interval from `cor.test()` and wrote a plain-language reporting sentence with all four slots filled.
- [ ] I built a correlation matrix heatmap from reshaped long data with `geom_tile()`.
- [ ] I computed the gdpPercap-lifeExp correlation before and after `log10()` and can explain what the transformation changes.
- [ ] I can demonstrate range restriction and explain why a correlation of continent averages is not a correlation of countries.

**Next:** Module 21 - Linear regression, where the straight line you have been sketching with `geom_smooth(method = "lm")` finally gets an equation you can read, interpret, and check.

## Free YouTube video and hands-on practice

Open the [free Module 20 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-20-correlation-analysis). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
