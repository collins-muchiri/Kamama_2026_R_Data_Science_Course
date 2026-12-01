# Module 03 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Build and repeat

```r
survey_years <- seq(1952, 2007, by = 5)
survey_years
# 1952 1957 1962 1967 1972 1977 1982 1987 1992 1997 2002 2007
length(survey_years)     # 12

rep("KES", times = 3)    # "KES" "KES" "KES"
rep(1:3, each = 2)       # 1 1 2 2 3 3
rep(c("bus", "matatu"), times = c(2, 3))
# "bus" "bus" "matatu" "matatu" "matatu"

seq_len(4)               # 1 2 3 4
seq_len(0)               # integer(0)
```

`each` repeats every element a fixed number of times, while a `times` vector repeats each element a different number of times. `seq_len(0)` returns an empty vector rather than erroring, which is what makes it safe to use in programs.

## Exercise 2 - Indexing drill

```r
prices <- c(650, 720, 690)
prices[1]                # 650
prices[-2]               # 650 690
prices[c(3, 1)]          # 690 650
prices[prices > 700]     # 720
prices[length(prices)]   # 690
prices[10]               # NA
```

Out-of-range indexing returns `NA` instead of erroring so that vectorized code does not crash midway; the missing value flags the request for a position that does not exist.

## Exercise 3 - Names and coercion

```r
sales <- c(120, 85, 60)
day_names <- c("Monday", "Tuesday", "Wednesday")
names(sales) <- day_names
sales                    # 120 85 60 under Monday, Tuesday, Wednesday

sales["Tuesday"]         # 85
sales[c("Monday", "Wednesday")]    # 120 60

c(sales, "rest day")     # all six values become text
class(c(sales, "rest day"))    # "character"
```

Appending the string `"rest day"` pulls the whole vector up the coercion hierarchy to character, exactly as in Module 02.

## Exercise 4 - The recycling rule

```r
c(100, 200, 300) + c(1, 2)
# 101 202 301, plus the warning:
# longer object length is not a multiple of shorter object length
```

The shorter vector repeats: 1 pairs with 100 and 300, 2 pairs with 200. To express the same idea without a warning, make the lengths match:

```r
c(100, 200, 300) + c(1, 2, 1)    # 101 202 301, no warning
```

`c(100, 200, 300) + 5` never warns because a length-one operand is recycled silently across every element; that is the standard, intended use of the rule.

## Exercise 5 - NA-aware summaries

```r
temps <- c(29, 31, NA, 27, 25)
mean(temps)                     # NA
mean(temps, na.rm = TRUE)       # 28
sum(temps, na.rm = TRUE)        # 112
max(temps, na.rm = TRUE)        # 31
range(temps, na.rm = TRUE)      # 25 31
which(is.na(temps))             # 3
```

Any single `NA` contaminates a summary, so the result is `NA` until `na.rm = TRUE` tells R to compute over the known values only. `which(is.na())` locates the gap at position 3.

## Exercise 6 - Meet gapminder

```r
source(file.path("data", "gapminder", "load_data.R"))

nrow(gapminder)     # 1704
ncol(gapminder)     # 6
names(gapminder)    # "country" "continent" "year" "lifeExp" "pop" "gdpPercap"
length(unique(gapminder$country))    # 142
unique(gapminder$year)
# 1952 1957 1962 1967 1972 1977 1982 1987 1992 1997 2002 2007
anyNA(gapminder)    # FALSE
```

Because the dataset contains no missing values, `na.rm = TRUE` is optional here; the habit still matters, because real datasets almost always have gaps.

## Exercise 7 - Kenya only

```r
is_kenya <- gapminder$country == "Kenya"
sum(is_kenya)       # 12
kenya <- gapminder[is_kenya, ]
nrow(kenya)         # 12
kenya$year
# 1952 1957 1962 1967 1972 1977 1982 1987 1992 1997 2002 2007
mean(kenya$lifeExp)     # Kenya's average life expectancy, 1952-2007
tail(kenya$pop, 1)      # Kenya's 2007 population
tail(kenya$gdpPercap, 1)    # Kenya's 2007 gdpPercap
```

Kenya appears exactly once per survey year, so the comparison produces 12 `TRUE`s and the subset holds the full 1952-2007 history. The last values of the numeric columns are read off the console.

## Exercise 8 - Three neighbours

```r
east_africa <- gapminder[gapminder$country %in% c("Kenya", "Uganda", "Tanzania"), ]
nrow(east_africa)     # 36 (3 countries x 12 years)

kenya_gdp <- east_africa$gdpPercap[east_africa$country == "Kenya"]
uganda_gdp <- east_africa$gdpPercap[east_africa$country == "Uganda"]
tanzania_gdp <- east_africa$gdpPercap[east_africa$country == "Tanzania"]

means <- c(Kenya = mean(kenya_gdp),
           Uganda = mean(uganda_gdp),
           Tanzania = mean(tanzania_gdp))
means                 # one mean gdpPercap per country

sort(means)           # the three countries ranked lowest to highest
names(means)[which.max(means)]    # the country with the highest average

tapply(east_africa$gdpPercap, east_africa$country, mean)
# the same three means, computed in one call
```

The named vector combines computation and labeling, so `sort()` ranks countries rather than bare numbers, and `which.max()` on the names yields the leader directly. `tapply()` splits a vector by a grouping vector and summarizes each piece, which is the compact version of the three separate subsetting steps.

## Where to go next

Tick Module 03 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 04.
