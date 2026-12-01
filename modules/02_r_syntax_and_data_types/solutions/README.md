# Module 02 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Your first variables

```r
county_name <- "Turkana"
cement_bags <- 12L
unit_price <- 650
is_paid <- FALSE

class(county_name)     # "character"
class(cement_bags)     # "integer"
class(unit_price)      # "numeric"
class(is_paid)         # "logical"

total_cost <- cement_bags * unit_price
total_cost             # 7800

is_paid <- TRUE
is_paid                # TRUE
```

The `L` suffix is what makes `cement_bags` an integer; without it, `12` would be numeric. Reassignment with `<-` simply points the name at a new value.

## Exercise 2 - Predict the type

```r
a <- c(TRUE, TRUE)
b <- c(TRUE, 5L)
c <- c(5L, 2.5)
d <- c(2.5, "650")

class(a)     # "logical"
class(b)     # "integer"  (TRUE became 1)
class(c)     # "numeric"  (integer lost to numeric)
class(d)     # "character" (2.5 became "2.5")
```

Each time, the most flexible type in the hierarchy (logical < integer < numeric < character) won and pulled every element up to its level.

## Exercise 3 - Rescue the order sheet

```r
orders <- c("12", "10,", "08", "no order")
orders_num <- as.numeric(orders)      # 12 NA 8 NA, with a coercion warning
sum(is.na(orders_num))                # 2
sum(orders_num, na.rm = TRUE)         # 20
```

`"08"` parses because leading zeros are allowed in numbers, while `"10,"` and `"no order"` contain characters that are not part of a number, so `as.numeric()` returns `NA` for them and warns.

## Exercise 4 - Who can register

```r
roster <- c("Amina", "Baraka", "Chebet", "Dennis", "Eunice")
ages <- c(14, 19, 23, 17, 31)

adults <- ages >= 18
adults                  # FALSE TRUE TRUE FALSE TRUE
sum(adults)             # 3
roster[adults]          # "Baraka" "Chebet" "Eunice"

teens_or_young <- ages >= 18 & ages < 25
teens_or_young          # FALSE TRUE TRUE FALSE FALSE

"Kilifi" %in% c("Kilifi", "Turkana", "Garissa")    # TRUE
"Nairobi" %in% c("Kilifi", "Turkana", "Garissa")   # FALSE
```

`&` combines the two comparisons element by element, and subsetting the roster with a logical vector keeps only the `TRUE` positions. `%in%` returns one logical value per item on its left.

## Exercise 5 - NA versus NULL

```r
stock <- c(25, NA, 40, 10)
length(stock)                   # 4
mean(stock)                     # NA
mean(stock, na.rm = TRUE)       # 25
sum(stock, na.rm = TRUE)        # 75
length(c(25, NULL, 40))         # 2
is.na(stock)                    # FALSE TRUE FALSE FALSE
```

`NA` occupies a real slot, so it drags `mean()` down to `NA` until you pass `na.rm = TRUE`. `NULL` has length zero and disappears inside `c()`, which is why the last vector has only two elements.

## Exercise 6 - Predicates and %in%

```r
mixed_receipt <- c(650, "paid", 690)
is.numeric(mixed_receipt)     # FALSE
class(mixed_receipt)          # "character"

counties <- c("Mombasa", "Kisumu", "Nakuru", "Turkana")
"Nakuru" %in% counties        # TRUE
"Eldoret" %in% counties       # FALSE

is.na(c(650, NA, 690))        # FALSE TRUE FALSE
is.null(NULL)                 # TRUE
```

The numeric values in `mixed_receipt` were coerced to text by the hierarchy, so the vector is character and no longer numeric. That is exactly why `is.numeric()` returns `FALSE`.

## Exercise 7 - Market day receipt

```r
items <- c("cement", "paint", "brush")
unit_price <- c(650, 4200, NA)
quantity <- c(3, 1, 4)

class(unit_price)             # "numeric"
line_total <- unit_price * quantity
line_total                    # 1950 4200 NA

payable <- sum(line_total, na.rm = TRUE)
payable                       # 6150

missing <- sum(is.na(line_total))
missing                       # 1

paste0("Payable: ", payable, " KES; lines missing price: ", missing)
# "Payable: 6150 KES; lines missing price: 1"

budget <- 6000
over_budget <- payable > budget
over_budget                   # TRUE
```

`NA` is itself typed (it remembers being numeric), so it sits quietly inside a numeric vector and propagates through arithmetic until an `na.rm = TRUE` argument skips it. The final comparison reuses the type system from Exercise 4 to turn a number into a decision-ready logical value.

## Where to go next

Tick Module 02 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 03.
