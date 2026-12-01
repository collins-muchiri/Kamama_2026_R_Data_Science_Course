# Module 04 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Combine and count

```r
paste("Kilifi", "County")                       # "Kilifi County"
paste0("KE-", 1:3)                              # "KE-1" "KE-2" "KE-3"
str_c(c("Mombasa", "Kisumu"), collapse = " | ") # "Mombasa | Kisumu"

paste("Order", NA)    # "Order NA" (NA pasted as the literal text "NA")
str_c("Order", NA)    # NA (str_c treats NA as missing)

str_length("Murang'a")    # 8
```

`paste()` quietly converts `NA` to the two-character text `"NA"`, which can hide a real data gap inside a report; `str_c()` propagates the missing value instead.

## Exercise 2 - Slice the plate

```r
plate <- "KE-2026-NBO"
str_length(plate)          # 11
str_sub(plate, 4, 7)       # "2026"
str_sub(plate, 9, 11)      # "NBO"
str_sub(plate, -3)         # "NBO"
str_sub("0712345678", 2)   # "712345678"
paste0("+254", str_sub("0712345678", 2))    # "+254712345678"
```

Negative positions count from the end, so `str_sub(plate, -3)` and `str_sub(plate, 9, 11)` agree on this string. Omitting the end position means "to the end of the string".

## Exercise 3 - Tidy and pad

```r
messy <- c("  nairobi ", "MOMBASA", " kisumu")
str_to_title(str_trim(messy))    # "Nairobi" "Mombasa" "Kisumu"

str_pad("42", width = 6, side = "left", pad = "0")    # "000042"
str_pad("Nairobi", width = 10, side = "right")        # "Nairobi   "
```

Functions compose because they all take and return character vectors: trim first, then re-case, reading pipelines from the inside out.

## Exercise 4 - County search

```r
counties <- c(
  "Mombasa", "Kwale", "Kilifi", "Tana River", "Lamu",
  "Taita Taveta", "Garissa", "Wajir", "Mandera", "Marsabit",
  "Isiolo", "Meru", "Tharaka Nithi", "Embu", "Kitui",
  "Machakos", "Makueni", "Nyandarua", "Nyeri", "Kirinyaga",
  "Murang'a", "Kiambu", "Turkana", "West Pokot", "Samburu",
  "Trans Nzoia", "Uasin Gishu", "Elgeyo Marakwet", "Nandi", "Baringo",
  "Laikipia", "Nakuru", "Narok", "Kajiado", "Kericho",
  "Bomet", "Kakamega", "Vihiga", "Bungoma", "Busia",
  "Siaya", "Kisumu", "Homa Bay", "Migori", "Kisii",
  "Nyamira", "Nairobi"
)

sum(str_detect(counties, "^M"))    # 6: Mombasa, Mandera, Marsabit, Machakos, Makueni, Migori
str_subset(counties, "^T")
# "Tana River" "Taita Taveta" "Tharaka Nithi" "Turkana" "Trans Nzoia"

sum(str_detect(counties, " "))     # 8
sum(str_detect(counties, "'"))     # 1  (only Murang'a)
str_count("Mississippi", "s")      # 4
```

The `^` anchor restricts matches to the start of each name, which is why `"Taita Taveta"` matches `^T` but a county containing a `t` elsewhere would not.

## Exercise 5 - Phone normalizer

```r
phones <- c("0712345678", "0110223344", "0799123456", "254733987654")
step1 <- str_replace_all(phones, "^0", "+254")
step1    # "+254712345678" "+254110223344" "+254799123456" "254733987654"

result <- str_replace_all(step1, "^254", "+254")
result   # "+254712345678" "+254110223344" "+254799123456" "+254733987654"

str_detect(result, "^\\+254")    # TRUE TRUE TRUE TRUE
```

After the first pass, converted numbers begin with `+`, so the pattern `^254` cannot match them again; it only fires on strings still starting with a bare `254`. Anchoring to the start is what makes the two passes idempotent.

## Exercise 6 - Regex drills

```r
str_detect(c("ac", "abc", "abbc", "adc"), "ab*c")
# TRUE TRUE TRUE FALSE  (* allows zero b's; "adc" has a d instead)

str_detect(c("color", "colour"), "colou?r")
# TRUE TRUE  (the u is optional)

str_detect(c("45062", "4506"), "[0-9]{5}")
# TRUE FALSE  ({5} demands exactly five digits)

str_detect(c("1.5", "1x5"), "1\\.5")
# TRUE FALSE  ("\\." is a literal dot, not the wildcard)

str_detect(c("0712345678", "07123456", "254712345678"), "^0\\d{9}$")
# TRUE FALSE FALSE  (ten digits starting with 0 only)

str_extract("Receipt 45062 cleared", "[0-9]+")
# "45062"
```

Reading patterns aloud is the fastest way to debug them: `"^0\\d{9}$"` is "a zero, nine more digits, nothing else".

## Exercise 7 - Mining gapminder names

```r
source(file.path("data", "gapminder", "load_data.R"))

sum(str_detect(gapminder$country, "Kenya"))    # 12

guinea <- str_subset(unique(gapminder$country), "Guinea")
guinea                       # every country name containing "Guinea"
str_detect(guinea, "Guinea") # TRUE for every element

country_names <- unique(gapminder$country)
country_names[which.max(str_length(country_names))]    # the longest name
str_length(country_names[which.max(str_length(country_names))])    # its length

str_extract("Rwanda 1992", "\\d{4}")    # "1992"
as.numeric(str_extract("Rwanda 1992", "\\d{4}"))    # 1992
```

The country column stores 12 rows per country (1704 rows across 142 countries), so a row-level `str_detect()` counts repeat visits rather than distinct names; deduplicating with `unique()` first gives the shortlist view. `str_extract()` returns text, so the final step converts the year to numeric for any further arithmetic.

## Where to go next

Tick Module 04 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 05.
