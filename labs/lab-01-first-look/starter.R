# ============================================================
# Lab 01 - First look: the calculator, variables, and types
# Course: Kamama_2026_R_Data_Science_Course
#
# Replace every # TODO below with working code, then run the
# file top to bottom (Ctrl+Enter line by line, or select all
# and click Run). A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# ---- 1. Calculator warm-up -----------------------------------
# The clinic orders 45 insecticide-treated bed nets at 350 KES
# each, with a 5 percent bulk discount on the subtotal.

# TODO 1a: compute the subtotal (45 nets at 350 KES each)

# TODO 1b: compute the discounted total (subtotal times 0.95)

# TODO 1c: compute the remainder when 45 nets are split into
#          packs of 4 (use the modulo operator %%)

# ---- 2. Build the weekly vector ------------------------------
# Six weekly outpatient totals for Kilimani Health Centre.
# The fourth week was never recorded, so it must stay NA.

# TODO 2a: create weekly_patients with c(): five plausible
#          totals of your own plus NA in the fourth position

# TODO 2b: name the elements week_1 through week_6

# TODO 2c: check the length with length() and retrieve the
#          fifth week by name

# ---- 3. Summarize the week -----------------------------------

# TODO 3a: run sum(weekly_patients) and observe the result

# TODO 3b: compute the total, mean, median, minimum, and
#          maximum with na.rm = TRUE

# TODO 3c: use which.max() to find the position of the busiest
#          recorded week, then print the week name and the value

# TODO 3d: count the missing entries with sum(is.na(...))

# ---- 4. Predict, then check, the classes ---------------------
# Write your prediction in a comment BEFORE running each line.

# TODO 4a: predict and check the class of 12L

# TODO 4b: predict and check the class of 12.5

# TODO 4c: predict and check the class of "12"

# TODO 4d: predict and check the class of TRUE

# TODO 4e: predict and check the class of NA

# TODO 4f: predict and check the class of c(412, 388)

# TODO 4g: predict and check the class of c(412, "388"),
#          then print the vector itself

# ---- 5. Break the type rule once, on purpose -----------------

# TODO 5a: build a vector with the numbers 412 and 455 plus the
#          text "not recorded", and print it

# TODO 5b: apply as.numeric() to that vector and read the
#          warning carefully
