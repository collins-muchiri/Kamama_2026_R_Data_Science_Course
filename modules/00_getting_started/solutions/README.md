# Module 00 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. There is no single right answer here; the values and habits are what matter.

## Exercise 1 - Your first script

Your `first_script.R` should contain exactly these two commands:

```r
R.version.string
cat("Hello, data science!")
```

Running them line by line prints, in the console:

```
[1] "R version 4.4.1 (2024-06-14)"   # your version and date may differ
Hello, data science!
```

The `[1]` is R's way of saying "this result starts at element 1 of the output" - harmless, and explained in Module 02. If `R.version.string` reports a version older than 4.3, reinstall R from https://cran.r-project.org/ before continuing.

## Exercise 2 - Make the greeting yours

One possible version, with the text changed but the function identical:

```r
cat("I am learning R in 2026!")
```

Output in the console:

```
I am learning R in 2026!
```

Notice the pattern: `cat()` prints whatever you pass it, and the quotes only define where the text starts and stops. A common first error is a missing closing quote; if the console shows `+` waiting for more input, press Esc and retype the line.

## Exercise 3 - State your goal

One possible example, written as a comment at the top of the script:

```r
# By the end of this course I want to analyze and visualize
# my organization's program data and publish the results as a report.
```

Anything specific and motivating is a good answer. Keep it - learners who pin a concrete goal finish multi-week courses far more often than those who do not.

## Where to go next

Tick Module 00 in `PROGRESS.md`, then open `modules/01_r_rstudio_ecosystem/README.md` and continue in numeric order.
