# Module 02 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Your first variables (Easy)

1. Create four variables in `exercises.R`: `county_name <- "Turkana"`, `cement_bags <- 12L`, `unit_price <- 650`, and `is_paid <- FALSE`.
2. Print the `class()` of each variable.
3. Compute `total_cost <- cement_bags * unit_price` and print it.
4. Reassign `is_paid <- TRUE` and print it again.

## Exercise 2 - Predict the type (Easy)

For each vector below, write down your prediction of its `class()` in a comment, then run `class()` to check yourself:

```r
a <- c(TRUE, TRUE)
b <- c(TRUE, 5L)
c <- c(5L, 2.5)
d <- c(2.5, "650")
```

1. Predict and verify the class of `a`, `b`, `c`, and `d`.
2. In one comment sentence each, say which level of the coercion hierarchy won and why.

## Exercise 3 - Rescue the order sheet (Medium)

A supplier sent an order list as text:

```r
orders <- c("12", "10,", "08", "no order")
```

1. Convert `orders` with `as.numeric()` and observe the warning and the `NA`s.
2. Use `sum(is.na(...))` to count how many entries failed to convert.
3. Compute the total number of bags ordered with `sum(..., na.rm = TRUE)`.
4. In a comment, explain in your own words why `"10,"` failed while `"08"` succeeded.

## Exercise 4 - Who can register (Medium)

A training cohort is stored in two vectors:

```r
roster <- c("Amina", "Baraka", "Chebet", "Dennis", "Eunice")
ages <- c(14, 19, 23, 17, 31)
```

1. Build the logical vector `adults <- ages >= 18` and print it.
2. Use `sum(adults)` to count the adults.
3. Use subsetting to print the names of the adults only.
4. Build `teens_or_young <- ages >= 18 & ages < 25` and print it.
5. Check membership: is `"Kilifi"` in `c("Kilifi", "Turkana", "Garissa")`? Is `"Nairobi"`?

## Exercise 5 - NA versus NULL (Medium)

```r
stock <- c(25, NA, 40, 10)
```

1. Print `length(stock)`.
2. Print `mean(stock)` and `mean(stock, na.rm = TRUE)`.
3. Print `sum(stock, na.rm = TRUE)`.
4. Print `length(c(25, NULL, 40))` and explain in a comment why it is not 3.
5. Print `is.na(stock)`.

## Exercise 6 - Predicates and %in% (Medium)

1. Create `mixed_receipt <- c(650, "paid", 690)` and use `is.numeric()` on it. In a comment, state the class you would expect and why.
2. Verify with `class(mixed_receipt)`.
3. Using the counties vector from the lesson (`counties <- c("Mombasa", "Kisumu", "Nakuru", "Turkana")`), check whether `"Nakuru"` and `"Eldoret"` are each `%in%` it.
4. Use `is.na()` on `c(650, NA, 690)` and `is.null()` on `NULL`.

## Exercise 7 - Market day receipt (Hard)

A market vendor logs three items with one missing price:

```r
items <- c("cement", "paint", "brush")
unit_price <- c(650, 4200, NA)
quantity <- c(3, 1, 4)
```

1. Print `class(unit_price)` and explain in a comment why `NA` does not change the type.
2. Compute `line_total <- unit_price * quantity` and print it.
3. Compute `payable <- sum(line_total, na.rm = TRUE)` and print it.
4. Compute `missing <- sum(is.na(line_total))` and print it.
5. Build the message `paste0("Payable: ", payable, " KES; lines missing price: ", missing)` and print it.
6. Create `budget <- 6000` and `over_budget <- payable > budget`, then print `over_budget`.
