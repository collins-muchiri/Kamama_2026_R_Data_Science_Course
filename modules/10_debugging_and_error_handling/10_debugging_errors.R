# ============================================================
# Module 10 - Debugging and error handling
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("readr")  # run once, first time only
library(readr)

# ---- 1. How to read an error message ----------------------

# Every R error has the same two-part shape:
#
#   Error in <the call that failed> : <the diagnosis>
#
# Read the console from the BOTTOM up: the most recent error is
# printed last. In RStudio, errors appear in red and offer buttons
# such as "Show Traceback" and "Rerun with Debug".

# Warnings and messages are NOT errors. A warning means "this ran,
# but check it"; a message is pure information. Only an error stops
# the script.

# A tiny helper used throughout this lesson: it runs code, catches
# any error, and returns the message as text so the script keeps
# going. Section 7 explains the tryCatch() machinery in full.
show_error <- function(expr) {
  tryCatch(expr, error = function(e) conditionMessage(e))
}

show_error("45" + 1)
#> [1] "non-numeric argument to binary operator"

show_error(not_a_real_function(1))
#> [1] "could not find function \"not_a_real_function\""

# ---- 2. A field guide to common errors --------------------

# Error 1: object not found -----------------------------------
# Cause: the name does not exist. Usual culprits: a typo, wrong
# capitalisation (R is case sensitive), or using an object before
# creating it.
cash_total_kes <- 450000
show_error(cash_total)
#> [1] "object 'cash_total' not found"

# BROKEN ON PURPOSE - uncomment this line to see the error
# print(Cash_Total_Kes)
# Fix: correct spelling and case, then rely on Tab completion.

# Error 2: could not find function ----------------------------
# Cause: (a) the function lives in a package you have not attached
# with library(), or (b) the name is misspelled.
show_error(ke_county_report(2026))
#> [1] "could not find function \"ke_county_report\""

# BROKEN ON PURPOSE - uncomment this line to see the error
# (only meaningful if library(readr) above is not attached)
# binti_head <- read_csv(file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
# Fix: install.packages("readr") once, library(readr) every session.

# Error 3: unexpected symbol / unexpected 'else' --------------
# Cause: a syntax mistake - a missing comma, an unclosed bracket,
# or an `else` that starts a new line at the top level of a script.

# BROKEN ON PURPOSE - uncomment this line to see the error
# county_frame <- data.frame(county = "Kisumu", cash = 45000 district = "Nyanza")
#> Error: unexpected symbol in "county_frame <- data.frame(county = \"Kisumu\", cash = 45000 district"
# Fix: put the comma back between the arguments.

# BROKEN ON PURPOSE - uncomment this line to see the error
# grade <- 84
# if (grade >= 80) {
#   band <- "distinction"
# }
# else {
#   band <- "pass"
# }
#> Error: unexpected 'else' in "else"
# Fix: keep `} else {` on ONE line, or put the whole if/else
# inside a function, where the parser keeps reading.

# Error 4: non-numeric argument to binary operator ------------
# Cause: arithmetic on something that is not numeric - usually a
# number that arrived as text from a file or the keyboard.
cash_text <- "45"
show_error(cash_text + 1)
#> [1] "non-numeric argument to binary operator"
# Fix: convert once, at the boundary: as.numeric(cash_text), or set
# the right col_types when importing (Module 12).

# Error 5: subscript out of bounds ----------------------------
# Cause: asking for a position that does not exist.
alert_levels <- c("watch", "alert", "evacuation")
alert_levels[5]        # no error - just NA. Silent wrongness!
#> [1] NA
show_error(alert_levels[[5]])
#> [1] "subscript out of bounds"
# Fix: check length() and names() first; prefer [[ for one element.

# Error 6: replacement has X rows, data has Y -----------------
# Cause: assigning a vector whose length does not match the data
# frame's number of rows.
county_frame <- data.frame(county = c("Kisumu", "Mombasa", "Nakuru"))
show_error({
  county_frame$alerts_issued <- c(3, 7)
})
#> [1] "replacement has 2 rows, data has 3"
# Fix: check nrow(), pad with NA deliberately, or recycle on purpose.

# Error 7: unused argument ------------------------------------
# Cause: the function has no argument with that name - usually a
# typo, or the argument belongs to a different function in the chain.
show_error(mean(1:5, trim2 = 0.1))
#> [1] "unused argument (trim2 = 0.1)"
# Fix: check args(function_name) or the help page ?function_name.

# Error 8: cannot open the connection -------------------------
# Cause: the path is wrong, the file is missing, or the working
# directory is not what you assume. (A companion warning names the
# file that could not be opened.)
show_error(readLines(file.path("data", "binti-rising", "not-here.csv")))
#> [1] "cannot open the connection"
# Fix: build paths with file.path(), check file.exists() first, and
# anchor them with here::here() (Module 11).

# ---- 3. Interactive debugging tools -----------------------

# These tools are interactive, so they appear here as commented
# walkthroughs. Type them at the console when a real error bites.

# traceback() -------------------------------------------------
# After an UNCAUGHT error stops you at the console, traceback()
# prints the chain of calls that led to it. Try this in a fresh
# console (not inside a top-to-bottom script):
#   deep_function   <- function(x) stop("problem deep inside: ", x)
#   middle_function <- function(x) deep_function(x * 2)
#   top_function    <- function(x) middle_function(x + 1)
#   top_function(1)   # Error: problem deep inside: 2
#   traceback()       # lists the calls on the stack

# browser() ---------------------------------------------------
# Pause inside a function and step through it. Put browser() on its
# own line; when the function runs, you get an interactive prompt
# where objects can be inspected and any R code executed:
#   summarise_cash <- function(x) {
#     browser()   # execution pauses here when the function runs
#     sum(x, na.rm = TRUE)
#   }
# Browser keys: n = next, s = step into, c = continue, Q = quit.

# debug() -----------------------------------------------------
# debug(summarise_cash) opens the browser at EVERY call;
# debugonce(summarise_cash) only for the next call;
# undebug(summarise_cash) switches it off.

# options(error = recover) ------------------------------------
# On error, R offers a menu of the calls on the stack; choose one
# to inspect its environment interactively. Reset afterwards with
# options(error = NULL). Useful while developing; leave it out of
# scripts that must run unattended.

# ---- 4. Print and message debugging -----------------------

# The oldest tool is still excellent: place checkpoints in the code
# so you can see how far execution gets and what values look like.

cash_by_county <- c(Kisumu = 450000, Mombasa = 610000, Nakuru = 380000)

total_cash <- function(x) {
  message("total_cash: received length ", length(x), ", class ", class(x)[1])
  if (!is.numeric(x)) {
    message("total_cash: not numeric, converting with as.numeric()")
    x <- as.numeric(x)
  }
  out <- sum(x, na.rm = TRUE)
  message("total_cash: computed ", out)
  out
}

total_cash(cash_by_county)
#> total_cash: received length 3, class numeric
#> total_cash: computed 1440000
#> [1] 1440000

total_cash(c("450000", "610000"))
#> total_cash: received length 2, class character
#> total_cash: not numeric, converting with as.numeric()
#> total_cash: computed 1060000
#> [1] 1060000

cat("Counties processed:", length(cash_by_county), "\n")
#> Counties processed: 3

# ---- 5. stop(), warning(), and message() ------------------

# Your own functions should talk:
#   message() - progress notes (printed immediately)
#   warning() - suspicious but survivable
#   stop()    - fatal; execution stops now

convert_to_kes <- function(amount, rate) {
  if (missing(amount) || missing(rate)) {
    stop("convert_to_kes() needs both `amount` and `rate`.")
  }
  if (!is.numeric(amount) || !is.numeric(rate)) {
    stop("`amount` and `rate` must be numeric.")
  }
  if (rate <= 0) {
    warning("rate is not positive; the result may be meaningless.")
  }
  message("Converting at ", rate, " KES per unit.")
  amount * rate
}

convert_to_kes(100, 129)
#> Converting at 129 KES per unit.
#> [1] 12900

convert_to_kes(100, -5)
#> Warning: rate is not positive; the result may be meaningless.
#> [1] -500

show_error(convert_to_kes("100", 129))
#> [1] "`amount` and `rate` must be numeric."

# ---- 6. Defensive checks with stopifnot() -----------------

# stopifnot() turns assumptions into errors - cheap insurance that
# catches broken inputs before they travel deep into an analysis.

summarise_cash <- function(cash_amounts) {
  stopifnot(
    is.numeric(cash_amounts),
    length(cash_amounts) > 0
  )
  round(mean(cash_amounts, na.rm = TRUE), 0)
}

summarise_cash(c(450000, 610000, 380000, NA))
#> [1] 480000

# BROKEN ON PURPOSE - uncomment this line to see the error
# summarise_cash(c("450000", "610000"))
#> Error: is.numeric(cash_amounts) is not TRUE
#   (recent R versions also name the call that failed)

# ---- 7. tryCatch() and try(): graceful failure ------------

# tryCatch() runs risky code and lets YOU decide what happens:
#
#   tryCatch(
#     <risky expression>,
#     warning = function(w) { ... },   # runs on warnings
#     error   = function(e) { ... },   # runs on errors
#     finally = { ... }                # always runs, use for cleanup
#   )

safe_log <- function(x) {
  tryCatch(
    log(x),
    warning = function(w) {
      message("safe_log: warning caught - ", conditionMessage(w))
      NA_real_
    },
    error = function(e) {
      message("safe_log: error caught - ", conditionMessage(e))
      NA_real_
    },
    finally = message("safe_log: finished")
  )
}

safe_log(c(1, 10))
#> safe_log: finished
#> [1] 0.000000 2.302585

safe_log(-1)
#> safe_log: warning caught - NaNs produced
#> safe_log: finished
#> [1] NA

safe_log("ten")
#> safe_log: error caught - non-numeric argument to mathematical function
#> safe_log: finished
#> [1] NA

# try() is the compact cousin: it returns the value, or a
# "try-error" object instead of crashing.
result <- try(log("ten"), silent = TRUE)
inherits(result, "try-error")
#> [1] TRUE

# ---- 8. Graceful loading of the binti survey --------------

# The habit to keep: data loading should never crash a pipeline.
# A missing file becomes a clear message, and downstream code can
# decide what to do.

binti_path <- file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")

load_binti <- function(path) {
  if (!file.exists(path)) {
    message("load_binti: no file at '", path, "'.")
    message("load_binti: check the working directory and the data/ folder.")
    return(NULL)
  }
  read_csv(path, show_col_types = FALSE, progress = FALSE)
}

binti <- tryCatch(
  load_binti(binti_path),
  error = function(e) {
    message("load_binti: read failed - ", conditionMessage(e))
    NULL
  }
)

if (is.null(binti)) {
  message("Skipping survey checks because the file is unavailable.")
} else {
  message("Survey loaded with ", ncol(binti), " columns.")
  message("Duplicated submission_id rows: ", sum(duplicated(binti$submission_id)))
}
#> Survey loaded with 15 columns.
#> Duplicated submission_id rows: 3

# The SAME function called on a wrong path gives information,
# not a crash:
binti_missing <- tryCatch(
  load_binti(file.path("data", "binti-rising", "not-a-real-file.csv")),
  error = function(e) NULL
)
#> load_binti: no file at 'data/binti-rising/not-a-real-file.csv'.
#> load_binti: check the working directory and the data/ folder.

is.null(binti_missing)
#> [1] TRUE

# ---- 9. A repeatable debugging workflow -------------------

# 1. REPRODUCE - restart R (Session > Restart R) and run the failing
#    script again. If it cannot be reproduced, it cannot be fixed.
# 2. ISOLATE - shrink the failure to the smallest snippet that still
#    fails: run line by line with Ctrl+Enter, add message()
#    checkpoints, use traceback() to find the failing call.
# 3. FIX - change ONE thing at a time. Prefer fixing the cause (a
#    typo, a wrong type, a missing library) over hiding the symptom
#    (wrapping everything in tryCatch()).
# 4. VERIFY - rerun the whole script top to bottom from a fresh
#    session. A fix is only real when the full pipeline runs clean.
#
# Record the fix in the script itself - never only in the console.

# Done. Tick Module 10 in PROGRESS.md and move to the exercises.
