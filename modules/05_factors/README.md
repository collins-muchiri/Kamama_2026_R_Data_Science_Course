# Module 05 - Factors

**Estimated time:** 4 hours
**Prerequisites:** Module 04 - Strings and text basics
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain what a factor stores (integer codes plus a set of character levels) and when to choose one over a character vector.
2. Create factors with controlled levels and labels, and avoid the trap that turns out-of-level values into `NA`.
3. Reorder levels with `fct_reorder()`, `fct_infreq()`, and `fct_relevel()` to control display and analysis order.
4. Recode values with `fct_recode()` and consolidate rare categories with `fct_lump_min()` and `fct_lump_n()`.
5. Manage the level set with `fct_drop()`, `fct_expand()`, and `fct_na_value_to_level()`.
6. Build ordered factors and compare their values with `<` and `>`.
7. Control bar-chart order in ggplot2 and grouping order in dplyr, and convert safely between strings and factors.

Category is not the same as text. "Kilifi", "Turkana", and "Samburu" are strings, but a survey question with exactly five possible answers is a category: a fixed menu of levels. Factors give categories that structure, and in this module you learn to create, reorder, recode, and plot them confidently. The companion script is `05_factors.R`.

## 1. Why factors exist

A factor stores categorical data as integer codes pointing into a set of character levels. This has three payoffs: it guarantees only known values appear, it saves memory for long vectors, and it controls order in tables, plots, and models. Create one with `factor()`:

```r
# install.packages("tidyverse")  # run once, first time only
library(dplyr)
library(ggplot2)
library(forcats)
library(readr)

status <- factor(c("open", "paid", "open", "overdue", "paid"))
status            # the values, plus "Levels: open paid overdue" (alphabetical)
levels(status)    # "open" "paid" "overdue"
nlevels(status)   # 3
as.integer(status)    # 2 3 2 1 3: the codes behind the labels
table(status)     # one count per level: overdue 1, open 2, paid 2
```

Two details deserve attention. Levels are sorted alphabetically by default, and the integer codes follow that level order, not the order values appear in your data. The course gapminder dataset arrives with `continent` already a factor:

```r
source(file.path("data", "gapminder", "load_data.R"))

class(gapminder$continent)    # "factor"
nlevels(gapminder$continent)  # 5
levels(gapminder$continent)   # the five continents, alphabetically
```

## 2. Creating factors with controlled levels

Pass `levels` to fix the order yourself, and `labels` to rename the levels position by position:

```r
priority <- factor(c("low", "high", "mid", "low"),
                   levels = c("low", "mid", "high"))
levels(priority)    # "low" "mid" "high": your order, not alphabetical

size_raw <- c("S", "M", "L", "M")
size <- factor(size_raw, levels = c("S", "M", "L"),
               labels = c("Small", "Medium", "Large"))
size                # Small Medium Large Medium
levels(size)        # "Small" "Medium" "Large"
```

Values outside the declared levels become `NA`, with a warning. This is a feature when it catches typos:

```r
factor("Nairobi", levels = c("Kilifi", "Turkana"))    # <NA>, with a warning
```

Since R 4.0, text columns from `data.frame()` and from `readr::read_csv()` arrive as character, not factor. Promote deliberately, when the value set is genuinely fixed. The course survey dataset records households in five counties, so `county` earns factor status:

```r
binti <- read_csv(file.path("data", "binti-rising",
                            "kobo-household-survey_synthetic_2026.csv"))

class(binti$county)          # "character" (readr's default)
binti$county <- factor(binti$county)
levels(binti$county)         # Garissa, Kilifi, Samburu, Tana River, Turkana
nlevels(binti$county)        # 5
```

## 3. The as.numeric trap, and joining pitfalls

Converting a factor to numeric returns the level codes, not the displayed values. The safe route goes through character:

```r
coded <- factor(c("10", "20", "10"))
as.numeric(coded)                # 1 2 1: the LEVEL CODES, not the values
as.numeric(as.character(coded))  # 10 20 10: the safe two-step conversion
```

Factors and characters also do not interoperate in table joins: a factor key against a character key can fail to match or misbehave quietly. The habit that prevents both traps is the same: `as.character()` first, then join or convert. You will use joins in Module 15.

## 4. Reordering factors

Because tables, plots, and grouped summaries follow the level order, reordering levels is how you control presentation. Three forcats functions cover the common cases. `fct_infreq()` orders levels from most to least frequent, `fct_relevel()` moves chosen levels to the front, and `fct_reorder()` orders one factor by the values of another variable:

```r
counts_table <- table(gapminder$continent)    # one count per continent
counts_table

levels(fct_infreq(gapminder$continent))    # most frequent continent first
```

A hand-built example makes the mechanics visible, since every input is defined in code:

```r
hand_f <- factor(rep(c("Kilifi", "Turkana", "Samburu"), times = c(5, 3, 1)))
levels(hand_f)                 # "Kilifi" "Samburu" "Turkana" (alphabetical)
levels(fct_infreq(hand_f))     # "Kilifi" "Turkana" "Samburu" (most common first)
levels(fct_relevel(hand_f, "Samburu"))    # "Samburu" "Kilifi" "Turkana"

county_cash <- data.frame(
  county = factor(c("Kilifi", "Turkana", "Samburu")),
  cash = c(300, 100, 200)
)
levels(fct_reorder(county_cash$county, county_cash$cash))
# "Turkana" "Samburu" "Kilifi": ordered from lowest to highest cash
```

On the survey data, `fct_relevel()` is handy for pinning one county to the front of every chart:

```r
levels(fct_relevel(binti$county, "Tana River"))
# "Tana River" "Garissa" "Kilifi" "Samburu" "Turkana"
```

## 5. Recoding and lumping

`fct_recode()` renames levels using `new = old` syntax; only named levels change, and the values follow:

```r
recoded <- fct_recode(hand_f, "Kilifi County" = "Kilifi")
table(recoded)     # Kilifi County 5, Samburu 1, Turkana 3

binti$county <- fct_recode(binti$county, "Tana River Delta" = "Tana River")
levels(binti$county)
# "Garissa" "Kilifi" "Samburu" "Tana River Delta" "Turkana"
```

Lumping consolidates rare levels into `Other`, which keeps small categories from cluttering tables and charts. `fct_lump_n()` keeps the n most frequent levels; `fct_lump_min()` keeps every level appearing at least min times:

```r
levels(fct_lump_n(binti$county, n = 3))
# the three most common counties plus "Other"
table(fct_lump_n(binti$county, n = 3))    # inspect the console for the counts

levels(fct_lump_min(binti$county, min = 300))
# counties appearing in at least 300 rows keep their names; the rest lump
```

## 6. Dropping, expanding, and naming missing levels

Factors remember levels even after the data disappears, which produces phantom categories in plots. Fix that with `fct_drop()`; add planned-for levels with `fct_expand()`:

```r
small <- factor(c("Kilifi", "Turkana"),
                levels = c("Kilifi", "Turkana", "Garissa", "Samburu"))
nlevels(small)              # 4 (two levels are unused)
nlevels(fct_drop(small))    # 2 (unused levels removed)

nlevels(fct_expand(fct_drop(small), "Mombasa"))    # 3 ("Mombasa" added)
levels(fct_expand(fct_drop(small), "Mombasa"))     # "Kilifi" "Turkana" "Mombasa"
```

Missing values are not levels by default, so they vanish from `table()` output. `fct_na_value_to_level()` (requires forcats 1.0.0 or newer) makes missingness explicit and countable:

```r
county_na <- factor(c("Kilifi", NA, "Turkana", NA))
is.na(county_na)          # TRUE FALSE FALSE TRUE
county_fixed <- fct_na_value_to_level(county_na, "Unknown")
table(county_fixed)       # Kilifi 1, Turkana 1, Unknown 2
levels(county_fixed)      # "Kilifi" "Turkana" "Unknown"

sum(is.na(binti$county))  # how many households lack a county? run to see
```

## 7. Ordered factors

For categories with a real sequence, such as severity or education stage, set `ordered = TRUE`. Comparisons then behave the way words like "high" imply:

```r
severity <- factor(c("low", "high", "medium", "low"),
                   levels = c("low", "medium", "high"),
                   ordered = TRUE)
severity              # printed with < between levels: low < medium < high
levels(severity)      # "low" "medium" "high"

severity[2] > severity[1]    # TRUE: high is greater than low
severity > "medium"          # FALSE TRUE FALSE FALSE
class(severity)              # "ordered" "factor"
```

## 8. Factors in ggplot2 and dplyr

Bar charts draw categories in factor level order, and grouped summaries come back in that same order. The first chart below follows the alphabetical levels; the second reorders on the fly with `fct_infreq()`:

```r
ggplot(gapminder, aes(x = continent)) +
  geom_bar(fill = "steelblue") +
  labs(title = "Gapminder rows per continent", x = NULL, y = "Rows")
# bars follow the factor's level order (alphabetical here)

ggplot(gapminder, aes(x = fct_infreq(continent))) +
  geom_bar(fill = "steelblue") +
  labs(title = "Gapminder rows per continent", x = NULL, y = "Rows")
# bars now run from most to least frequent
```

dplyr grouping respects the level order too, which is why a grouped summary is itself a display decision:

```r
binti |>
  group_by(county) |>
  summarise(
    rows = n(),
    mean_lead_time = mean(lead_time_hours, na.rm = TRUE)
  )
# one row per county level, returned in level order
```

## 9. Strings versus factors: pitfalls and good habits

Four habits prevent most factor surprises:

1. `as.numeric()` on a factor returns codes; convert through `as.character()` first.
2. Convert keys to character before joining tables that mix factors and strings.
3. Keep text columns as character until the value set is confirmed fixed; then promote with `factor()`.
4. Before plotting or tabulating, tidy the level set: `fct_drop()` for phantoms, `fct_na_value_to_level()` for missingness, `fct_lump_n()` for a long tail.

```r
county_char <- as.character(binti$county)
is.factor(binti$county)     # TRUE
is.factor(county_char)      # FALSE
```

## Key Takeaways

- A factor stores integer codes plus character levels; levels are alphabetical unless you set them.
- Values outside the declared levels become `NA` with a warning, which catches typos in coded data.
- `fct_infreq()`, `fct_relevel()`, and `fct_reorder()` control the order that tables, plots, and grouped summaries follow.
- `fct_recode()` renames levels (`new = old`); `fct_lump_n()` and `fct_lump_min()` collapse rare levels into `Other`.
- `fct_drop()` removes unused levels; `fct_na_value_to_level()` turns missing values into a countable level.
- Convert through `as.character()` before numeric conversion or joins; readr gives you character, so promote to factor deliberately.

## Checklist before Module 06

- [ ] I can explain what a factor stores (integer codes plus levels).
- [ ] I can reorder, recode, lump, drop, and expand factor levels.
- [ ] I can turn missing values into an explicit level with `fct_na_value_to_level()`.
- [ ] I know why ggplot2 bar order follows factor levels and how `fct_infreq()` changes it.
- [ ] I convert keys to character before joining tables.
- [ ] `05_factors.R` runs top to bottom in a fresh session.

**Next:** Module 06 - Dates and times, where the last of R's common data types gets the same careful introduction.

## Free YouTube video and hands-on practice

Open the [free Module 05 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-05-factors). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
