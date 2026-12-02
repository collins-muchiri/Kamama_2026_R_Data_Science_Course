# Module 02 - R syntax, variables and basic data types

**Estimated time:** 4 hours
**Prerequisites:** Module 01 - R, RStudio and the R ecosystem
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Store values in variables with `<-`, follow R's naming rules, and apply the course naming style.
2. Identify the four core atomic types (logical, integer, numeric, character) and recognize complex numbers and dates as further types you will meet later in the course.
3. Predict the result of implicit coercion using the hierarchy logical < integer < numeric < character.
4. Convert types explicitly with `as.numeric()`, `as.integer()`, `as.character()`, and `as.logical()`, and avoid the classic conversion traps.
5. Use comparison operators (`==`, `!=`, `<`, `>=`) and logical operators (`&`, `|`, `!`), and explain when `&&` and `||` are required instead.
6. Test membership with `%in%` and validate types with the `is.*` predicate family.
7. Distinguish `NA` (a missing value) from `NULL` (an absent object) and handle missing data with `is.na()` and `na.rm`.

Module 01 got R running and showed you around RStudio. This module teaches the language itself: how to store values, how R classifies them, and how it converts between types behind your back. The examples use market prices in Kenyan shillings (KES) and a small class roster, all defined inside the code so you can verify every output by hand. The companion script `02_syntax_and_types.R` contains the same code in runnable form.

## 1. Variables and assignment

A variable is a name that points at a value. The assignment operator `<-` stores the value on the right under the name on the left. Reserve `=` for arguments inside function calls; the course style is `<-` everywhere else.

```r
cement_price <- 650        # one 50 kg bag, in KES (illustrative value)
paint_price <- 4200
total_bill <- cement_price * 3 + paint_price
total_bill                 # 6150
```

Reassignment replaces the old value. The right side is computed first, which is why `x <- x + 5` works:

```r
x <- 10
x <- x + 5                 # the current x (10) plus 5
x                          # 15
```

Names may contain letters, digits, dots, and underscores, but they cannot start with a digit, cannot contain spaces, and a handful of reserved words are off limits:

```r
cement_price <- 650        # valid: snake_case
daily_sales_2026 <- 42     # valid: digits after the first character
# 2nd_price <- 100         # invalid: names cannot start with a digit
# total bill <- 100        # invalid: names cannot contain spaces
# TRUE <- 1                # invalid: TRUE is a reserved word
```

Reserved words belong to R itself: `TRUE`, `FALSE`, `NA`, `NULL`, `Inf`, `NaN`, `if`, `else`, `for`, `while`, `repeat`, `function`, `in`, `next`, `break`, and type-specific missing values such as `NA_integer_`. `T` and `F` are technically ordinary variables that R treats as shorthand for `TRUE` and `FALSE`; never use them as names, because overwriting them produces bugs that are very hard to find.

## 2. The core atomic types

Every value in R has a type. The four you will use daily are logical, integer, numeric, and character. `class()` reports the type from the user's point of view, while `typeof()` reports how R stores it internally.

```r
cement_price <- 650              # numeric: R's default number type
bags_ordered <- 3L               # integer: the trailing L forces whole numbers
is_delivered <- TRUE             # logical: TRUE or FALSE only
supplier <- "Kamama Hardware"    # character: text in quotes

class(cement_price)        # "numeric"
typeof(cement_price)       # "double" (a 64-bit floating point number)
class(bags_ordered)        # "integer"
class(is_delivered)        # "logical"
class(supplier)            # "character"
```

A plain number such as `650` is always numeric. To insist on an integer, add the `L` suffix. R also has further types that you will meet later in the course: complex numbers, and a proper date type.

```r
complex_number <- 5 + 2i
class(complex_number)      # "complex"

order_date <- as.Date("2026-03-14")
class(order_date)          # "Date"   (Module 06 covers dates properly)
```

## 3. The coercion hierarchy

A vector holds values of one type. When you mix types inside `c()`, R quietly converts every value to the most flexible type present. The hierarchy, from least to most flexible, is:

**logical < integer < numeric < character**

```r
c(TRUE, 2L)                    # 1 2       everything became integer
c(TRUE, 2L, 3.5)               # 1 2 3.5   everything became numeric
c(TRUE, 2L, 3.5, "four")       # "TRUE" "2" "3.5" "four"
class(c(TRUE, 2L, 3.5, "four"))    # "character"
```

This explains a very common real-world surprise: one stray text value in a column turns the whole column into text.

```r
ledger <- c(650, 720, "690")   # one stray text value
class(ledger)                  # "character"  ...changes the whole vector
paste0("Bag: ", 650)           # "Bag: 650"  paste coerces numbers to text
```

## 4. Explicit conversions and their traps

The `as.*` family converts on purpose. Most conversions behave as expected, but three traps deserve attention.

Trap one: text that does not parse becomes `NA` with a warning, not an error. A comma decimal separator (common in spreadsheets saved with some locale settings) silently becomes missing.

```r
as.numeric("650")          # 650
as.numeric(TRUE)           # 1
as.numeric(FALSE)          # 0
as.numeric("3,5")          # NA, plus the warning "NAs introduced by coercion"

prices_text <- c("650", "720", "3,5", "free")
as.numeric(prices_text)    # 650 720 NA NA (with a warning)
sum(is.na(as.numeric(prices_text)))    # 2: count what failed to convert
```

Trap two: `as.integer()` truncates toward zero instead of rounding.

```r
as.integer(7.9)            # 7   (digits after the point are dropped)
as.integer(-7.9)           # -7  (toward zero, not floor)
as.integer("42")           # 42
as.character(650)          # "650"
```

Trap three: `as.logical()` accepts only a narrow set of inputs; anything else becomes `NA`.

```r
as.logical(0)              # FALSE
as.logical(2)              # TRUE (any nonzero number)
as.logical("TRUE")         # TRUE
as.logical("banana")       # NA
```

## 5. Comparison operators

Comparisons return logical values: one per element when you compare a vector. The roster below is defined in code, so every output is checkable by hand.

```r
prices <- c(650, 720, 690)
prices >= 700              # FALSE TRUE FALSE
prices == 690              # FALSE FALSE TRUE
prices != 690              # TRUE TRUE FALSE
prices < 720               # TRUE FALSE TRUE

roster <- c("Amina", "Baraka", "Chebet", "Dennis")
ages <- c(14, 19, 23, 17)
ages >= 18                 # FALSE TRUE TRUE FALSE
roster[ages >= 18]         # "Baraka" "Chebet"
```

Two details to remember. First, `==` compares while `=` assigns; typing one for the other is a classic bug. Second, R is case sensitive, and decimal arithmetic is approximate:

```r
supplier == "kamama hardware"    # FALSE: R is case sensitive

0.1 + 0.2 == 0.3           # FALSE
sprintf("%.17f", 0.1 + 0.2)    # "0.30000000000000004"
all.equal(0.1 + 0.2, 0.3)  # TRUE: the safe way to compare decimals
```

## 6. Logical operators

`&` (and), `|` (or), and `!` (not) work element by element on vectors, which is what you want inside filters and subsetting:

```r
stocked <- c(TRUE, TRUE, FALSE)
ordered_today <- c(TRUE, FALSE, FALSE)
stocked & ordered_today    # TRUE FALSE FALSE
stocked | ordered_today    # TRUE TRUE FALSE
!stocked                   # FALSE FALSE TRUE
```

`&&` and `||` are different: they expect single logical values, and they short-circuit, meaning the right side is not evaluated once the answer is already determined. They belong inside `if()` and `while()`:

```r
TRUE || stop("never runs")     # TRUE: the right side is never evaluated
FALSE && stop("never runs")    # FALSE: same idea, mirrored
```

Since R 4.3, using `&&` or `||` on a longer vector raises an error, so the old habit of mixing them up now fails loudly and immediately. The rule is simple: `&` and `|` for vectors, `&&` and `||` for single values.

## 7. %in% and is.* predicates

`%in%` asks, for each element on the left, whether it appears somewhere on the right. It is the friendliest way to test membership:

```r
counties <- c("Mombasa", "Kisumu", "Nakuru", "Turkana")
"Nairobi" %in% counties    # FALSE
"Turkana" %in% counties    # TRUE
c("Nairobi", "Kisumu") %in% counties    # FALSE TRUE
```

The `is.*` family answers yes/no questions about types without converting anything:

```r
is.numeric(prices)         # TRUE
is.numeric(TRUE)           # FALSE: logical values are not numeric
is.integer(bags_ordered)   # TRUE
is.double(cement_price)    # TRUE
is.character(supplier)     # TRUE
is.logical(stocked)        # TRUE
is.na(c(650, NA, 690))     # FALSE TRUE FALSE
is.null(NULL)              # TRUE
```

## 8. NA versus NULL

`NA` is a missing value: a genuine element that occupies a slot and means "unknown here". `NULL` is the absence of an object: it has length zero and vanishes when you try to collect it into a vector.

```r
receipt <- c(650, NA, 690)
length(receipt)            # 3: NA occupies a real slot
length(c(650, NULL, 690))  # 2: NULL contributes nothing
```

Missing values spread through calculations unless you tell R to ignore them with `na.rm = TRUE`:

```r
mean(receipt)              # NA: one missing value poisons the summary
mean(receipt, na.rm = TRUE)    # 670
sum(receipt, na.rm = TRUE)     # 1340
is.na(receipt)             # FALSE TRUE FALSE
is.null(receipt)           # FALSE: receipt exists; one element is NA
```

## 9. Code style basics

Consistent style makes your code easier to read, share, and debug. The course follows the tidyverse style guide conventions:

- Assign with `<-`, not `=`.
- Use `snake_case` for variable names: `truck_load_kes`, not `TruckLoadKES`.
- Put spaces around operators and after commas: `total <- price * quantity`, never `total<-price*quantity`.
- Indent two spaces per level inside functions and pipes.

```r
truck_load_kes <- 90       # readable at a glance
TruckLoadKES <- 90         # works, but camelCase is not the course style
truck.load <- 90           # legal, but dots in names can collide with
                           # R's internal method names, so avoid them
```

None of these rules change what the code does; they change how fast the next person (including you in three months) can understand it.

## Key Takeaways

- `<-` assigns; names are case sensitive, cannot start with a digit, and cannot use reserved words.
- The four core types are logical, integer, numeric, and character; complex numbers and dates also exist.
- Mixing types in a vector coerces everything to the most flexible type: logical < integer < numeric < character.
- `as.numeric()` on unparsable text returns `NA` with a warning, not an error; always check for new missing values after a conversion.
- `&` and `|` work element-wise on vectors; `&&` and `||` expect single values and short-circuit.
- `NA` is a missing value inside an object; `NULL` is the absence of an object.

## Checklist before Module 03

- [ ] I can create variables with `<-` and know which names are illegal.
- [ ] I can predict the type of a mixed vector using the coercion hierarchy.
- [ ] I know what `as.numeric("3,5")` returns and why.
- [ ] I can explain the difference between `NA` and `NULL` without looking it up.
- [ ] I know when to use `&` versus `&&`.
- [ ] `02_syntax_and_types.R` runs top to bottom in a fresh session.

**Next:** Module 03 - Vectors and vectorized operations, where the single values you stored today grow into the structures R does its real work with.

## Free YouTube video and hands-on practice

Open the [free Module 02 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-02-r-syntax-and-data-types). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
