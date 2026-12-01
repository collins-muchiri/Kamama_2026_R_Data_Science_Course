# Module 04 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

## Exercise 1 - Combine and count (Easy)

1. Use `paste()` to build `"Kilifi County"` from `"Kilifi"` and `"County"`.
2. Use `paste0()` on `"KE-"` and `1:3` to build three codes.
3. Use `str_c()` with `collapse` to turn `c("Mombasa", "Kisumu")` into `"Mombasa | Kisumu"`.
4. Print both `paste("Order", NA)` and `str_c("Order", NA)` and note the difference in a comment.
5. Print `str_length("Murang'a")`.

## Exercise 2 - Slice the plate (Easy)

With `plate <- "KE-2026-NBO"`:

1. Print `str_length(plate)`.
2. Extract the year with `str_sub()`.
3. Extract the final three characters two ways: with positive positions and with a negative position.
4. Use `str_sub()` on `"0712345678"` to remove the leading zero.
5. Use `paste0()` and your result from step 4 to build `"+254712345678"`.

## Exercise 3 - Tidy and pad (Easy)

```r
messy <- c("  nairobi ", "MOMBASA", " kisumu")
```

1. Trim and title-case `messy` in one pipeline so the result is `c("Nairobi", "Mombasa", "Kisumu")`.
2. Pad `"42"` to width 6 with zeros on the left, producing `"000042"`.
3. Pad `"Nairobi"` to width 10 with spaces on the right.

## Exercise 4 - County search (Medium)

Re-create the 47-county vector from the lesson (copy it from the lesson README or the script), then:

1. Use `sum(str_detect(counties, "^M"))` to count counties starting with M.
2. Use `str_subset(counties, "^T")` to list counties starting with T.
3. Count the counties whose names contain a space.
4. Count the counties whose names contain an apostrophe, and name the county in a comment.
5. Use `str_count()` to confirm that `"Mississippi"` contains four `s` characters.

## Exercise 5 - Phone normalizer (Medium)

```r
phones <- c("0712345678", "0110223344", "0799123456", "254733987654")
```

1. In two anchored `str_replace_all()` passes, convert every number to `+254` international format.
2. Print the final vector.
3. Verify with `str_detect(result, "^\\+254")` that every element passes.
4. Explain in a comment why the second pass cannot accidentally alter numbers already converted in the first pass.

## Exercise 6 - Regex drills (Medium)

For each item, write your prediction as a comment, then run the line to check:

1. `str_detect(c("ac", "abc", "abbc", "adc"), "ab*c")`
2. `str_detect(c("color", "colour"), "colou?r")`
3. `str_detect(c("45062", "4506"), "[0-9]{5}")`
4. `str_detect(c("1.5", "1x5"), "1\\.5")`
5. `str_detect(c("0712345678", "07123456", "254712345678"), "^0\\d{9}$")`
6. `str_extract("Receipt 45062 cleared", "[0-9]+")`

## Exercise 7 - Mining gapminder names (Hard)

Load the data first:

```r
source(file.path("data", "gapminder", "load_data.R"))
```

1. Compute `sum(str_detect(gapminder$country, "Kenya"))` and explain in a comment why the column has 1704 entries but the answer is 12.
2. Create `guinea <- str_subset(unique(gapminder$country), "Guinea")`, print it, then verify with `str_detect()` that every element contains `"Guinea"`.
3. Create `country_names <- unique(gapminder$country)` and find the longest name with `which.max(str_length(country_names))`. Print the name and its length.
4. Extract the year from `"Rwanda 1992"` with `str_extract()` and a four-digit pattern, then convert it to numeric with `as.numeric()`.
