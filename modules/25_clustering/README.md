# Module 25 - Clustering

**Estimated time:** 3-6 hours
**Prerequisites:** Module 24 (Classification models)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Frame an unsupervised problem and explain why there is no response variable and no test-set accuracy to report.
2. Compute Euclidean distance by hand and explain why `scale()` is not optional when features use different units.
3. Fit k-means with `kmeans()` using `centers`, `nstart`, and `iter.max`, and read `size`, `centers`, and `tot.withinss`.
4. Choose k with the elbow method by mapping over k from 1 to 8 and plotting total within-cluster sum of squares.
5. Interpret clusters through group means, give them plain-language labels, and compare them with continent using `table()`.
6. Build a hierarchical clustering with `dist()`, `hclust(method = "ward.D2")`, and `cutree()`, and validate clustering behavior on iris, where setosa separates cleanly.

## 1. Unsupervised learning: structure without labels

Module 23 drew the line: supervised learning predicts a known answer, unsupervised learning hunts for structure with no answers at all. Clustering is the workhorse case - group similar rows together and see whether the groups mean anything. There is no response variable in the call, and that changes how success is judged: not by accuracy against truth, but by whether the recovered groups are interpretable and stable.

```r
# install.packages("dplyr")    # installed in earlier modules
library(dplyr)
# install.packages("ggplot2")  # installed in earlier modules
library(ggplot2)
# install.packages("purrr")    # installed in earlier modules
library(purrr)

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)

nrow(gap_2007)    # 142: one row per country
```

The running question for this module: if we cluster the 142 countries of 2007 on income and life expectancy alone, does the algorithm rediscover anything we already know - and where does it disagree?

## 2. Distance and the importance of scaling

Clustering algorithms measure similarity as distance, usually Euclidean: the square root of the summed squared differences across features.

```r
a <- c(1, 60); b <- c(3, 62)
sqrt(sum((a - b)^2))
#> sqrt(4 + 4), about 2.83: both coordinates contribute equally
```

Equality of contribution is the catch. Raw features rarely share a scale - GDP per capita runs in thousands of dollars while life expectancy runs in tens of years - so unscaled distance is dominated by whichever column has the biggest numbers.

```r
gap_raw <- gap_2007 |> transmute(gdp = gdpPercap, life_exp = lifeExp)
apply(gap_raw, 2, sd) |> round(1)
#> the two spreads differ by orders of magnitude; unscaled distance
#> would be an income ruler that barely hears life expectancy

gap_features <- gap_2007 |>
  transmute(log_gdp = log10(gdpPercap), life_exp = lifeExp) |>
  scale()      # each column: mean 0, sd 1

round(colMeans(gap_features), 10)
#> about 0 per column (up to floating-point noise)
round(apply(gap_features, 2, sd), 10)
#> 1 per column
```

The scaled matrix is what we hand to the clustering algorithms: income on the log10 scale (Module 21's tenfold trick), life expectancy in years, and both compressed to comparable spreads.

## 3. k-means with kmeans()

K-means asks for k centers, assigns each row to its nearest center, moves each center to its cluster's mean, and repeats until nothing moves. Three arguments matter: `centers` is k, `nstart` is how many random starts to try (each start can land on a different solution, and R keeps the one with the lowest total within-cluster sum of squares), and `iter.max` caps the relocation loop.

```r
set.seed(2026)   # random starts make clustering stochastic: fix the seed
km3 <- kmeans(gap_features, centers = 3, nstart = 25, iter.max = 50)

km3$size          # countries per cluster (computed)
km3$tot.withinss  # total within-cluster sum of squares: compactness
km3$centers       # each cluster's mean on each scaled column
```

Read the three outputs as a story: `size` says how the countries divide up, `centers` says where each group sits on the scaled income and life-expectancy axes, and `tot.withinss` says how tightly the groups hold together - smaller is tighter.

## 4. Choosing k: the elbow method

K-means needs k, and nothing hands it to you. The elbow method fits k = 1, 2, 3, ... and plots total within-cluster sum of squares, which always falls as k rises - more centers always fit tighter. The elbow is the k where extra centers stop paying for themselves.

```r
elbow_df <- data.frame(k = 1:8) |>
  mutate(
    tot_withinss = map_dbl(k, \(kk) {
      set.seed(2026)   # same seed inside: only k changes between runs
      kmeans(gap_features, centers = kk, nstart = 25)$tot.withinss
    })
  )

elbow_df
#> tot.withinss falls at every step; look for the bend, not a minimum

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
```

The elbow is a judgment call, not a formula - name the k where the curve visibly flattens and say why in one sentence.

## 5. Naming clusters with group means

A cluster number is not a label. Attach the assignments to the original data and inspect the group means; the pattern of means is what earns a plain-language name.

```r
gap_clustered <- gap_2007 |> mutate(cluster = km3$cluster)

gap_clustered |>
  group_by(cluster) |>
  summarise(
    n_countries   = n(),
    mean_life_exp = mean(lifeExp),
    median_gdp    = median(gdpPercap),
    .groups = "drop"
  )
#> read the printed means and give each cluster a plain-language
#> label such as "higher income, longer lives" - labels come from
#> inspection, never from the algorithm
```

## 6. Clusters versus continents

The check for meaning: does the clustering align with a grouping we already trust? A cross-tabulation answers directly.

```r
table(cluster = km3$cluster, continent = gap_2007$continent)
#> look for alignment - clusters concentrated in certain continents -
#> and for countries that break the pattern
```

A visual anchor helps the reading: the scatter shows which countries landed where.

```r
p_clusters <- ggplot(gap_clustered,
                     aes(x = gdpPercap, y = lifeExp, color = factor(cluster))) +
  geom_point(size = 2) +
  scale_x_log10() +
  labs(
    title = "Countries in 2007, colored by cluster",
    x = "GDP per capita (log10 scale)",
    y = "Life expectancy",
    color = "Cluster"
  ) +
  theme_bw()

p_clusters
```

## 7. Hierarchical clustering: dist(), hclust(), cutree()

Hierarchical clustering takes a different route: compute all pairwise distances, then merge the closest clusters step by step, producing a dendrogram you can cut at any height. Ward's method merges the pair that least increases within-cluster variance.

```r
gap_dist <- dist(gap_features)    # 142 x 142 pairwise Euclidean distances
gap_hc <- hclust(gap_dist, method = "ward.D2")

plot(gap_hc, labels = gap_2007$country, cex = 0.4,
     main = "Countries 2007: Ward dendrogram", xlab = "")
#> the height where two branches merge is how different they are

cut_hc <- cutree(gap_hc, k = 3)
table(cluster = cut_hc, continent = gap_2007$continent)

table(kmeans_cluster = km3$cluster, hclust_cluster = cut_hc)
#> the two algorithms agree in part and disagree at the borders,
#> which is normal: cluster labels are method-dependent
```

A method note worth keeping: `method = "ward.D2"` is the right implementation of Ward's criterion for Euclidean distances. The similar-looking `"ward.D"` matches Ward's criterion only when the input distances are squared Euclidean - passing plain distances to `"ward.D"` is a classic silent mistake.

## 8. The canonical check: iris

The iris data is the standard sanity check for clustering: 150 flowers, three species of 50 each, four measurements. Setosa separates cleanly from the other two species, so a sound clustering must put essentially all setosa in one cluster.

```r
data(iris)
iris_features <- scale(iris[, 1:4])   # the four measurements standardized

set.seed(2026)
km_iris <- kmeans(iris_features, centers = 3, nstart = 25)

table(cluster = km_iris$cluster, species = iris$Species)
#> expect one cluster to be almost entirely setosa - it separates
#> cleanly - while versicolor and virginica share the other two,
#> because their measurements overlap
```

When your pipeline recovers the canonical structure on iris, it earns some trust on data nobody has labeled for you.

## 9. What clusters are, and are not

Four cautions to carry forward. K-means prefers roughly round, similar-sized clusters and is sensitive to scaling, to the random starting centers, and to k - which is why `scale()`, `nstart`, the seed, and the elbow plot are not optional extras. Cluster labels are descriptive: the algorithm found a partition, not a truth, and a different method or seed can relabel everything. Interpretation comes from you - the group means, not the algorithm, justify calling a cluster "higher income, longer lives". And validation should use what you know - continents here, species in iris - rather than a circular claim that the clusters prove themselves.

```r
dir.create("outputs", showWarnings = FALSE)
ggsave(file.path("outputs", "gapminder_2007_clusters.png"),
       plot = p_clusters, width = 6.5, height = 5, dpi = 300)
# -> a 1950 x 1500 pixel PNG (6.5 x 5 inches at 300 dpi)
ggsave(file.path("outputs", "gapminder_elbow.png"),
       plot = p_elbow, width = 6, height = 4.5, dpi = 300)
# -> a 1800 x 1350 pixel PNG (6 x 4.5 inches at 300 dpi)
```

## Key Takeaways

- Unsupervised learning has no response variable: clustering judges success by interpretability and stability, not by accuracy against truth.
- Distance is the engine of clustering, and unscaled features let the largest-magnitude column rule it; `scale()` puts every feature on mean 0, sd 1 before any distances are computed.
- `kmeans(x, centers = k, nstart = 25, iter.max = ...)` with a fixed seed returns `size`, `centers`, and `tot.withinss`; `nstart` guards against bad random starts.
- The elbow method maps over k and plots total within-cluster sum of squares, which always falls with k; the bend, not the minimum, suggests k.
- Clusters get names from their group means, and their meaning is checked against known groupings with `table()` - continents here, species in iris.
- Hierarchical clustering builds a dendrogram from `dist()` with `hclust(method = "ward.D2")` and cuts it with `cutree()`; use `"ward.D2"` for Euclidean distances, not `"ward.D"`.

## Checklist before Module 26

- [ ] I can say in one sentence how unsupervised learning differs from the supervised work of Modules 23 and 24, including what cannot be reported.
- [ ] I scaled log10 income and life expectancy with `scale()` and verified means near 0 and standard deviations near 1.
- [ ] I ran `kmeans()` with `nstart = 25` behind `set.seed()`, and can read `size`, `centers`, and `tot.withinss`.
- [ ] I built the elbow plot over k = 1 to 8, named the elbow k, and can defend the choice in a sentence.
- [ ] I named each cluster from its group means and compared clusters to continents with `table()`, including at least one pattern-breaking country.
- [ ] I built the Ward dendrogram, cut it at k = 3, cross-tabulated against k-means, and reproduced the canonical iris result where setosa separates cleanly.

**Next:** Module 26 - Prediction and time series basics, where the data gains an ordering and the question becomes what comes next.

## Free YouTube video and hands-on practice

Open the [free Module 25 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-25-clustering). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
