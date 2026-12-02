# Module 04 - Strings and text basics

**Estimated time:** 5 hours
**Prerequisites:** Module 03 - Vectors and vectorized operations
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Combine text with `paste`, `paste0`, and `stringr::str_c`, and choose among them deliberately.
2. Measure, slice, re-case, trim, and pad character vectors with `str_length`, `str_sub`, `str_to_*`, `str_trim`, and `str_pad`.
3. Detect, subset, and count patterns with `str_detect`, `str_subset`, and `str_count`.
4. Replace and extract with `str_replace`, `str_replace_all`, and `str_extract`.
5. Split strings into pieces with `str_split`.
6. Read and write basic regular expressions: literals, `.`, anchors `^` and `$`, character classes, quantifiers, and escaping.
7. Normalize Kenyan phone numbers to `+254` format and search the gapminder country names with these tools.

Text is the messiest raw material in data work: names arrive with stray spaces, phone numbers arrive in three formats, and counties arrive capitalized four different ways. This module gives you a compact toolkit, mostly from the stringr package, and a working knowledge of regular expressions. The companion script is `04_strings.R`.

## 1. Character vectors and quotes

Character vectors hold text in quotes. Single and double quotes are equivalent in R, but double quotes let you include an apostrophe without escaping, which matters for names such as Murang'a. To put a double quote inside a double-quoted string, escape it with a backslash:

```r
county <- "Nairobi"
greeting <- 'Habari yako'
apostrophe_text <- "Murang'a"          # double quotes protect the apostrophe
quoted <- "He said \"twende\" loudly"  # escape double quotes with \"

county                                 # "Nairobi"
nchar(county)                          # 7 (base R length in characters)
str_length(county)                     # 7 (stringr: NA-aware)
str_length(c("Nairobi", NA))           # 7 NA
```

`nchar()` and `str_length()` agree on ordinary strings; stringr's version handles `NA` gracefully, which is one small reason this course prefers the stringr toolkit. Load the package and the course dataset now; the gapminder country names are used at the end of the module.

```r
# install.packages("tidyverse")  # run once, first time only
library(stringr)

source(file.path("data", "gapminder", "load_data.R"))
```

## 2. Combining strings: paste, paste0, and str_c

Base R offers `paste()` (with a separator) and `paste0()` (no separator). stringr's `str_c()` does both jobs and, unlike `paste`, treats `NA` as missing rather than as the text `"NA"`:

```r
paste("Kilifi", "County")              # "Kilifi County" (separator defaults to a space)
paste("KE", 2026, sep = "-")           # "KE-2026"
paste0("KE-", 1:3)                     # "KE-1" "KE-2" "KE-3"
paste(c("Mombasa", "Kisumu"), collapse = " | ")    # "Mombasa | Kisumu"

str_c("Mombasa", "Kisumu", sep = " -> ")          # "Mombasa -> Kisumu"
str_c(c("Mombasa", "Kisumu"), collapse = " | ")   # "Mombasa | Kisumu"

paste("Order", NA)                     # "Order NA" (NA pasted as text)
str_c("Order", NA)                     # NA (str_c treats NA as missing)
```

The `NA` difference is the main reason this course uses `str_c()` when missing values are in play: a report that prints `"Order NA"` has usually let a real gap slip through unnoticed.

## 3. Measuring and slicing: str_length and str_sub

`str_sub()` extracts by position, counting from 1; negative positions count from the end:

```r
plate <- "KE-2026-NBO"                 # an illustrative registration string
str_length(plate)                      # 11
str_sub(plate, 1, 2)                   # "KE"
str_sub(plate, 4, 7)                   # "2026"
str_sub(plate, 9, 11)                  # "NBO"
str_sub(plate, -3)                     # "NBO" (the last three characters)
str_sub("0712345678", 2)               # "712345678" (everything after the first digit)
```

## 4. Case, whitespace, and padding

Three functions change case; two clean and align whitespace:

```r
str_to_upper("kiambu")                 # "KIAMBU"
str_to_lower("MOMBASA")                # "mombasa"
str_to_title("trans nzoia")            # "Trans Nzoia"

messy <- c("  nairobi ", "MOMBASA", " kisumu")
str_trim(messy)                        # "nairobi" "MOMBASA" "kisumu"
str_to_title(str_trim(messy))          # "Nairobi" "Mombasa" "Kisumu"

str_pad("42", width = 6, side = "left", pad = "0")    # "000042"
str_pad("Nairobi", width = 10, side = "right")        # "Nairobi   "
```

`str_trim()` removes leading and trailing spaces; `str_pad()` adds padding to reach a fixed width, which is exactly what you want when aligning receipt numbers or codes in a report.

## 5. Detecting, subsetting, and counting

`str_detect()` returns a logical vector, `str_subset()` returns the matching elements, and `str_count()` returns the number of matches per element. The counties vector below lists the 47 counties created by the 2010 Constitution of Kenya, and because it is defined in code you can verify every count by hand:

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

str_detect(counties, "^N")     # TRUE for Nakuru, Nandi, Narok, Nairobi,
                               # Nyandarua, Nyeri, Nyamira
sum(str_detect(counties, "^N"))    # 7
sum(str_detect(counties, " "))     # 8: the counties with two-word names
sum(str_detect(counties, "'"))     # 1: only Murang'a

str_subset(counties, "^K")     # the nine counties whose names start with K
str_subset(counties, "Nairobi")    # "Nairobi"

str_count("Mississippi", "s")      # 4
str_count(counties, "a")           # one count per county (a vector of 47)
```

## 6. Replacing and extracting

`str_replace()` fixes the first match; `str_replace_all()` fixes every match. `str_extract()` pulls out the first matching fragment, returning `NA` where nothing matches:

```r
receipt_date <- "2026-03-14"
str_replace(receipt_date, "-", "/")        # "2026/03-14" (first match only)
str_replace_all(receipt_date, "-", "/")    # "2026/03/14"

str_replace("MPesa deposit", "MPesa", "M-Pesa")    # "M-Pesa deposit"

str_extract("Receipt 45062 cleared", "[0-9]+")     # "45062"
str_extract(c("3 days", "12 hours", "no timer"), "\\d+")    # "3" "12" NA
```

Kenyan phone numbers are the classic real exercise. Numbers written nationally with a leading zero (`0712345678`) and numbers already carrying the country code (`254720334455`) can be normalized to international form in two safe passes, each anchored to the start of the string:

```r
phones <- c("0712345678", "0110223344", "254720334455")
step1 <- str_replace_all(phones, "^0", "+254")
step1                      # "+254712345678" "+254110223344" "254720334455"
step2 <- str_replace_all(step1, "^254", "+254")
step2                      # "+254712345678" "+254110223344" "+254720334455"
str_detect(step2, "^\\+254")    # TRUE TRUE TRUE

paste0("+254", str_sub("0712345678", 2))    # "+254712345678" (str_sub route)
```

## 7. Splitting: str_split

`str_split()` breaks strings apart and returns a list of character vectors; use `[[1]]` to take the first (or only) element out of the list. With `simplify = TRUE` you get a matrix instead:

```r
route <- "Tana River, Kilifi, Samburu"
str_split(route, ", ")                 # a list containing the pieces
str_split(route, ", ")[[1]]            # "Tana River" "Kilifi" "Samburu"
str_split("2026-03-14", "-")[[1]]      # "2026" "03" "14"
str_split(route, ", ", simplify = TRUE)    # a one-row matrix
```

## 8. A regular expression crash course

A regular expression (regex) is a pattern for matching text. The essentials:

- **Literals** match themselves: `Nairobi` matches exactly `Nairobi`.
- **`.`** matches any single character.
- **`^`** and **`$`** anchor the pattern to the start and end of the string.
- **Character classes** such as `[0-9]` or `[aeiou]` match any one character from the set; `\d` means digits and `\s` means whitespace. In R strings the backslash must be doubled, so you write `"\\d"` and `"\\s"`.
- **Quantifiers** repeat the previous item: `*` (zero or more), `+` (one or more), `?` (zero or one), `{2,}` (two or more), `{2,5}` (two to five).
- **Escaping**: to match a literal dot, write `"\\."`, because a bare `.` is the wildcard.

```r
str_detect(c("cat", "cbt", "c t"), "c.t")        # TRUE TRUE TRUE (. is a wildcard)
str_detect(c("Mombasa", "Kisumu"), "^M")         # TRUE FALSE (^ anchors to the start)
str_detect(c("Mombasa", "Kisumu"), "a$")         # TRUE FALSE ($ anchors to the end)
str_detect("Order 45062", "[0-9]")               # TRUE
str_detect("Nairobi", "[aeiou]")                 # TRUE
str_detect("Order 45062", "\\d")                 # TRUE (\\d equals [0-9])
str_detect("  padded", "\\s")                    # TRUE
str_detect(c("ac", "abc", "abbc"), "ab*c")       # TRUE TRUE TRUE (* = zero or more)
str_detect(c("ac", "abc", "abbc"), "ab+c")       # FALSE TRUE TRUE (+ = one or more)
str_detect(c("color", "colour"), "colou?r")      # TRUE TRUE (? = zero or one)
str_detect(c("45062", "4506"), "[0-9]{5}")       # TRUE FALSE ({5} = exactly five)
str_detect("45062", "\\d{2,}")                   # TRUE ({2,} = two or more)
str_detect(c("1.5", "1x5"), "1.5")               # TRUE TRUE (bare dot matches anything)
str_detect(c("1.5", "1x5"), "1\\.5")             # TRUE FALSE ("\\." is a literal dot)
```

Read patterns aloud: `"^0\\d{9}$"` says "starts with 0, then exactly nine digits, then ends", which describes a ten-digit national phone number.

## 9. Putting it to work: counties, phones, and gapminder

Everything above is vectorized, so it scales to real data without loops. The gapminder country column has 1704 entries (12 per country), and Kenya accounts for exactly 12 of them:

```r
sum(str_detect(gapminder$country, "Kenya"))    # 12
kenya_rows <- str_subset(gapminder$country, "Kenya")
length(kenya_rows)                             # 12
```

Search the distinct names instead of the rows, and the result is a tidy shortlist:

```r
guinea_countries <- str_subset(unique(gapminder$country), "Guinea")
guinea_countries       # every country name containing "Guinea"

country_names <- unique(gapminder$country)
country_names[which.max(str_length(country_names))]    # the longest country name
```

And a tiny cleaning pipeline, read from the inside out: trim the spaces first, then fix the case:

```r
messy_counties <- c("  kilifi ", "TURKANA", "garissa ")
clean_counties <- str_to_title(str_trim(messy_counties))
clean_counties         # "Kilifi" "Turkana" "Garissa"
```

## Key Takeaways

- `str_c()` is the course default for combining text because it treats `NA` as missing, unlike `paste()`.
- `str_sub()` slices by position and accepts negative positions counted from the end.
- `str_detect()` returns logicals, `str_subset()` returns the matching elements, and both are fully vectorized.
- Two anchored `str_replace_all()` passes normalize `07...` and `254...` phone formats to `+254...`.
- Regex building blocks: literals, `.` as wildcard, `^` and `$` anchors, `[0-9]` classes, and quantifiers `* + ? {2,}`.
- In R strings, backslashes are doubled: `"\\d"` for digits, `"\\."` for a literal dot.

## Checklist before Module 05

- [ ] I can choose between `paste0` and `str_c` and explain the `NA` difference.
- [ ] I can slice a string with `str_sub` using positive and negative positions.
- [ ] I can convert `0712345678` to `+254712345678` two different ways.
- [ ] I can read a regex with anchors, character classes, and quantifiers out loud.
- [ ] I know why `"\\."` is needed to match a real dot.
- [ ] `04_strings.R` runs top to bottom in a fresh session.

**Next:** Module 05 - Factors, where the text categories you just learned to clean get a formal structure of their own.

## Free YouTube video and hands-on practice

Open the [free Module 04 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-04-strings-and-text-basics). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
