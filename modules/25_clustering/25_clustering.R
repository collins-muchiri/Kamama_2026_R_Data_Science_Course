# ============================================================
# Module 25 - Clustering
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("dplyr")     # installed in earlier modules
library(dplyr)
# install.packages("ggplot2")   # installed in earlier modules
library(ggplot2)
# install.packages("purrr")     # installed in earlier modules
library(purrr)

# ---- 1. Setup and the unsupervised frame ---------------------

source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> filter(year == 2007)
nrow(gap_2007)    # 142: one row per country

# Unsupervised learning: NO response variable. We hand the algorithm
# only features and ask it to find structure. Running question: if
# countries are clustered on income and life expectancy alone, does
# the algorithm rediscover anything we already know (continent)?

# ---- 2. Distance and the importance of scaling ---------------

# Euclidean distance: the square root of the summed squared
# differences across features.
a <- c(1, 60); b <- c(3, 62)
sqrt(sum((a - b)^2))
#> sqrt(4 + 4), about 2.83: both coordinates contribute equally

# Raw features rarely share a scale, and distance is dominated by
# whichever column has the biggest numbers.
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

# ---- 3. k-means with kmeans() --------------------------------

# kmeans() assigns each row to its nearest center, moves each center
# to its cluster mean, and repeats. Three arguments matter:
# - centers = 3:  the k we chose
# - nstart = 25:  try 25 random starts, keep the solution with the
#                 lowest total within-cluster sum of squares
# - iter.max:     cap on the relocation loop
set.seed(2026)   # random starts make clustering stochastic: fix the seed
km3 <- kmeans(gap_features, centers = 3, nstart = 25, iter.max = 50)

km3$size          # countries per cluster (computed)
km3$tot.withinss  # total within-cluster sum of squares: compactness
km3$centers       # each cluster's mean on each scaled column

# ---- 4. Choosing k: the elbow method -------------------------

# tot.withinss ALWAYS falls as k rises - more centers fit tighter.
# The elbow is the k where extra centers stop paying for themselves.
elbow_df <- data.frame(k = 1:8) |>
  mutate(
    tot_withinss = map_dbl(k, \(kk) {
      set.seed(2026)   # same seed inside: only k changes between runs
      kmeans(gap_features, centers = kk, nstart = 25)$tot.withinss
    })
  )

elbow_df
#> look for the bend, not a minimum: there is no formula, only a
#> judgment call to defend in one sentence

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

# ---- 5. Interpreting clusters via group means ----------------

# A cluster number is not a label. Attach the assignments to the
# original data and inspect the group means; the pattern of means
# is what earns a plain-language name.
gap_clustered <- gap_2007 |> mutate(cluster = km3$cluster)

gap_clustered |>
  group_by(cluster) |>
  summarise(
    n_countries   = n(),
    mean_life_exp = mean(lifeExp),
    median_gdp    = median(gdpPercap),
    .groups = "drop"
  )
#> use the printed means to give each cluster a plain-language label
#> such as "higher income, longer lives" - labels come from
#> inspection, never from the algorithm

table(cluster = km3$cluster, continent = gap_2007$continent)
#> clusters versus continents: look for alignment, and for countries
#> that break the pattern

# ---- 6. Visual anchor and saved artifacts --------------------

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

dir.create("outputs", showWarnings = FALSE)
ggsave(file.path("outputs", "gapminder_2007_clusters.png"),
       plot = p_clusters, width = 6.5, height = 5, dpi = 300)
# -> a 1950 x 1500 pixel PNG (6.5 x 5 inches at 300 dpi)
ggsave(file.path("outputs", "gapminder_elbow.png"),
       plot = p_elbow, width = 6, height = 4.5, dpi = 300)
# -> a 1800 x 1350 pixel PNG (6 x 4.5 inches at 300 dpi)

write.csv(
  gap_clustered |> select(country, continent, cluster),
  file.path("outputs", "gapminder_2007_clusters.csv"),
  row.names = FALSE
)
#> 142 rows: country, continent, and the k-means cluster label

# ---- 7. Hierarchical clustering ------------------------------

# A different route to clusters: compute all pairwise distances,
# then merge the closest clusters step by step into a dendrogram.
# Ward's method merges the pair that least increases within-cluster
# variance. Use "ward.D2" with Euclidean distances; the similar-
# looking "ward.D" matches Ward's criterion only for SQUARED
# Euclidean distances - a classic silent mistake.
gap_dist <- dist(gap_features)    # 142 x 142 pairwise distances
gap_hc <- hclust(gap_dist, method = "ward.D2")

plot(gap_hc, labels = gap_2007$country, cex = 0.4,
     main = "Countries 2007: Ward dendrogram", xlab = "")
#> the height where two branches merge is how different they are

cut_hc <- cutree(gap_hc, k = 3)
table(cluster = cut_hc, continent = gap_2007$continent)

table(kmeans_cluster = km3$cluster, hclust_cluster = cut_hc)
#> the two algorithms agree in part and disagree at the borders,
#> which is normal: cluster labels are method-dependent

# ---- 8. The canonical check: iris ----------------------------

# iris: 150 flowers, three species of 50 each, four measurements.
# Setosa separates cleanly from the other two species, so a sound
# clustering must put essentially all setosa in one cluster.
data(iris)
iris_features <- scale(iris[, 1:4])   # the four measurements standardized

set.seed(2026)
km_iris <- kmeans(iris_features, centers = 3, nstart = 25)

table(cluster = km_iris$cluster, species = iris$Species)
#> expect one cluster to be almost entirely setosa - it separates
#> cleanly - while versicolor and virginica share the other two,
#> because their measurements overlap

# ---- 9. Cautions ---------------------------------------------

# Four cautions to carry forward:
# - k-means prefers roughly round, similar-sized clusters and is
#   sensitive to scaling, to the random starting centers, and to k;
#   that is why scale(), nstart, the seed, and the elbow plot are
#   not optional extras.
# - Cluster labels are descriptive, not truth: a different method
#   or seed can relabel everything.
# - Interpretation comes from you: the group means, not the
#   algorithm, justify a label.
# - Validate against what you know (continents here, species in
#   iris) rather than a circular claim that clusters prove
#   themselves.

# Done. Tick Module 25 in PROGRESS.md and move to the exercises.
