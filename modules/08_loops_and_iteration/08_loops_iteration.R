# ============================================================
# Module 08 - Loops and iteration
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(dplyr)
library(purrr)
library(readr)

# gapminder is loaded once and reused across sections.
source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Three ways to iterate --------------------------------
# Vectorization first, then the apply family and purrr, then a
# for loop when steps genuinely depend on each other or when the
# loop performs side effects such as printing or writing files.

# ---- 2. for loops: seq_along and pre-allocation --------------
counties <- c("Turkana", "Kilifi", "Garissa")
for (county in counties) {
  print(paste("Preparing dashboard for", county))
}
# "Preparing dashboard for Turkana"
# "Preparing dashboard for Kilifi"
# "Preparing dashboard for Garissa"

for (i in seq_along(counties)) {
  print(paste(i, counties[i]))
}
# "1 Turkana"
# "2 Kilifi"
# "3 Garissa"

empty <- character(0)
1:length(empty)    # 1 0: the loop body would run twice on nothing
seq_along(empty)   # integer(0): zero iterations, as it should be

n <- 10
squares <- numeric(n)
for (i in seq_len(n)) {
  squares[i] <- i^2
}
squares   # 1 4 9 16 25 36 49 64 81 100

# ---- 3. while and repeat -------------------------------------
balance <- 500
target <- 2000
months <- 0
while (balance < target) {
  balance <- balance + 200
  months <- months + 1
}
months    # 8
balance   # 2100

i <- 1
repeat {
  print(paste("pass", i))
  i <- i + 1
  if (i > 3) break
}
# "pass 1"
# "pass 2"
# "pass 3"

# ---- 4. apply() on a matrix ----------------------------------
savings <- matrix(
  c(120, 250, 90,
    200, 150, 110),
  nrow = 2, byrow = TRUE,
  dimnames = list(c("mombasa_team", "kisumu_team"),
                  c("jan", "feb", "mar"))
)
apply(savings, 1, sum)    # 460 460: total per team (rows)
apply(savings, 2, mean)   # 160 200 100: monthly averages (columns)

# ---- 5. lapply() and vapply() --------------------------------
teams <- list(
  mombasa = c(120, 250, 90),
  kisumu = c(200, 150, 110),
  eldoret = c(80)
)
lapply(teams, sum)                  # a named list: 460, 460, 80
vapply(teams, sum, numeric(1))      # a named double vector: 460 460 80
vapply(teams, length, integer(1))   # 3 3 1

# sapply() would also answer here, but its output type changes
# with the data: a vector when every result has length 1, a
# matrix when every result shares a longer length, a list
# otherwise. vapply() forces you to declare the type up front
# and stops with an error when reality disagrees, which is why
# this course writes vapply() and treats sapply() as a trap.

# ---- 6. tapply(): grouped summaries --------------------------
gapminder_2007 <- gapminder |> filter(year == 2007)
tapply(gapminder_2007$lifeExp, gapminder_2007$continent, mean)
# five continental means, one per level of continent

tapply(gapminder_2007$country, gapminder_2007$continent, \(x) length(unique(x)))
# number of countries represented per continent in 2007

# ---- 7. purrr: map() and friends -----------------------------
by_continent <- split(gapminder_2007, gapminder_2007$continent)
by_continent |> map(\(df) nrow(df))    # a list of five row counts
map_dbl(by_continent, \(df) mean(df$lifeExp))     # five means, named
map_chr(by_continent, \(df) unique(df$continent))
# "Africa" "Americas" "Asia" "Europe" "Oceania", named by component
map_lgl(by_continent, \(df) any(is.na(df$lifeExp)))
# FALSE FALSE FALSE FALSE FALSE: gapminder has no missing values

# ---- 8. map2(), pmap(), and walk() ---------------------------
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

# ---- 9. safely() and possibly() ------------------------------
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

# ---- 10. Case study: loops versus vectorization --------------
# A growing vector copies itself on every pass:
grow <- numeric(0)
time_grow <- system.time({
  for (i in 1:50000) {
    grow <- c(grow, i^2)
  }
})
time_grow["elapsed"]   # machine-dependent; compare with the next block

# Pre-allocation reserves the memory once:
pre <- numeric(50000)
time_pre <- system.time({
  for (i in seq_len(50000)) {
    pre[i] <- i^2
  }
})
time_pre["elapsed"]    # much faster than time_grow

identical(grow, pre)   # TRUE: same result, very different cost

# A small per-decade table built with a for loop:
decades <- seq(1950, 2000, by = 10)
decade_table <- data.frame(decade = decades, mean_life_exp = numeric(length(decades)))
for (i in seq_along(decades)) {
  rows <- gapminder |> filter(year >= decades[i], year < decades[i] + 10)
  decade_table$mean_life_exp[i] <- mean(rows$lifeExp)
}
decade_table
# ten rows; each decade draws on two gapminder survey waves

# The same job as split-apply-combine, the modern way:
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

# Done. Tick Module 08 in PROGRESS.md and move to the exercises.
