# Module 10 - Debugging and error handling

**Estimated time:** 4-5 hours
**Prerequisites:** Module 09 (Writing functions)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Read an R error message and identify both the call that failed and the diagnosis it offers.
2. Recognize the eight most common R error messages on sight and name their usual causes and fixes.
3. Isolate a fault using `traceback()`, `browser()`, `debug()`, and well-placed `message()` checkpoints.
4. Signal problems from your own functions with `stop()`, `warning()`, `message()`, and `stopifnot()`.
5. Wrap risky operations in `tryCatch()` and `try()` so a failure produces an informative result instead of a crash.
6. Load the binti household survey defensively, so a missing file yields a clear message rather than a broken session.
7. Apply a repeatable debugging workflow: reproduce, isolate, fix, verify.

## 1. Errors are messages, not insults

An error feels personal the first fifty times, but it is not. Every R error has the same two-part shape:

```
Error in "45" + 1 : non-numeric argument to binary operator
       ^^^^^^^^^    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
       the call     the diagnosis
```

The `Error in ...` part names the call that failed, and the text after the colon is what R objects to. Read errors from the bottom of the console, because the most recent one is printed last. In RStudio, errors also appear with buttons such as *Show Traceback* and *Rerun with Debug*, which we use in Section 3.

Three condition types matter, and they behave differently:

- **Error** - execution stops. Something is broken.
- **Warning** - execution continues, but the result may not be what you expect.
- **Message** - pure information; nothing is wrong.

To read errors without stopping this lesson, we use a small helper that catches an error and returns its message as text. Section 7 explains the `tryCatch()` machinery in full.

```r
show_error <- function(expr) {
  tryCatch(expr, error = function(e) conditionMessage(e))
}

show_error("45" + 1)
#> [1] "non-numeric argument to binary operator"
```

## 2. A field guide to common errors

Most errors you will ever meet belong to a small family. Learn these eight and you can diagnose almost any script in this course:

| Message | Usual cause | First fix to try |
| --- | --- | --- |
| `object 'x' not found` | Typo, wrong case, used before created | Check spelling; R is case sensitive; use Tab completion |
| `could not find function "x"` | Package not attached, or name misspelled | `install.packages()` once, `library()` each session |
| `unexpected symbol` | Missing comma or bracket in the line above | Re-read the previous line character by character |
| `unexpected 'else'` | `else` starts a new line at the top level | Write `} else {` on one line |
| `non-numeric argument to binary operator` | Arithmetic on text, e.g. `"45" + 1` | Convert with `as.numeric()`; set `col_types` on import |
| `subscript out of bounds` | Asking for a position that does not exist | Check `length()` and `names()` before indexing |
| `replacement has X rows, data has Y` | Vector assigned to a data frame has the wrong length | Check `nrow()`; pad with `NA` deliberately |
| `unused argument` | The function has no argument with that name | Check `args()` or the help page |
| `cannot open the connection` | Wrong path, missing file, wrong working directory | `file.path()`, `file.exists()`, Module 11 |

The module script triggers every one of these on purpose, each marked `# BROKEN ON PURPOSE - uncomment this line to see the error`, so you can see the real message and then fix it. Here are two of them live:

```r
alert_levels <- c("watch", "alert", "evacuation")
alert_levels[5]        # square brackets return NA silently - dangerous
#> [1] NA
show_error(alert_levels[[5]])
#> [1] "subscript out of bounds"

county_frame <- data.frame(county = c("Kisumu", "Mombasa", "Nakuru"))
show_error({
  county_frame$alerts_issued <- c(3, 7)
})
#> [1] "replacement has 2 rows, data has 3"
```

## 3. Interactive debugging: traceback(), browser(), and debug()

When an uncaught error stops you at the console, `traceback()` prints the chain of calls that led to it - invaluable when the visible failure is far from the true cause. Run it immediately after the error, in the console:

```r
# An experiment for your console (not inside a top-to-bottom script):
# deep_function   <- function(x) stop("problem deep inside: ", x)
# middle_function <- function(x) deep_function(x * 2)
# top_function    <- function(x) middle_function(x + 1)
# top_function(1)   # Error: problem deep inside: 2
# traceback()       # prints the three-call chain, innermost last
```

`browser()` pauses execution inside a function and gives you a prompt where you can inspect objects and run any R code. You control it with single keys: `n` for next statement, `s` to step into, `c` to continue, `Q` to quit. `debug(f)` opens the browser automatically at every call of `f`, `debugonce(f)` for one call only, and `undebug(f)` switches it off. For long scripts, `options(error = recover)` offers a menu of the call stack on every error; reset it with `options(error = NULL)` when you are done. These tools belong at the console or behind a commented line - never uncommented in a script that must run unattended.

## 4. Print and message debugging

The oldest debugging tool is still one of the best: place checkpoints in the code so you can see how far execution gets and what the values look like at each stage. `message()` prints immediately and goes to the error stream, so it is the right choice inside functions; `print()` shows objects; `cat()` prints plain text without quotes.

```r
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
```

Notice what the checkpoints revealed in the second call: a silent type conversion. That is often exactly the bug you are hunting.

## 5. stop(), warning(), and message()

Your own functions should talk. Use `message()` for progress notes, `warning()` for suspicious but survivable situations, and `stop()` for fatal problems.

```r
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
```

## 6. Defensive checks with stopifnot()

`stopifnot()` turns assumptions into errors - cheap insurance that catches broken inputs before they travel deep into an analysis.

```r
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
```

## 7. tryCatch() and try(): graceful failure

`tryCatch()` runs risky code and lets you decide what happens for each condition type. The handler receives the condition object, `conditionMessage()` extracts its text, and `finally` runs no matter what - ideal for cleanup.

```r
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
```

`try()` is the compact cousin: it returns the value, or a `"try-error"` object instead of crashing.

```r
result <- try(log("ten"), silent = TRUE)
inherits(result, "try-error")
#> [1] TRUE
```

## 8. Graceful loading of the binti survey

The habit to keep for the rest of the course: data loading should never crash a pipeline. A missing file becomes a clear message plus a `NULL`, and downstream code decides what to do.

```r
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
```

Call the same function with a wrong path and you get information, not a crash:

```r
binti_missing <- tryCatch(
  load_binti(file.path("data", "binti-rising", "not-a-real-file.csv")),
  error = function(e) NULL
)
#> load_binti: no file at 'data/binti-rising/not-a-real-file.csv'.
#> load_binti: check the working directory and the data/ folder.

is.null(binti_missing)
#> [1] TRUE
```

## 9. A repeatable debugging workflow

Adopt the same four steps every time, and debugging stops being a panic and becomes a procedure:

1. **Reproduce** - restart R (Session > Restart R) and run the failing script again. If it cannot be reproduced, it cannot be fixed.
2. **Isolate** - shrink the failure to the smallest snippet that still fails: run line by line with Ctrl+Enter, add `message()` checkpoints, use `traceback()` to find the failing call.
3. **Fix** - change one thing at a time. Prefer fixing the cause (a typo, a wrong type, a missing library) over hiding the symptom (wrapping everything in `tryCatch()`).
4. **Verify** - rerun the whole script top to bottom from a fresh session. A fix is only real when the full pipeline runs clean.

Record the fix in the script itself - never only in the console, where it will vanish the moment R restarts.

## Key Takeaways

- An error message has two parts: the failing call and the diagnosis; read the console bottom-up.
- Most errors belong to a small family: wrong name, missing package, broken syntax, wrong type, wrong shape, wrong path.
- `traceback()`, `browser()`, and `debug()` are interactive tools; `message()` checkpoints work everywhere, including unattended runs.
- `stop()`, `warning()`, and `stopifnot()` make your own functions fail loudly, early, and with humane messages.
- `tryCatch()` turns a crash into a decision: a missing file becomes a message and a `NULL`, not a dead script.

## Checklist before Module 11

- [ ] I can label the two parts of an error message and find the most recent error in the console.
- [ ] I have deliberately triggered and fixed all eight catalog errors from the module script.
- [ ] I have traced one failing function by adding my own `message()` checkpoints.
- [ ] I can write a `tryCatch()` with `error` and `finally` handlers without copying the lesson.
- [ ] The Module 10 script runs top to bottom on my machine, and my `exercises.R` holds my fixed versions.

**Next:** Module 11 - Working with files and paths, where you will learn how R actually finds files, so that `cannot open the connection` becomes rare.

## Free YouTube video and hands-on practice

Open the [free Module 10 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-10-debugging-and-error-handling). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
