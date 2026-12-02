# Module 03 - Vectors and vectorized operations

**Estimated time:** 5 hours
**Prerequisites:** Module 02 - R syntax, variables and basic data types
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Create vectors with `c()`, `seq()`, `rep()`, and `seq_len()`, and control their repetition patterns.
2. Predict the type of a mixed vector from the coercion hierarchy.
3. Name vector elements and extract values by position, by name, by logical condition, and by exclusion.
4. Use `which()`, `which.max()`, `which.min()`, and `%in%` to locate and subset values.
5. Predict what the recycling rule produces and recognize its warning.
6. Compute summaries (`sum`, `mean`, `median`, `min`, `max`, `range`, `sd`, `var`, `cumsum`, `diff`, `pmax`, `pmin`, `sort`, `order`, `rank`) with correct handling of missing values via `na.rm`.
7. Apply all of the above to the gapminder columns, including Kenya-only subsets.

Vectors are the atoms of R: nearly everything you compute is a vector or is built from them. In this module you master creating, naming, indexing, and summarizing them, then put every skill to work on the course gapminder dataset (1704 rows, 142 countries, 1952-2007). The companion script is `03_vectors.R`.

## 1. Vectors: the atoms of R

Load the course dataset now; it lives in a data frame whose columns are themselves vectors, so everything you learn applies to real data immediately.

```r
source(file.path("data", "gapminder", "load_data.R"))   # creates `gapminder`
```

A vector is a sequence of values of one type. Even a single number is a vector, of length 1:

```r
length(650)                # 1
cement_prices <- c(650, 720, 690)    # c() combines values into a vector
cement_prices              # 650 720 690
length(cement_prices)      # 3
```

The columns of gapminder are vectors too:

```r
nrow(gapminder)            # 1704
ncol(gapminder)            # 6
names(gapminder)           # "country" "continent" "year" "lifeExp" "pop" "gdpPercap"
```

## 2. Creating vectors: c(), seq(), rep(), seq_len()

`c()` is the general tool; the others generate regular patterns for you.

```r
seq(1952, 2007, by = 5)    # 1952 1957 1962 1967 1972 1977 1982 1987 1992 1997 2002 2007
seq(0, 1, by = 0.25)       # 0.00 0.25 0.50 0.75 1.00
rep("KES", times = 3)      # "KES" "KES" "KES"
rep(1:3, each = 2)         # 1 1 2 2 3 3
rep(c("bus", "matatu"), times = c(2, 3))
# "bus" "bus" "matatu" "matatu" "matatu"
seq_len(4)                 # 1 2 3 4
seq_len(0)                 # integer(0): an empty vector, not an error
```

`seq_len(0)` returning an empty vector instead of failing is why experienced R programmers prefer it over hand-built counters: it stays correct even when the data is empty.

## 3. Coercion inside vectors

Vectors are homogeneous, so mixing types applies the Module 02 hierarchy (logical < integer < numeric < character):

```r
c(TRUE, 2L)                # 1 2       everything became integer
c(TRUE, 2L, 3.5)           # 1 2 3.5   everything became numeric
c(TRUE, 2L, 3.5, "four")   # "TRUE" "2" "3.5" "four"  all became text
class(c(TRUE, 2L, 3.5, "four"))    # "character"

ledger <- c(650, 720, "690")    # one stray text value
class(ledger)              # "character"
```

## 4. Naming vector elements

Names make code self-documenting. Assign them with `names()` and use them to extract values:

```r
counties <- c("Mombasa", "Kisumu", "Nakuru")
day_sales <- c(120, 85, 60)
names(day_sales) <- counties
day_sales                  # values 120 85 60, printed under their names
names(day_sales)           # "Mombasa" "Kisumu" "Nakuru"

day_sales["Kisumu"]        # 85, with the name travelling along
day_sales[c("Monday", "Wednesday")]    # not defined here: names must match
```

That last line would return `NA` twice, because the names are counties, not weekdays; a good reminder that name-based subsetting only finds exact, existing names.

## 5. Indexing and subsetting

Square brackets extract from a vector. R counts from 1, accepts negative indices to drop positions, and accepts logical vectors to keep positions:

```r
cement_prices <- c(650, 720, 690)
cement_prices[1]           # 650 (R counts from 1)
cement_prices[c(1, 3)]     # 650 690
cement_prices[-2]          # 650 690 (negative index drops a position)
cement_prices[c(TRUE, FALSE, TRUE)]    # 650 690
cement_prices[length(cement_prices)]   # 690: the last element
cement_prices[10]          # NA: out of range does not error
cement_prices[cement_prices > 700]     # 720
```

## 6. which(), which.max(), and %in% subsetting

`which()` converts a logical vector into the positions where it is `TRUE`; `which.max()` and `which.min()` jump straight to the extremes. `%in%` tests membership for each element on the left:

```r
which(cement_prices > 700)     # 2
which.max(cement_prices)       # 3: position of the largest value
which.min(cement_prices)       # 1: position of the smallest value

counties <- c("Mombasa", "Kisumu", "Nakuru")
counties %in% c("Nakuru", "Eldoret")    # FALSE FALSE TRUE
counties[counties %in% c("Nakuru", "Eldoret")]    # "Nakuru"
```

## 7. Vectorized arithmetic and the recycling rule

Arithmetic in R is vectorized: operations apply element by element with no loops. A length-one operand is recycled across the whole vector:

```r
cement_prices + 50         # 700 770 740
cement_prices * 2          # 1300 1440 1380
cement_prices / 100        # 6.5 7.2 6.9
cement_prices ^ 2          # 422500 518400 476100
```

When two operands have different lengths, R recycles the shorter one from its beginning. If the longer length is an exact multiple of the shorter, this is silent; otherwise R still computes a result but also emits a warning:

```r
cement_prices + c(10, 20, 30)    # 660 740 720: matched lengths, no warning

cement_prices + c(10, 20)  # 660 740 700, plus a warning:
# Warning: longer object length is not a multiple of shorter object length
# (wording may vary slightly by R version)
```

Treat that warning as a review request: it almost always means the two vectors were never meant to be paired.

## 8. Summary functions and missing values

R ships with a rich set of one-call summaries. Each is vectorized in, scalar out:

```r
costs <- c(600, 700, 800)
sum(costs)                 # 2100
mean(costs)                # 700
median(costs)              # 700
min(costs)                 # 600
max(costs)                 # 800
range(costs)               # 600 800
sd(costs)                  # 100
var(costs)                 # 10000
cumsum(c(12, 15, 9, 20))   # 12 27 36 56
diff(c(12, 15, 9, 20))     # 3 -6 11
pmax(c(3, 9, 2), c(5, 1, 7))   # 5 9 7
pmin(c(3, 9, 2), c(5, 1, 7))   # 3 1 2
sort(c(90, 20, 55))        # 20 55 90
sort(c(90, 20, 55), decreasing = TRUE)    # 90 55 20
order(c(90, 20, 55))       # 2 3 1: positions of the values in sorted order
rank(c(90, 20, 55))        # 3 1 2: each value's rank
```

Missing values propagate through every one of them until you pass `na.rm = TRUE`:

```r
temps <- c(29, 31, NA, 27)
mean(temps)                # NA
mean(temps, na.rm = TRUE)  # 29
sum(temps, na.rm = TRUE)   # 87
max(temps, na.rm = TRUE)   # 31
which(is.na(temps))        # 3
```

## 9. Practice on the gapminder data

Now everything at once. The dataset has no missing values, which lets you concentrate on the mechanics:

```r
gdp <- gapminder$gdpPercap
length(gdp)                # 1704
head(gdp, 3)               # the first three values of the column
range(gdp)                 # the smallest and largest gdpPercap in the data
anyNA(gapminder)           # FALSE

log_gdp <- log10(gdp)      # log10 tames values that span orders of magnitude
range(log_gdp)             # same spread, far smaller scale
```

`which.max()` plus row indexing identifies a whole record:

```r
top_row <- which.max(gdp)
gapminder[top_row, c("country", "year", "gdpPercap")]
# the record holder: run it and see
```

The same pattern finds the lowest life expectancy in the dataset, which the verified gapminder facts place in Rwanda in 1992:

```r
sad_row <- which.min(gapminder$lifeExp)
gapminder[sad_row, c("country", "year", "lifeExp")]    # Rwanda, 1992
round(gapminder$lifeExp[sad_row], 1)                   # 23.6
```

Kenya appears exactly 12 times (once per survey year), so a comparison plus subsetting extracts its full history:

```r
is_kenya <- gapminder$country == "Kenya"
sum(is_kenya)              # 12
kenya <- gapminder[is_kenya, ]
nrow(kenya)                # 12
kenya$year                 # 1952 1957 1962 1967 1972 1977 1982 1987 1992 1997 2002 2007
mean(kenya$lifeExp)        # Kenya's average life expectancy across the 12 years
tail(kenya$gdpPercap, 1)   # Kenya's 2007 gdpPercap

east_africa <- gapminder[gapminder$country %in% c("Kenya", "Uganda", "Tanzania"), ]
nrow(east_africa)          # 36 (3 countries x 12 years)
```

## Key Takeaways

- A vector is a homogeneous sequence; even `650` is a vector of length 1, and data frame columns are vectors.
- `c()` combines, `seq()` and `seq_len()` generate ranges, and `rep()` repeats values in patterns you control.
- Index with positive positions, negative positions (drop), logical vectors (keep), or names.
- The recycling rule repeats a shorter vector; a non-multiple length triggers a warning you should not ignore.
- Summaries such as `mean()` return `NA` in the presence of missing values until you pass `na.rm = TRUE`.
- `which.max()` plus row indexing turns "what is the extreme?" into "which record holds it?".

## Checklist before Module 04

- [ ] I can build the same vector with `c()`, `seq()`, `rep()`, and `seq_len()`.
- [ ] I can index a vector four ways: positive, negative, logical, and by name.
- [ ] I can predict when recycling happens and when it warns.
- [ ] I know why `mean()` returns `NA` and how `na.rm` fixes it.
- [ ] I can pull out Kenya's 12 rows from gapminder and compute a summary from them.
- [ ] `03_vectors.R` runs top to bottom in a fresh session.

**Next:** Module 04 - Strings and text basics, where you will tame messy text with the same vectorized mindset you used on numbers here.

## Free YouTube video and hands-on practice

Open the [free Module 03 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-03-vectors-and-vectorization). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
