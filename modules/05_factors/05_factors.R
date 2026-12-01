# ============================================================
# Module 05 - Factors
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(dplyr)
library(ggplot2)
library(forcats)
library(readr)

# gapminder comes with continent already a factor; the survey data
# is loaded here and promoted to factor status in section 2.
source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Why factors exist ------------------------------------
# A factor stores categorical data as integer codes plus a set of
# character levels: R's way of saying "only these values exist".
status <- factor(c("open", "paid", "open", "overdue", "paid"))
status                    # the values, plus Levels: open paid overdue
levels(status)            # "open" "paid" "overdue" (alphabetical)
nlevels(status)           # 3
as.integer(status)        # 2 3 2 1 3: the codes behind the labels
table(status)             # overdue 1, open 2, paid 2

# gapminder arrives with continent already a factor:
class(gapminder$continent)     # "factor"
nlevels(gapminder$continent)   # 5
levels(gapminder$continent)    # the five continents, alphabetically

# ---- 2. Creating factors with controlled levels ---------------
priority <- factor(c("low", "high", "mid", "low"),
                   levels = c("low", "mid", "high"))
levels(priority)          # "low" "mid" "high": your order, not alphabetical

# labels rename the levels, position by position:
size_raw <- c("S", "M", "L", "M")
size <- factor(size_raw, levels = c("S", "M", "L"),
               labels = c("Small", "Medium", "Large"))
size                      # Small Medium Large Medium
levels(size)              # "Small" "Medium" "Large"

# Values outside the declared levels become NA (with a warning):
factor("Nairobi", levels = c("Kilifi", "Turkana"))    # <NA>

# readr keeps text columns as character; promote deliberately:
binti <- read_csv(file.path("data", "binti-rising",
                            "kobo-household-survey_synthetic_2026.csv"))
class(binti$county)       # "character" (readr's default)
binti$county <- factor(binti$county)
levels(binti$county)      # Garissa, Kilifi, Samburu, Tana River, Turkana
nlevels(binti$county)     # 5

# ---- 3. The as.numeric trap, and joining pitfalls -------------
coded <- factor(c("10", "20", "10"))
as.numeric(coded)             # 1 2 1  <- the LEVEL CODES, not the values
as.numeric(as.character(coded))    # 10 20 10 <- the safe two-step conversion

# Factor keys do not interoperate with character keys in joins.
# Habit: convert both sides with as.character() before joining.

# ---- 4. Reordering factors ------------------------------------
counts_table <- table(gapminder$continent)    # one count per continent
counts_table                  # inspect the console for the counts

levels(fct_infreq(gapminder$continent))    # most frequent continent first

# Hand-built demo (every input defined, so outputs are checkable):
hand_f <- factor(rep(c("Kilifi", "Turkana", "Samburu"), times = c(5, 3, 1)))
levels(hand_f)            # "Kilifi" "Samburu" "Turkana" (alphabetical)
levels(fct_infreq(hand_f))    # "Kilifi" "Turkana" "Samburu" (most common first)
levels(fct_relevel(hand_f, "Samburu"))    # "Samburu" "Kilifi" "Turkana"

county_cash <- data.frame(
  county = factor(c("Kilifi", "Turkana", "Samburu")),
  cash = c(300, 100, 200)
)
levels(fct_reorder(county_cash$county, county_cash$cash))
# "Turkana" "Samburu" "Kilifi": ordered from lowest to highest cash

# Pin one county to the front of every chart:
levels(fct_relevel(binti$county, "Tana River"))
# "Tana River" "Garissa" "Kilifi" "Samburu" "Turkana"

# ---- 5. Recoding and lumping ----------------------------------
recoded <- fct_recode(hand_f, "Kilifi County" = "Kilifi")
table(recoded)            # Kilifi County 5, Samburu 1, Turkana 3

# Rename a real level in the survey data (new = old):
binti$county <- fct_recode(binti$county, "Tana River Delta" = "Tana River")
levels(binti$county)      # "Garissa" "Kilifi" "Samburu" "Tana River Delta" "Turkana"

# Collapse rare levels into "Other":
levels(fct_lump_n(binti$county, n = 3))
# the three most common counties plus "Other"
table(fct_lump_n(binti$county, n = 3))    # inspect the console for the counts

levels(fct_lump_min(binti$county, min = 300))
# counties appearing in at least 300 rows keep their names; the rest lump

# ---- 6. Dropping, expanding, and naming missing levels --------
small <- factor(c("Kilifi", "Turkana"),
                levels = c("Kilifi", "Turkana", "Garissa", "Samburu"))
nlevels(small)              # 4 (two levels are unused)
nlevels(fct_drop(small))    # 2 (unused levels removed)

nlevels(fct_expand(fct_drop(small), "Mombasa"))    # 3 ("Mombasa" added)
levels(fct_expand(fct_drop(small), "Mombasa"))     # "Kilifi" "Turkana" "Mombasa"

# Missing values are not levels by default; make them countable.
# fct_na_value_to_level() requires forcats 1.0.0 or newer.
county_na <- factor(c("Kilifi", NA, "Turkana", NA))
is.na(county_na)          # TRUE FALSE FALSE TRUE
county_fixed <- fct_na_value_to_level(county_na, "Unknown")
table(county_fixed)       # Kilifi 1, Turkana 1, Unknown 2
levels(county_fixed)      # "Kilifi" "Turkana" "Unknown"

sum(is.na(binti$county))  # how many households lack a county? run to see

# ---- 7. Ordered factors ---------------------------------------
severity <- factor(c("low", "high", "medium", "low"),
                   levels = c("low", "medium", "high"),
                   ordered = TRUE)
severity                  # printed with < between levels: low < medium < high
levels(severity)          # "low" "medium" "high"

severity[2] > severity[1]    # TRUE: high is greater than low
severity > "medium"          # FALSE TRUE FALSE FALSE
class(severity)              # "ordered" "factor"

# ---- 8. Factors in ggplot2 and dplyr --------------------------
# Bar charts draw categories in factor level order:
ggplot(gapminder, aes(x = continent)) +
  geom_bar(fill = "steelblue") +
  labs(title = "Gapminder rows per continent", x = NULL, y = "Rows")
# bars follow the factor's level order (alphabetical here)

ggplot(gapminder, aes(x = fct_infreq(continent))) +
  geom_bar(fill = "steelblue") +
  labs(title = "Gapminder rows per continent", x = NULL, y = "Rows")
# bars now run from most to least frequent

# dplyr grouping also respects the level order:
binti |>
  group_by(county) |>
  summarise(
    rows = n(),
    mean_lead_time = mean(lead_time_hours, na.rm = TRUE)
  )
# one row per county level, returned in level order

# ---- 9. Strings versus factors: pitfalls and good habits ------
# 1. as.numeric(factor) returns codes; convert via as.character() first.
# 2. Convert keys to character before joining factor/character tables.
# 3. Keep text as character until the value set is fixed; then promote.
# 4. Tidy levels before plotting: fct_drop(), fct_na_value_to_level(),
#    fct_lump_n().

county_char <- as.character(binti$county)
is.factor(binti$county)     # TRUE
is.factor(county_char)      # FALSE

# Done. Tick Module 05 in PROGRESS.md and move to the exercises.
