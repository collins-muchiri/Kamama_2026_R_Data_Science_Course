# Module 05 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Your first factor

```r
visits <- c("Kilifi", "Turkana", "Kilifi", "Samburu")
visits_factor <- factor(visits)
visits_factor          # Kilifi Turkana Kilifi Samburu
levels(visits_factor)  # "Kilifi" "Samburu" "Turkana"
nlevels(visits_factor) # 3
as.integer(visits_factor)    # 1 3 1 2
table(visits_factor)   # Kilifi 2, Samburu 1, Turkana 1
```

Levels are sorted alphabetically, so the codes follow that order (Kilifi = 1, Samburu = 2, Turkana = 3), not the order the values happen to appear in the vector.

## Exercise 2 - Levels, labels, and the NA trap

```r
sev <- factor(c("low", "high", "medium"), levels = c("low", "medium", "high"))
levels(sev)    # "low" "medium" "high"

size <- factor(c("L", "H", "M"), levels = c("L", "M", "H"),
               labels = c("Low", "Medium", "High"))
size           # High Low Medium
levels(size)   # "Low" "Medium" "High"

factor("Nairobi", levels = c("Kilifi", "Turkana"))    # <NA>, with a warning
```

`levels` fixes the order; `labels` renames each level position by position. A value outside the declared levels becomes `NA` with a warning, which is exactly the alarm you want when a typo or an unexpected category sneaks into coded data.

## Exercise 3 - Reordering levels

```r
hand_f <- factor(rep(c("Kilifi", "Turkana", "Samburu"), times = c(5, 3, 1)))
county_cash <- data.frame(
  county = factor(c("Kilifi", "Turkana", "Samburu")),
  cash = c(300, 100, 200)
)

levels(hand_f)              # "Kilifi" "Samburu" "Turkana"
levels(fct_infreq(hand_f))  # "Kilifi" "Turkana" "Samburu"
levels(fct_relevel(hand_f, "Samburu"))    # "Samburu" "Kilifi" "Turkana"
levels(fct_reorder(county_cash$county, county_cash$cash))
# "Turkana" "Samburu" "Kilifi"

library(readr)
binti <- read_csv(file.path("data", "binti-rising",
                            "kobo-household-survey_synthetic_2026.csv"))
binti$county <- factor(binti$county)
levels(fct_infreq(binti$county))    # most common county first; read it off the console
```

`fct_reorder()` sorts levels by ascending values of the second variable, so Turkana (100) comes first and Kilifi (300) last. `fct_infreq()` sorts by frequency, most common first; on the survey data the console shows which county leads.

## Exercise 4 - Recoding levels

```r
recoded <- fct_recode(hand_f, "Kilifi County" = "Kilifi")
table(recoded)    # Kilifi County 5, Samburu 1, Turkana 3

binti$county <- fct_recode(binti$county, "Tana River Delta" = "Tana River")
levels(binti$county)
# "Garissa" "Kilifi" "Samburu" "Tana River Delta" "Turkana"
```

`fct_recode()` only touches the levels named on its right-hand side; every unnamed level passes through unchanged, and the underlying values simply acquire the new label.

## Exercise 5 - Lump, drop, expand

```r
levels(fct_lump_n(binti$county, n = 2))
# the two most common counties plus "Other"
table(fct_lump_n(binti$county, n = 2))    # inspect the console for the counts

levels(fct_lump_min(binti$county, min = 300))
# counties appearing in at least 300 rows keep their names; the rest lump

small <- factor(c("Kilifi", "Turkana"),
                levels = c("Kilifi", "Turkana", "Garissa", "Samburu"))
nlevels(small)              # 4
nlevels(fct_drop(small))    # 2
nlevels(fct_expand(fct_drop(small), "Mombasa"))    # 3
levels(fct_expand(fct_drop(small), "Mombasa"))     # "Kilifi" "Turkana" "Mombasa"
```

Lumping pushes everything below the threshold into a single `Other` level, which keeps small categories from cluttering charts. `fct_drop()` clears phantom levels left over from earlier data, and `fct_expand()` adds levels you plan to receive later.

## Exercise 6 - Missing becomes a level

```r
county_na <- factor(c("Kilifi", NA, "Turkana", NA))
is.na(county_na)      # TRUE FALSE FALSE TRUE
table(county_na)      # shows only Kilifi 1 and Turkana 1: NA rows vanish

county_fixed <- fct_na_value_to_level(county_na, "Unknown")
table(county_fixed)   # Kilifi 1, Turkana 1, Unknown 2
levels(county_fixed)  # "Kilifi" "Turkana" "Unknown"

sum(is.na(binti$county))    # the number of households lacking a county value
```

By default `table()` silently omits missing values, so a gap in the data is invisible in your tabulation; naming the missing level makes it countable and plottable like any other category.

## Exercise 7 - Ordered factors

```r
severity <- factor(c("low", "high", "medium", "low"),
                   levels = c("low", "medium", "high"),
                   ordered = TRUE)
severity              # low < high < medium < low, with Levels: low < medium < high
class(severity)       # "ordered" "factor"
severity[2] > severity[1]    # TRUE
severity > "medium"          # FALSE TRUE FALSE FALSE
```

With `ordered = TRUE`, the levels carry a sequence, so `>` and `<` compare positions on that scale. Plain character strings only ever compare alphabetically, which would make `"high" > "low"` meaningless.

## Exercise 8 - Plot and group

```r
library(ggplot2)
library(dplyr)

ggplot(binti, aes(x = county)) +
  geom_bar(fill = "steelblue") +
  labs(title = "Households surveyed, by county", x = NULL, y = "Households")
# bars in factor level order

ggplot(binti, aes(x = fct_infreq(county))) +
  geom_bar(fill = "steelblue") +
  labs(title = "Households surveyed, by county", x = NULL, y = "Households")
# bars from most to least frequent

summary_table <- binti |>
  group_by(county) |>
  summarise(
    rows = n(),
    mean_age = mean(respondent_age, na.rm = TRUE)
  )
summary_table          # one row per county level, in level order

binti |> filter(county == "Turkana") |> nrow()    # Turkana households
```

ggplot2 draws bars in the factor's level order and dplyr returns grouped summaries in that same order, so reordering levels with `fct_infreq()` is the single change that turns both the chart and the table into a ranked view. The counts themselves are read off the console, since they depend on the survey file.

## Where to go next

Tick Module 05 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 06.
