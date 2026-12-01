# ============================================================
# Module 02 - R syntax, variables and basic data types
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# ---- 1. Variables and assignment ----------------------------
# A variable is a name that points at a value. Assign with <-.
cement_price <- 650          # one 50 kg bag, in KES (illustrative value)
paint_price <- 4200
total_bill <- cement_price * 3 + paint_price
total_bill                   # 6150
print(total_bill)            # 6150 (print() makes output explicit)

# Reassignment replaces the old value; the right side runs first.
x <- 10
x <- x + 5
x                            # 15

# Naming rules: letters, digits, dots and underscores are allowed,
# but a name cannot start with a digit and cannot contain spaces.
cement_price <- 650          # valid
daily_sales_2026 <- 42       # valid
# 2nd_price <- 100           # invalid: cannot start with a digit
# total bill <- 100          # invalid: cannot contain a space
# TRUE <- 1                  # invalid: reserved word

# Reserved words belong to R itself: TRUE, FALSE, NA, NULL, Inf,
# NaN, if, else, for, while, repeat, function, in, next, break,
# and the type-specific NAs such as NA_integer_ and NA_character_.
# T and F are technically ordinary variables, but they act as
# shorthand for TRUE and FALSE, so never use them as names.

# ---- 2. The core atomic types --------------------------------
cement_price <- 650          # numeric: R's default number type
bags_ordered <- 3L           # integer: the trailing L forces whole numbers
is_delivered <- TRUE         # logical: TRUE or FALSE only
supplier <- "Kamama Hardware"    # character: text in quotes

class(cement_price)          # "numeric"
typeof(cement_price)         # "double" (a 64-bit floating point number)
class(bags_ordered)          # "integer"
typeof(bags_ordered)         # "integer"
class(is_delivered)          # "logical"
class(supplier)              # "character"

# Two further types exist; dates get their own module (Module 06).
complex_number <- 5 + 2i
class(complex_number)        # "complex"
order_date <- as.Date("2026-03-14")
class(order_date)            # "Date"

# ---- 3. The coercion hierarchy --------------------------------
# A vector holds values of ONE type. Mixing types forces R to
# demote every value to the most flexible type present:
# logical < integer < numeric < character.
c(TRUE, 2L)                  # 1 2       everything became integer
c(TRUE, 2L, 3.5)             # 1 2 3.5   everything became numeric
c(TRUE, 2L, 3.5, "four")     # "TRUE" "2" "3.5" "four"  all became text
class(c(TRUE, 2L, 3.5, "four"))    # "character"

ledger <- c(650, 720, "690")     # one stray text value...
class(ledger)                # "character"  ...changes the whole vector
paste0("Bag: ", 650)         # "Bag: 650"  paste coerces numbers to text

# ---- 4. Explicit conversions and their traps ------------------
as.numeric("650")            # 650
as.numeric(TRUE)             # 1
as.numeric(FALSE)            # 0
as.numeric("3,5")            # NA, plus the warning
                             # "NAs introduced by coercion" (comma decimals
                             # cannot be parsed)

prices_text <- c("650", "720", "3,5", "free")
as.numeric(prices_text)      # 650 720 NA NA (with a warning)
sum(is.na(as.numeric(prices_text)))    # 2: count what failed to convert

as.integer(7.9)              # 7   (digits after the point are dropped)
as.integer(-7.9)             # -7  (truncation is toward zero)
as.integer("42")             # 42
as.character(650)            # "650"
as.logical(0)                # FALSE
as.logical(2)                # TRUE (any nonzero number)
as.logical("TRUE")           # TRUE
as.logical("banana")         # NA

# ---- 5. Comparison operators ----------------------------------
# Comparisons return logical values: one per element of the vector.
prices <- c(650, 720, 690)
prices >= 700                # FALSE TRUE FALSE
prices == 690                # FALSE FALSE TRUE
prices != 690                # TRUE TRUE FALSE
prices < 720                 # TRUE FALSE TRUE

# A small class roster (defined here; reused in the exercises).
roster <- c("Amina", "Baraka", "Chebet", "Dennis")
ages <- c(14, 19, 23, 17)
ages >= 18                   # FALSE TRUE TRUE FALSE
roster[ages >= 18]           # "Baraka" "Chebet"

# == compares, = assigns. Use <- for assignment in this course.
supplier == "kamama hardware"    # FALSE: R is case sensitive

# Floating point arithmetic is approximate:
0.1 + 0.2 == 0.3             # FALSE
sprintf("%.17f", 0.1 + 0.2)  # "0.30000000000000004"
all.equal(0.1 + 0.2, 0.3)    # TRUE: the safe way to compare decimals

# ---- 6. Logical operators -------------------------------------
stocked <- c(TRUE, TRUE, FALSE)
ordered_today <- c(TRUE, FALSE, FALSE)
stocked & ordered_today      # TRUE FALSE FALSE  (element-wise AND)
stocked | ordered_today      # TRUE TRUE FALSE   (element-wise OR)
!stocked                     # FALSE FALSE TRUE  (element-wise NOT)

# && and || work on single TRUE/FALSE values and short-circuit:
TRUE || stop("never runs")   # TRUE: the right side is never evaluated
FALSE && stop("never runs")  # FALSE: same idea, mirrored

# Since R 4.3, c(TRUE, FALSE) && TRUE raises an error: && expects
# length-one inputs. Rule: & and | for vectors, && and || for
# single values inside if() and while().

# ---- 7. %in% and is.* predicates ------------------------------
counties <- c("Mombasa", "Kisumu", "Nakuru", "Turkana")
"Nairobi" %in% counties      # FALSE
"Turkana" %in% counties      # TRUE
c("Nairobi", "Kisumu") %in% counties    # FALSE TRUE

is.numeric(prices)           # TRUE
is.numeric(TRUE)             # FALSE: logical values are not numeric
is.integer(bags_ordered)     # TRUE
is.double(cement_price)      # TRUE
is.character(supplier)       # TRUE
is.logical(stocked)          # TRUE
is.na(c(650, NA, 690))       # FALSE TRUE FALSE
is.null(NULL)                # TRUE

# ---- 8. NA versus NULL ----------------------------------------
# NA is a missing VALUE that occupies a slot. NULL is the absence
# of an object; it vanishes inside c().
receipt <- c(650, NA, 690)
length(receipt)              # 3: NA occupies a real slot
length(c(650, NULL, 690))    # 2: NULL contributes nothing

mean(receipt)                # NA: one missing value poisons the summary
mean(receipt, na.rm = TRUE)  # 670
sum(receipt, na.rm = TRUE)   # 1340
is.na(receipt)               # FALSE TRUE FALSE
is.null(receipt)             # FALSE: receipt exists; one element is NA

# ---- 9. Code style basics -------------------------------------
# Consistent style makes code easier to read, share, and debug:
#   - assign with <-, not =
#   - snake_case names: truck_load_kes
#   - spaces around operators and after commas
#   - two spaces of indentation per level
truck_load_kes <- 90         # readable at a glance
TruckLoadKES <- 90           # works, but camelCase is not the course style
truck.load <- 90             # legal, but dots in names can collide with
                             # R's internal method names, so avoid them

# Done. Tick Module 02 in PROGRESS.md and move to the exercises.
