# Module 08 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Numbered dashboards

```r
counties <- c("Turkana", "Kilifi", "Garissa", "Samburu")

for (county in counties) {
  print(paste("Preparing dashboard for", county))
}
# one line per county

for (i in seq_along(counties)) {
  print(paste0(i, ". ", counties[i]))
}
# "1. Turkana" "2. Kilifi" "3. Garissa" "4. Samburu", one per line

empty <- character(0)
1:length(empty)    # 1 0
seq_along(empty)   # integer(0)
```

`1:length(empty)` collapses to `1:0`, which is a descending vector of two elements, so the loop would run twice over a vector that has nothing in it. `seq_along()` returns an empty index and the loop runs zero times.

## Exercise 2 - Pre-allocation

```r
squares <- numeric(10)
cubes <- numeric(10)
for (i in seq_len(10)) {
  squares[i] <- i^2
  cubes[i] <- i^3
}
squares   # 1 4 9 16 25 36 49 64 81 100
cubes     # 1 8 27 64 125 216 343 512 729 1000
```

`c(results, value)` copies the entire existing vector on every pass, so the work per iteration grows with the data. Pre-allocation reserves the memory once and the loop only overwrites a slot.

## Exercise 3 - Savings on repeat

```r
balance <- 500
target <- 2000
months <- 0
while (balance < target) {
  balance <- balance + 200
  months <- months + 1
}
months    # 8
balance   # 2100

balance <- 500
months <- 0
repeat {
  balance <- balance + 200
  months <- months + 1
  if (balance >= target) break
}
months    # 8
balance   # 2100

balance <- 2500
months <- 0
while (balance < target) {
  balance <- balance + 200
  months <- months + 1
}
months    # 0: the condition is FALSE on the first check
balance   # 2500
```

The `while` loop checks before it runs, so an already-met target produces zero passes, while the `repeat` version runs at least once unless the `break` condition is checked carefully. That difference is why the placement of the exit check matters.

## Exercise 4 - Margins on a matrix

```r
apply(savings, 1, sum)    # 460 460: totals per team
apply(savings, 2, mean)   # 160 200 100: monthly averages
apply(savings, 2, max)    # 200 250 110: best deposit per month
```

Margin 1 means the function is applied down the rows, producing one result per row; margin 2 means it is applied across the columns, producing one result per column. A mnemonic: the margin is the direction that is kept, not the direction that is collapsed.

## Exercise 5 - lapply and vapply

```r
lapply(teams, sum)
# $mombasa 460, $kisumu 460, $eldoret 80, wrapped in a list

vapply(teams, sum, numeric(1))
# mombasa 460, kisumu 460, eldoret 80, as a named double vector

vapply(teams, length, integer(1))
# mombasa 3, kisumu 3, eldoret 1

# vapply(teams, sum, integer(1))
# Error: the results are double, not integer, so the declared
# contract is violated and vapply() stops instead of guessing.
```

`lapply()` always returns a list even when every element is a single number. `vapply()` returns the declared type and errors loudly when the function's real output does not match, which is the safety property this course relies on.

## Exercise 6 - tapply on gapminder

```r
source(file.path("data", "gapminder", "load_data.R"))

gapminder_2007 <- gapminder |> filter(year == 2007)

tapply(gapminder_2007$lifeExp, gapminder_2007$continent, mean)
# five continental means

tapply(gapminder_2007$pop, gapminder_2007$continent, max)
# five maxima

tapply(gapminder_2007$country, gapminder_2007$continent, \(x) length(unique(x)))
# five country counts
sum(tapply(gapminder_2007$country, gapminder_2007$continent, \(x) length(unique(x))))
# 142: the five counts sum to the full country list
```

`tapply()` is split-apply-combine for a single vector. The last check is a nice self-audit: the five per-continent counts must add to the 142 countries the dataset is known to contain.

## Exercise 7 - The purrr pipeline

```r
library(purrr)

by_continent <- split(gapminder_2007, gapminder_2007$continent)

continent_summaries <- by_continent |>
  map(\(df) data.frame(
    continent = unique(df$continent),
    n_countries = n_distinct(df$country),
    mean_life_exp = mean(df$lifeExp)
  )) |>
  list_rbind() |>
  arrange(desc(mean_life_exp))
continent_summaries
# five rows, one per continent, sorted by mean life expectancy

safe_sqrt <- possibly(sqrt, otherwise = NA_real_)
safe_sqrt(16)    # 4
safe_sqrt("16")  # NA: sqrt() errors on text, possibly() substitutes NA

checked_sqrt <- safely(sqrt)
out <- checked_sqrt("abc")
out$result   # NULL
out$error    # an error object with the message
```

The pipeline states the whole plan in reading order: split, map a one-row summary over each piece, bind the pieces, sort. `possibly()` trades an error for a default value, which is right when a fallback is sensible; `safely()` keeps both the result and the error so you can inspect what happened after the run.

## Where to go next

Tick Module 08 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 09.
