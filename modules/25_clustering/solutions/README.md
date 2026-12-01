# Module 25 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(dplyr)
library(ggplot2)
library(purrr)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
data(iris)

gap_features <- gap_2007 |>
  transmute(log_gdp = log10(gdpPercap), life_exp = lifeExp) |>
  scale()
```

## Exercise 1 - Scaling checks

```r
round(colMeans(gap_features), 10)
round(apply(gap_features, 2, sd), 10)

gap_2007 |> transmute(gdp = gdpPercap, life_exp = lifeExp) |> apply(2, sd)
```

The scaled columns have means about 0 and standard deviations 1, up to floating-point noise - that is the contract `scale()` guarantees. The unscaled standard deviations differ by orders of magnitude, so squared differences in GDP would dwarf squared differences in life expectancy, and unscaled k-means would effectively have clustered on income alone.

## Exercise 2 - Two k values

```r
set.seed(2026)
km2 <- kmeans(gap_features, centers = 2, nstart = 25)
km4 <- kmeans(gap_features, centers = 4, nstart = 25)

km2$size
km4$size
km2$tot.withinss
km4$tot.withinss
```

The k = 4 solution's tot.withinss is smaller, and it must be: with more centers each cluster can only hold tighter, so total within-cluster sum of squares falls monotonically as k rises - which is exactly why the elbow plot looks for a bend rather than a minimum. What else changed is the partition itself: the k = 4 `size` vector divides the same 142 countries into more, smaller groups.

## Exercise 3 - Build the elbow plot

```r
elbow_df <- data.frame(k = 1:8) |>
  mutate(
    tot_withinss = map_dbl(k, \(kk) {
      set.seed(2026)
      kmeans(gap_features, centers = kk, nstart = 25)$tot.withinss
    })
  )

p_elbow <- ggplot(elbow_df, aes(x = k, y = tot_withinss)) +
  geom_line(linewidth = 1) +
  geom_point() +
  scale_x_continuous(breaks = 1:8) +
  labs(
    title = "Elbow plot: total within-cluster sum of squares",
    x = "Number of clusters k",
    y = "Total within-cluster SS"
  ) +
  theme_bw()

p_elbow

dir.create("outputs", showWarnings = FALSE)
ggsave(file.path("outputs", "elbow_exercise.png"),
       plot = p_elbow, width = 6, height = 4.5, dpi = 300)
# -> a 1800 x 1350 pixel PNG (6 x 4.5 inches at 300 dpi)
```

The curve falls steeply at first and then flattens; the k where the bend is visible in your plot - typically in the low single digits for these two features - is the defensible choice, stated in one sentence about diminishing returns per added center.

## Exercise 4 - Name the clusters

```r
set.seed(2026)
km3 <- kmeans(gap_features, centers = 3, nstart = 25)

gap_clustered <- gap_2007 |> mutate(cluster = km3$cluster)

gap_clustered |>
  group_by(cluster) |>
  summarise(
    n_countries   = n(),
    mean_life_exp = mean(lifeExp),
    median_gdp    = median(gdpPercap),
    .groups = "drop"
  )

table(cluster = km3$cluster, continent = gap_2007$continent)
```

The labels come from your printed means - for example, a cluster with the highest mean life expectancy and highest median GDP earns "higher income, longer lives", and the lowest earns the opposite. In the cross-tabulation, an alignment is a cluster dominated by countries from one or two continents; a pattern-breaker is a country sitting in a cluster dominated by a different continent's group, which the scatter plot from the lesson can help you name.

## Exercise 5 - Hierarchical clustering

```r
gap_dist <- dist(gap_features)
gap_hc <- hclust(gap_dist, method = "ward.D2")

plot(gap_hc, labels = gap_2007$country, cex = 0.4,
     main = "Countries 2007: Ward dendrogram", xlab = "")

cut_hc <- cutree(gap_hc, k = 3)
table(kmeans_cluster = km3$cluster, hclust_cluster = cut_hc)

gap_hc_complete <- hclust(gap_dist, method = "complete")
cut_complete <- cutree(gap_hc_complete, k = 3)
table(ward_cluster = cut_hc, complete_cluster = cut_complete)
```

The k-means and Ward cross-tabulation shows substantial but imperfect agreement - the same structure seen through two algorithms, disagreeing at the borders. Switching the linkage to `"complete"` changes the merges, so the three-way partition shifts again: cluster labels are method-dependent, and the dendrogram heights, not the labels alone, are the object worth reading.

## Exercise 6 - Validate on iris

```r
set.seed(2026)
km_scaled <- kmeans(scale(iris[, 1:4]), centers = 3, nstart = 25)
km_raw    <- kmeans(iris[, 1:4],        centers = 3, nstart = 25)

table(cluster = km_scaled$cluster, species = iris$Species)
table(cluster = km_raw$cluster,    species = iris$Species)
```

The scaled solution recovers the canonical structure: one cluster is almost entirely setosa, which separates cleanly, while versicolor and virginica share the other two clusters because their measurements overlap. The raw solution usually recovers a broadly similar three-way split - the petal dimensions dominate even unscaled - but the cluster boundaries can shift, which the two cross-tabulations make visible. Scaling still mattered because it put all four measurements on one footing before distances were computed; even within one unit (centimeters), column spreads differ enough to tilt every distance, and on data where units genuinely differ, unscaled clustering collapses into the largest-magnitude column's ruling.

## Where to go next

Tick Module 25 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 26.
