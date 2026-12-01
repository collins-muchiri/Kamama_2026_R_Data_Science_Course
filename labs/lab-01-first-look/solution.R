# ============================================================
# Lab 01 - First look: the calculator, variables, and types
# Course: Kamama_2026_R_Data_Science_Course
#
# Worked solution for lab-01-first-look. Run this file top to
# bottom. Expected outputs are shown as #> comments. A fresh
# session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# ---- 1. Calculator warm-up -----------------------------------
2 + 3 * 4
#> 14 (multiplication binds tighter than addition)
(2 + 3) * 4
#> 20 (parentheses change the order)

bed_net_subtotal <- 45 * 350
bed_net_subtotal
#> 15750

bed_net_total <- bed_net_subtotal * 0.95
bed_net_total
#> 14962.5

45 %% 4
#> 1 (45 nets in packs of 4 leave 1 net over)

# ---- 2. Build the weekly vector ------------------------------
# Six weekly outpatient totals for Kilimani Health Centre.
# The fourth week was never recorded: the register page was
# torn out, so the honest representation of that week is NA,
# not 0 and not a guess.
weekly_patients <- c(412, 388, 455, NA, 430, 396)
names(weekly_patients) <- paste0("week_", seq_along(weekly_patients))
weekly_patients
#> week_1 week_2 week_3 week_4 week_5 week_6
#>    412    388    455     NA    430    396

length(weekly_patients)
#> 6

weekly_patients["week_5"]
#> week_5
#>    430

# ---- 3. Summarize the week -----------------------------------
sum(weekly_patients)
#> NA (a single missing value poisons the whole summary)

sum(weekly_patients, na.rm = TRUE)
#> 2081 (the total of the five recorded weeks)

mean(weekly_patients, na.rm = TRUE)
#> 416.2
median(weekly_patients, na.rm = TRUE)
#> 412
min(weekly_patients, na.rm = TRUE)
#> 388
max(weekly_patients, na.rm = TRUE)
#> 455

busiest <- which.max(weekly_patients)
#> which.max() ignores the NA and returns the position of the
#> largest recorded value
weekly_patients[busiest]
#> week_3
#>    455
names(weekly_patients)[busiest]
#> "week_3"

sum(is.na(weekly_patients))
#> 1

# ---- 4. Predict, then check, the classes ---------------------
# Predictions are written first; running the code grades them.
class(12L)
#> "integer"   (the L suffix requests an integer)
class(12.5)
#> "numeric"   (R's word for a double)
class("12")
#> "character" (quotes make text, always)
class(TRUE)
#> "logical"
class(NA)
#> "logical"   (a bare NA is a logical missing value)
class(c(412, 388))
#> "numeric"
class(c(412, "388"))
#> "character" (one quoted value coerced the whole vector)

# ---- 5. Break the type rule once, on purpose -----------------
mixed_register <- c(412, 455, "not recorded")
mixed_register
#> "412"         "455"         "not recorded"
class(mixed_register)
#> "character"

as.numeric(mixed_register)
#> 412 455 NA with a warning:
#> NAs introduced by coercion
# R turns what it can read into numbers and the rest into NA.
# This is why you should never rely on silent coercion for real
# data: parse text deliberately (Modules 12 and 14).

# ---- Takeaways -----------------------------------------------
# Even a single number is a vector of length 1. Vectors hold one
# type, summaries propagate NA unless you say otherwise, and
# coercion always flows toward the more flexible type. Modules
# 03 and onward build directly on these three facts.
