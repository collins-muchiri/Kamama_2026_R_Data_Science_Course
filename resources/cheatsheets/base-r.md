# Base R Cheatsheet

A compact reference for the base R used throughout the course: assignment, types, vectors, missing values, and the everyday functions. Examples assume R 4.3 or newer.

## Assignment

| Task | Code |
|---|---|
| Assign a value | `x <- 5` |
| Reverse assignment | `5 -> x` (rarely used) |
| Function argument | `mean(x, na.rm = TRUE)` (use `=` here, never `<-`) |

## Data types and coercion

| Type | Example | Test | Convert |
|---|---|---|---|
| Double | `3.14` | `is.double()` | `as.numeric()` |
| Integer | `3L` | `is.integer()` | `as.integer()` |
| Character | `"Kenya"` | `is.character()` | `as.character()` |
| Logical | `TRUE` | `is.logical()` | `as.logical()` |

Coercion order when types mix: logical, then integer, then double, then character. So `c(1, "a", TRUE)` becomes `c("1", "a", "TRUE")`.

## Vectors and indexing

```r
x <- c(10, 20, 30, 40, 50)
x[2]         # one element: 20
x[c(1, 4)]   # positions 1 and 4
x[-1]        # everything except position 1
x[x > 25]    # logical subsetting
x[2:4]       # a range
length(x); unique(x)
```

## NA handling

| Task | Code |
|---|---|
| Test for missing | `is.na(x)` |
| Count missing | `sum(is.na(x))` |
| Mean ignoring NA | `mean(x, na.rm = TRUE)` |
| NA in logic | `NA == NA` returns `NA`, never `TRUE`; use `is.na()` |
| Drop or replace | `tidyr::drop_na()`, `tidyr::replace_na()` |

## Data frames and tibbles

```r
df1 <- data.frame(county = c("Turkana", "Kilifi"), n = c(12, 30))
df2 <- tibble::tibble(county = c("Turkana", "Kilifi"), n = c(12, 30))
```

Tibbles print compactly and never partially match names; they are the course default.

## Common functions

| Function | Does |
|---|---|
| `seq(1, 10, by = 2)` | regular sequence |
| `rep("a", 3)` | repeat values |
| `sort(x)` | ordered values |
| `order(x)` | positions that sort `x` |
| `table(x)` | counts per value |
| `summary(df)` | quick per-column summary |
| `head(df)` / `tail(df)` | first / last rows |
| `str(df)` | structure at a glance |

## Control flow

```r
if (x > 10) {
  "high"
} else {
  "low"
}

ifelse(x > 10, "high", "low")            # base; loose about types
dplyr::if_else(x > 10, "high", "low")    # strict about types

for (value in x) {
  print(value)
}

stopifnot(length(x) > 0)                 # fail fast on bad inputs
```

## Function definition

```r
#' Round numbers for reporting
#'
#' @param x A numeric vector.
#' @param digits Digits to round to.
#' @return The rounded vector.
round_clean <- function(x, digits = 1) {
  stopifnot(is.numeric(x))
  round(x, digits = digits)
}
```

## Getting help

| Task | Code |
|---|---|
| Function help | `?mean` or `help("mean")` |
| Search topics | `??"missing values"` |
| See examples | `example(mean)` |
| Vignettes | `browseVignettes("dplyr")` |

---

Official function documentation: https://www.rdocumentation.org/ and the tidyverse style guide: https://style.tidyverse.org/
