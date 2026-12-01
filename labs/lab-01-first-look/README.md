# Lab 01 - First look: the calculator, variables, and types

Supports Module 01 (getting set up with R and RStudio) and Module 02 (R syntax
and data types). Estimated time: 45-60 minutes.

## The story

You have just joined the records desk at Kilimani Health Centre. The matron
asks for a quick weekly attendance summary, and she also wants to know why one
of the weekly totals looks blank in the register. Before any packages or data
frames, this lab has you doing what every analysis starts with: typing
expressions, storing values in variables, and predicting what R will do.

## What you will practice

- Using R as a calculator, including integer division and remainders
- Creating vectors with `c()` and naming their elements
- Computing summaries with `sum()`, `mean()`, `median()`, `min()`, and `max()`
- Handling one missing value (`NA`) deliberately, not by accident
- Predicting the `class()` of values before running them, then checking
- Watching a coercion chain change the type of a whole vector

## Tasks

1. **Calculator warm-up.** The clinic orders 45 insecticide-treated bed nets
   at 350 KES each, with a 5 percent bulk discount on the subtotal. Compute
   the subtotal, the discounted total, and (for practice) the remainder when
   45 nets are divided into packs of 4. Try it in the console first, then in
   starter.R.
2. **Build the vector.** Create a numeric vector `weekly_patients` with six
   weekly outpatient totals for Kilimani Health Centre. Choose your own
   plausible totals, but leave the fourth week as `NA`: that week the register
   page was torn out and nobody recorded the count. Give the elements the
   names `week_1` through `week_6`, then retrieve the fifth week by name.
3. **Summarize the week.** Run `sum(weekly_patients)` and observe. Then
   compute the total, mean, median, minimum, and maximum with
   `na.rm = TRUE`. Use `which.max()` to find the busiest recorded week and
   `sum(is.na(weekly_patients))` to count the missing entries.
4. **Predict, then check, the classes.** Before running each line, write your
   prediction in a comment for the `class()` of `12L`, `12.5`, `"12"`,
   `TRUE`, `NA`, `c(412, 388)`, and `c(412, "388")`. Then run `class()` on
   each and grade yourself honestly.
5. **Break the type rule once, on purpose.** Build a vector that mixes two
   numbers with the text `"not recorded"`, observe the coercion, then apply
   `as.numeric()` to it and read the warning carefully.

## Hints

- Module 02 shows `class()` and the coercion chain (logical -> integer ->
  double -> character); every prediction in task 4 comes from that chain.
- The `na.rm` argument appears in the summary section of Module 02; it is
  your tool for task 3.
- `which.max()` returns a position, not a value - combine it with indexing
  and `names()` to say which week it was.

## Starter and solution

Work through the numbered `# TODO` markers in `starter.R` top to bottom; each
TODO is one or two lines of code. Open `solution.R` only after you have
attempted the step, and compare with the `#>` comments, which show the
expected printed output.

## Expected output

By the end you should have, in a fresh session:

- A calculator section whose printed results match arithmetic you can verify
  by hand (the discounted bed-net total is the subtotal times 0.95).
- A named six-element vector `weekly_patients` whose fifth entry is still
  retrievable by name, e.g. `weekly_patients["week_5"]`.
- One summary line where `sum()` returns `NA` and one where it returns a
  number because `na.rm = TRUE` was used; the difference between those two
  lines is the entire point of the NA discussion.
- A `class()` prediction written in a comment for every value in task 4,
  each marked right or wrong after running the code.
- A coerced vector that prints every value in quotes, plus the warning that
  `as.numeric()` prints for the non-numeric entry.

## Self-check questions

1. Why does `sum(weekly_patients)` return `NA`, and what exactly does the
   `na.rm` argument change?
2. What is the class of a bare `NA`? Which specialized missing values, such
   as `NA_integer_`, exist, and why do they matter inside vectors?
3. When you combine `412` and `"455"` in one vector, what happens to both
   values, and why does R behave this way?
4. Why is it useful that every element of a vector must have one type, even
   though it occasionally forces a coercion you did not want?
