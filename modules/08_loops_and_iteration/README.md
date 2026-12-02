# Module 08 - Loops and iteration: for, while, apply family

**Estimated time:** 5 hours
**Prerequisites:** Module 07 - Conditionals: if, else, ifelse, switch
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Decide when iteration is genuinely needed and when vectorization already does the job.
2. Write `for` loops with `seq_along()` and pre-allocated result vectors, and explain why growing a vector is slow.
3. Use `while` and `repeat` with `break` for tasks whose number of passes is not known in advance.
4. Summarize matrices with `apply()` on rows and columns, and lists with `lapply()` and `vapply()`.
5. Produce grouped summaries with `tapply()` and read them as split-apply-combine.
6. Iterate over lists with purrr's `map()`, `map_dbl()`, `map_chr()`, `map_lgl()`, `map2()`, `pmap()`, and `walk()`.
7. Keep failures from crashing a pipeline using `safely()` and `possibly()`, and explain why `sapply()` is avoided in favor of `vapply()`.

Sooner or later you meet a task that repeats: one summary per county, one chart per country, one file per month. R offers three ways to repeat things, and choosing well is a real skill. Vectorized functions are the first choice, the apply family and purrr cover most of the rest, and a plain `for` loop is the honest tool when steps genuinely depend on each other or when the loop performs side effects. The companion script is `08_loops_iteration.R`, and the running example is the course gapminder extract with its 1,704 rows of 142 countries across five continents.

## 1. Three ways to iterate

Before writing any loop, ask whether one is needed at all. R's arithmetic, comparison, and summary functions already run on whole vectors: `mean(x)` is a loop that R has already written for you, faster and clearer than anything you would type. A loop is genuinely appropriate when the next step depends on the previous one (a running balance, a simulation), when you are performing side effects such as printing or writing files, or when you are gluing together a small one-off task. Everything else is split-apply-combine: split the data into pieces, apply a function to each piece, combine the results. R has a whole family of tools shaped for exactly that.

## 2. for loops: seq_along and pre-allocation

A `for` loop repeats a block once per element. Looping directly over the values is the cleanest form when you do not need an index:

```r
# install.packages("tidyverse")  # run once, first time only
library(dplyr)
library(purrr)
library(readr)

counties <- c("Turkana", "Kilifi", "Garissa")
for (county in counties) {
  print(paste("Preparing dashboard for", county))
}
# "Preparing dashboard for Turkana"
# "Preparing dashboard for Kilifi"
# "Preparing dashboard for Garissa"
```

When you do need the position, use `seq_along()` rather than `1:length(x)`. The two agree for non-empty vectors but disagree fatally on empty ones:

```r
for (i in seq_along(counties)) {
  print(paste(i, counties[i]))
}
# "1 Turkana"
# "2 Kilifi"
# "3 Garissa"

empty <- character(0)
1:length(empty)    # 1 0: the loop body would run twice on nothing
seq_along(empty)   # integer(0): zero iterations, as it should be
```

The second habit is pre-allocation. Reserve the result vector before the loop, then fill it by position. Growing a vector with `results <- c(results, new)` copies the whole thing on every pass, which turns a fast job into a slow one:

```r
n <- 10
squares <- numeric(n)
for (i in seq_len(n)) {
  squares[i] <- i^2
}
squares   # 1 4 9 16 25 36 49 64 81 100
```

## 3. while and repeat

`while` runs as long as its condition holds, which suits tasks where the number of passes is unknown ahead of time. Make sure something inside the body moves the condition toward `FALSE`, or the loop never ends.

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
```

`repeat` runs until a `break` statement, which is useful when the exit check sits most naturally at the end of the body:

```r
i <- 1
repeat {
  print(paste("pass", i))
  i <- i + 1
  if (i > 3) break
}
# "pass 1"
# "pass 2"
# "pass 3"
```

## 4. apply() on a matrix

`apply()` works on matrices, using a margin of 1 for rows and 2 for columns:

```r
savings <- matrix(
  c(120, 250, 90,
    200, 150, 110),
  nrow = 2, byrow = TRUE,
  dimnames = list(c("mombasa_team", "kisumu_team"),
                  c("jan", "feb", "mar"))
)
apply(savings, 1, sum)    # 460 460: total per team
apply(savings, 2, mean)   # 160 200 100: monthly averages
```

`apply()` is a matrix tool, not a general data-frame tool; for data frames, the dplyr verbs from earlier modules are almost always clearer.

## 5. lapply() and vapply()

`lapply()` applies a function to every element of a list and always returns a list. `vapply()` does the same but asks you to declare the expected output type and length, and errors when reality disagrees:

```r
teams <- list(
  mombasa = c(120, 250, 90),
  kisumu = c(200, 150, 110),
  eldoret = c(80)
)
lapply(teams, sum)                  # a named list: 460, 460, 80
vapply(teams, sum, numeric(1))      # a named double vector: 460 460 80
vapply(teams, length, integer(1))   # 3 3 1
```

One tool is deliberately absent from this course: `sapply()`. It works like `lapply()` and then simplifies the result, but the output type depends on the data: a vector when every result has length 1, a matrix when every result shares a longer length, and a list otherwise. Code written against one shape breaks silently when the data changes shape. `vapply()` demands the type up front and stops loudly when it is violated, which is exactly what you want from a teaching codebase.

## 6. tapply(): grouped summaries

`tapply()` splits a vector by a factor, applies a function to each group, and returns the results. It is split-apply-combine in a single call, and it is the quickest route to a grouped summary when you do not need dplyr's full pipeline:

```r
source(file.path("data", "gapminder", "load_data.R"))

gapminder_2007 <- gapminder |> filter(year == 2007)
tapply(gapminder_2007$lifeExp, gapminder_2007$continent, mean)
# five continental means, one per level of continent
```

The function slot takes anything callable, including your own:

```r
tapply(gapminder_2007$country, gapminder_2007$continent, \(x) length(unique(x)))
# number of countries represented per continent in 2007
```

## 7. purrr: map() and friends

purrr modernizes the same idea. `map()` always returns a list; the typed variants flatten it for you and enforce the output type exactly as `vapply()` does. `split()` plus `map()` is the purrr shape of split-apply-combine:

```r
by_continent <- split(gapminder_2007, gapminder_2007$continent)
by_continent |> map(\(df) nrow(df))    # a list of five row counts
map_dbl(by_continent, \(df) mean(df$lifeExp))     # five means, named
map_chr(by_continent, \(df) unique(df$continent)) # "Africa" "Americas" "Asia" "Europe" "Oceania"
map_lgl(by_continent, \(df) any(is.na(df$lifeExp)))
# FALSE FALSE FALSE FALSE FALSE: gapminder has no missing values
```

The `\(x)` syntax is R's shorthand for a short anonymous function. purrr also offers the formula shorthand `~ mean(df$lifeExp)` in older code; read it as the same idea. Two-element and many-element versions follow the same pattern: `map2()` walks two vectors in step, `pmap()` walks the rows of a data frame, and `walk()` is for side effects, returning nothing visible:

```r
map2_chr(
  c("Turkana", "Kilifi"),
  c(5, 3),
  \(name, n_teams) paste0(name, ": ", n_teams, " response teams")
)
# "Turkana: 5 response teams" "Kilifi: 3 response teams"

plans <- tibble::tibble(
  county = c("Turkana", "Kilifi"),
  households = c(120, 250),
  kit_cost = c(3500, 4200)
)
pmap_dbl(plans, \(county, households, kit_cost) households * kit_cost)
# 420000 1050000

walk(names(teams), \(nm) cat("Processing", nm, "\n"))
# Processing mombasa
# Processing kisumu
# Processing eldoret
```

For combining many one-row results into a single table, the modern idiom is `map()` followed by `purrr::list_rbind()`. Older code uses `map_dfr()`, which still works but is superseded; learn the new shape, and read the old one as the same thing.

## 8. Iterating safely: safely() and possibly()

Real pipelines meet real failures: a missing file, a malformed value, an unexpected type. `safely()` wraps any function so that errors are caught and returned as data, and `possibly()` substitutes a default value instead:

```r
safe_mean <- safely(mean)
out <- safe_mean(c(1, 2, "three"))
out$result   # NULL: the computation failed
out$error    # an error object carrying the message

safe_ratio <- possibly(\(a, b) a / b, otherwise = NA_real_)
safe_ratio(10, 2)      # 5
safe_ratio(10, "two")  # NA instead of a crash

safe_read <- safely(read_csv)
attempt <- safe_read(file.path("data", "binti-rising", "not_a_real_file.csv"))
attempt$result   # NULL
attempt$error    # the "file does not exist" message, stored safely
```

The payoff comes when mapping over many pieces: wrap the per-piece function once, and one bad piece no longer destroys the whole run.

## 9. Case study: loops versus vectorization on gapminder

Timing settles the pre-allocation argument better than argument does. `system.time()` reports how long a block takes; the exact numbers depend on your machine, but the gap between these two blocks is not subtle:

```r
grow <- numeric(0)
time_grow <- system.time({
  for (i in 1:50000) {
    grow <- c(grow, i^2)
  }
})
time_grow["elapsed"]   # machine-dependent; watch it against the next block

pre <- numeric(50000)
time_pre <- system.time({
  for (i in seq_len(50000)) {
    pre[i] <- i^2
  }
})
time_pre["elapsed"]    # much faster: the memory was reserved once

identical(grow, pre)   # TRUE: same result, very different cost
```

Now a genuine loop job: a per-decade table of mean life expectancy. Each decade draws on two gapminder survey waves, so a small loop with a filter is a perfectly reasonable tool:

```r
decades <- seq(1950, 2000, by = 10)
decade_table <- data.frame(decade = decades, mean_life_exp = numeric(length(decades)))
for (i in seq_along(decades)) {
  rows <- gapminder |> filter(year >= decades[i], year < decades[i] + 10)
  decade_table$mean_life_exp[i] <- mean(rows$lifeExp)
}
decade_table
# ten rows; each decade draws on two survey waves
```

The same job in split-apply-combine style splits the whole table by continent, maps a one-row summary over each piece, and binds the pieces back together:

```r
continent_summaries <- gapminder |>
  split(gapminder$continent) |>
  map(\(df) data.frame(
    continent = unique(df$continent),
    n_countries = n_distinct(df$country),
    mean_life_exp = mean(df$lifeExp)
  )) |>
  list_rbind()
continent_summaries
# five rows, one per continent
```

Notice what the comparison teaches: the loop was fine, but the map pipeline states the intent (split by continent, summarize, combine) in the same order you would say it aloud. When both tools work, prefer the one whose code reads like the sentence in your head. And once you notice yourself writing the same pipeline a third time, you are ready for Module 09.

## Key Takeaways

- Vectorize first; reach for iteration only when steps depend on each other, side effects are involved, or the task is small glue code.
- `seq_along()` beats `1:length(x)` because it behaves correctly on empty vectors, and pre-allocating results avoids the copy-on-every-pass trap.
- `while` runs while a condition holds and `repeat` until a `break`; something in the body must move the exit condition.
- `apply()` handles matrix margins, `lapply()` returns lists, `vapply()` enforces a declared output type, and `tapply()` gives one-call grouped summaries.
- `sapply()` is avoided because its output type depends on the data; `vapply()` and purrr's typed maps make the contract explicit.
- purrr's `map()` family plus `list_rbind()` is the modern split-apply-combine idiom; `walk()` handles side effects; `safely()` and `possibly()` keep one bad piece from sinking the run.

## Checklist before Module 09

- [ ] I can rewrite a growing-vector loop as a pre-allocated one and demonstrate the speed difference with `system.time()`.
- [ ] I can explain what `apply(x, 1, f)` and `apply(x, 2, f)` do to a matrix in one sentence each.
- [ ] I computed mean life expectancy by continent for 2007 three ways: `tapply()`, `split()` plus `map()`, and one of them again from memory.
- [ ] I can state, without looking, why this course avoids `sapply()` and what `vapply()` does instead.
- [ ] I have wrapped a fragile function with `safely()` and seen the error come back as data.
- [ ] I built a table with `map()` plus `list_rbind()` and can draw the split-apply-combine diagram from memory.

**Next:** Module 09 - Writing functions, where the pipelines you have been retyping become named, tested, reusable tools.

## Free YouTube video and hands-on practice

Open the [free Module 08 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-08-loops-and-iteration). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
