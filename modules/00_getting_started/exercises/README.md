# Module 00 - Exercises

Work through these in order. Write your code in a new script (`first_script.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the setup steps directly, (Medium) asks you to combine two ideas.

## Exercise 1 - Your first script (Easy)

1. In RStudio, create a new script: File > New File > R Script. Save it as `first_script.R` inside this module folder (`modules/00_getting_started/`).
2. Type the two environment-check commands from the lesson:

```r
R.version.string
cat("Hello, data science!")
```

3. Run each line with the cursor on it: Ctrl+Enter (Windows/Linux) or Cmd+Return (Mac).

**Check yourself:** the first line prints your R version (for example `R version 4.4.1 (2024-06-14)`), the second prints `Hello, data science!` in the console.

## Exercise 2 - Make the greeting yours (Easy)

1. Change the text inside `cat()` to a greeting of your own, for example `"I am learning R in 2026!"`.
2. Save the script (Ctrl+S) and re-run the line.

**Check yourself:** the console shows your new greeting. If you see an error such as `unexpected symbol`, look for a missing quote or comma - errors are normal, and Module 10 is dedicated to reading them.

## Exercise 3 - State your goal (Medium)

1. At the top of `first_script.R`, add a comment line starting with `#` that states, in one sentence, what you want to build by the end of this course.

**Check yourself:** a comment starts with `#` and R never tries to run it. Comments are how you leave notes for your future self - you will use them in every module from now on.
