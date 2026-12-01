# Module 25 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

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

## Exercise 1 - Scaling checks (Easy)

1. Print `round(colMeans(gap_features), 10)` and `round(apply(gap_features, 2, sd), 10)` and confirm in a comment what each column's mean and standard deviation should be.
2. Compute the unscaled spreads with `gap_2007 |> transmute(gdp = gdpPercap, life_exp = lifeExp) |> apply(2, sd)` and add a comment comparing the two magnitudes.
3. Add one sentence: what would unscaled k-means effectively have clustered on, and why?

## Exercise 2 - Two k values (Easy)

1. With `set.seed(2026)`, fit `km2 <- kmeans(gap_features, centers = 2, nstart = 25)` and `km4 <- kmeans(gap_features, centers = 4, nstart = 25)`.
2. Print all four numbers: the two `size` vectors and the two `tot.withinss` values.
3. Add a comment: which tot.withinss is smaller and why that must always be the case; and say in one sentence what else changed between k = 2 and k = 4.

## Exercise 3 - Build the elbow plot (Medium)

1. Map over `k = 1:8` with `map_dbl`, re-running `kmeans()` with `set.seed(2026)` and `nstart = 25` inside, and collect the `tot.withinss` values into `elbow_df` with columns `k` and `tot_withinss`.
2. Plot the elbow with `geom_line(linewidth = 1)` plus `geom_point()`, breaks 1 to 8 on the x-axis, and informative `labs()`.
3. Save the plot to `outputs/elbow_exercise.png`, and add a comment naming the k where the curve visibly flattens and defending it in one sentence.

## Exercise 4 - Name the clusters (Medium)

1. Fit `km3 <- kmeans(gap_features, centers = 3, nstart = 25)` behind `set.seed(2026)`, attach the labels with `gap_2007 |> mutate(cluster = km3$cluster)`, and summarize each cluster with `n()`, the mean of `lifeExp`, and the median of `gdpPercap`.
2. Write a one-line plain-language label for each cluster as comments, based only on the printed means.
3. Cross-tabulate with `table(cluster = km3$cluster, continent = gap_2007$continent)` and add a comment naming one alignment and one pattern-breaking behavior you can see in the table.

## Exercise 5 - Hierarchical clustering (Medium)

1. Build `gap_dist <- dist(gap_features)` and `gap_hc <- hclust(gap_dist, method = "ward.D2")`, then plot the dendrogram with country labels at `cex = 0.4`.
2. Cut with `cutree(gap_hc, k = 3)` and cross-tabulate the cuts against the k-means labels from Exercise 4 in a two-way `table()`.
3. Re-run `hclust()` with `method = "complete"`, cut at k = 3, and cross-tabulate against the Ward cuts; add a comment on what changed and what that says about cluster labels.

## Exercise 6 - Validate on iris (Hard)

1. Fit two k-means solutions on the four iris measurements with `centers = 3, nstart = 25` behind `set.seed(2026)`: one on `scale(iris[, 1:4])` and one on the raw `iris[, 1:4]`.
2. Cross-tabulate each against `iris$Species` with `table()`.
3. Add comments: confirm the canonical fact for the scaled solution (which species separates cleanly, and which two overlap); state whether the raw solution recovered the same three-way structure; and close with one sentence on why scaling still mattered even though every iris measurement is in centimeters.
