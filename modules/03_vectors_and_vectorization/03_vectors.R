# ============================================================
# Module 03 - Vectors and vectorized operations
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# The course data loader creates the gapminder data frame used in
# section 9. It must run from the course project root.
source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Vectors: the atoms of R ------------------------------
# A vector is a sequence of values of ONE type. Even a single
# number is a vector of length 1.
length(650)                # 1
cement_prices <- c(650, 720, 690)    # c() combines values into a vector
cement_prices              # 650 720 690
length(cement_prices)      # 3

# The columns of gapminder are vectors too:
nrow(gapminder)            # 1704
ncol(gapminder)            # 6
names(gapminder)           # "country" "continent" "year" "lifeExp" "pop" "gdpPercap"

# ---- 2. Creating vectors: c(), seq(), rep(), seq_len() --------
seq(1952, 2007, by = 5)    # 1952 1957 1962 1967 1972 1977 1982 1987 1992 1997 2002 2007
seq(0, 1, by = 0.25)       # 0.00 0.25 0.50 0.75 1.00
rep("KES", times = 3)      # "KES" "KES" "KES"
rep(1:3, each = 2)         # 1 1 2 2 3 3
rep(c("bus", "matatu"), times = c(2, 3))
# "bus" "bus" "matatu" "matatu" "matatu"
seq_len(4)                 # 1 2 3 4
seq_len(0)                 # integer(0): an empty vector, not an error

# ---- 3. Coercion inside vectors -------------------------------
c(TRUE, 2L)                # 1 2       everything became integer
c(TRUE, 2L, 3.5)           # 1 2 3.5   everything became numeric
c(TRUE, 2L, 3.5, "four")   # "TRUE" "2" "3.5" "four"  all became text
class(c(TRUE, 2L, 3.5, "four"))    # "character"

ledger <- c(650, 720, "690")    # one stray text value
class(ledger)              # "character"  ...changes the whole vector

# ---- 4. Naming vector elements --------------------------------
counties <- c("Mombasa", "Kisumu", "Nakuru")
day_sales <- c(120, 85, 60)
names(day_sales) <- counties
day_sales                  # 120 85 60, printed under their names
names(day_sales)           # "Mombasa" "Kisumu" "Nakuru"

day_sales["Kisumu"]        # 85, with the name travelling along

# Name-based subsetting only finds exact, existing names:
day_sales["Monday"]        # NA (there is no element named "Monday")

# ---- 5. Indexing and subsetting -------------------------------
cement_prices <- c(650, 720, 690)
cement_prices[1]           # 650 (R counts from 1)
cement_prices[c(1, 3)]     # 650 690
cement_prices[-2]          # 650 690 (negative index drops a position)
cement_prices[c(TRUE, FALSE, TRUE)]    # 650 690
cement_prices[length(cement_prices)]   # 690: the last element
cement_prices[10]          # NA: out of range does not error
cement_prices[cement_prices > 700]     # 720

# ---- 6. which(), which.max(), and %in% subsetting -------------
which(cement_prices > 700)     # 2
which.max(cement_prices)       # 3: position of the largest value
which.min(cement_prices)       # 1: position of the smallest value

counties <- c("Mombasa", "Kisumu", "Nakuru")
counties %in% c("Nakuru", "Eldoret")    # FALSE FALSE TRUE
counties[counties %in% c("Nakuru", "Eldoret")]    # "Nakuru"

# ---- 7. Vectorized arithmetic and the recycling rule ----------
cement_prices + 50         # 700 770 740 (one value recycled across all)
cement_prices * 2          # 1300 1440 1380
cement_prices / 100        # 6.5 7.2 6.9
cement_prices ^ 2          # 422500 518400 476100

# Matched lengths: element by element, no warning.
cement_prices + c(10, 20, 30)    # 660 740 720

# Unmatched lengths: the short vector repeats, and R warns.
cement_prices + c(10, 20)  # 660 740 700, plus a warning:
# Warning: longer object length is not a multiple of shorter object
# length (wording may vary slightly by R version)

# ---- 8. Summary functions and missing values ------------------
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

# Missing values propagate until you pass na.rm = TRUE:
temps <- c(29, 31, NA, 27)
mean(temps)                # NA
mean(temps, na.rm = TRUE)  # 29
sum(temps, na.rm = TRUE)   # 87
max(temps, na.rm = TRUE)   # 31
which(is.na(temps))        # 3

# ---- 9. Practice on the gapminder data ------------------------
gdp <- gapminder$gdpPercap
length(gdp)                # 1704
head(gdp, 3)               # the first three values of the column
range(gdp)                 # the smallest and largest gdpPercap in the data
anyNA(gapminder)           # FALSE

log_gdp <- log10(gdp)      # log10 tames values that span orders of magnitude
range(log_gdp)             # same spread, far smaller scale

# Which country-year holds the highest gdpPercap?
top_row <- which.max(gdp)
gapminder[top_row, c("country", "year", "gdpPercap")]
# one row: the record holder. Run it and see.

# The lowest life expectancy in the whole dataset:
sad_row <- which.min(gapminder$lifeExp)
gapminder[sad_row, c("country", "year", "lifeExp")]    # Rwanda, 1992
round(gapminder$lifeExp[sad_row], 1)                   # 23.6

# Kenya appears exactly 12 times (once per survey year):
is_kenya <- gapminder$country == "Kenya"
sum(is_kenya)              # 12
kenya <- gapminder[is_kenya, ]
nrow(kenya)                # 12
kenya$year                 # 1952 1957 1962 1967 1972 1977 1982 1987 1992 1997 2002 2007
mean(kenya$lifeExp)        # Kenya's average life expectancy across the 12 years
tail(kenya$gdpPercap, 1)   # Kenya's 2007 gdpPercap

# Three neighbours, one subset:
east_africa <- gapminder[gapminder$country %in% c("Kenya", "Uganda", "Tanzania"), ]
nrow(east_africa)          # 36 (3 countries x 12 years)

# Done. Tick Module 03 in PROGRESS.md and move to the exercises.
