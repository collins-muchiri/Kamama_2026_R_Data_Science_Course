# ============================================================
# Module 04 - Strings and text basics
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# install.packages("tidyverse")  # run once, first time only
library(stringr)

# The gapminder country names are used in section 9.
source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Character vectors and quotes -------------------------
county <- "Nairobi"
greeting <- 'Habari yako'
apostrophe_text <- "Murang'a"          # double quotes protect the apostrophe
quoted <- "He said \"twende\" loudly"  # escape double quotes with \"

county                                 # "Nairobi"
nchar(county)                          # 7 (base R length in characters)
str_length(county)                     # 7 (stringr: NA-aware)
str_length(c("Nairobi", NA))           # 7 NA

# ---- 2. Combining strings: paste, paste0, and str_c -----------
paste("Kilifi", "County")              # "Kilifi County" (sep defaults to a space)
paste("KE", 2026, sep = "-")           # "KE-2026"
paste0("KE-", 1:3)                     # "KE-1" "KE-2" "KE-3"
paste(c("Mombasa", "Kisumu"), collapse = " | ")    # "Mombasa | Kisumu"

str_c("Mombasa", "Kisumu", sep = " -> ")          # "Mombasa -> Kisumu"
str_c(c("Mombasa", "Kisumu"), collapse = " | ")   # "Mombasa | Kisumu"

# NA behaves differently:
paste("Order", NA)                     # "Order NA" (NA pasted as text)
str_c("Order", NA)                     # NA (str_c treats NA as missing)

# ---- 3. Measuring and slicing: str_length and str_sub --------
plate <- "KE-2026-NBO"                 # an illustrative registration string
str_length(plate)                      # 11
str_sub(plate, 1, 2)                   # "KE"
str_sub(plate, 4, 7)                   # "2026"
str_sub(plate, 9, 11)                  # "NBO"
str_sub(plate, -3)                     # "NBO" (the last three characters)
str_sub("0712345678", 2)               # "712345678" (everything after the first digit)

# ---- 4. Case, whitespace, and padding ------------------------
str_to_upper("kiambu")                 # "KIAMBU"
str_to_lower("MOMBASA")                # "mombasa"
str_to_title("trans nzoia")            # "Trans Nzoia"

messy <- c("  nairobi ", "MOMBASA", " kisumu")
str_trim(messy)                        # "nairobi" "MOMBASA" "kisumu"
str_to_title(str_trim(messy))          # "Nairobi" "Mombasa" "Kisumu"

str_pad("42", width = 6, side = "left", pad = "0")    # "000042"
str_pad("Nairobi", width = 10, side = "right")        # "Nairobi   "

# ---- 5. Detecting, subsetting, and counting ------------------
# The 47 counties created by the 2010 Constitution of Kenya.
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

# ---- 6. Replacing and extracting -----------------------------
receipt_date <- "2026-03-14"
str_replace(receipt_date, "-", "/")        # "2026/03-14" (first match only)
str_replace_all(receipt_date, "-", "/")    # "2026/03/14"

str_replace("MPesa deposit", "MPesa", "M-Pesa")    # "M-Pesa deposit"

str_extract("Receipt 45062 cleared", "[0-9]+")     # "45062"
str_extract(c("3 days", "12 hours", "no timer"), "\\d+")    # "3" "12" NA

# Kenyan phone numbers, normalized to international form:
phones <- c("0712345678", "0110223344", "254720334455")
step1 <- str_replace_all(phones, "^0", "+254")
step1                      # "+254712345678" "+254110223344" "254720334455"
step2 <- str_replace_all(step1, "^254", "+254")
step2                      # "+254712345678" "+254110223344" "+254720334455"
str_detect(step2, "^\\+254")    # TRUE TRUE TRUE

paste0("+254", str_sub("0712345678", 2))    # "+254712345678" (str_sub route)

# ---- 7. Splitting: str_split ---------------------------------
route <- "Tana River, Kilifi, Samburu"
str_split(route, ", ")                 # a list containing the pieces
str_split(route, ", ")[[1]]            # "Tana River" "Kilifi" "Samburu"
str_split("2026-03-14", "-")[[1]]      # "2026" "03" "14"
str_split(route, ", ", simplify = TRUE)    # a one-row matrix

# ---- 8. A regular expression crash course --------------------
str_detect(c("cat", "cbt", "c t"), "c.t")        # . is a wildcard: TRUE TRUE TRUE
str_detect(c("Mombasa", "Kisumu"), "^M")         # ^ anchors to the start: TRUE FALSE
str_detect(c("Mombasa", "Kisumu"), "a$")         # $ anchors to the end: TRUE FALSE
str_detect("Order 45062", "[0-9]")               # character class: TRUE
str_detect("Nairobi", "[aeiou]")                 # TRUE
str_detect("Order 45062", "\\d")                 # \\d equals [0-9]: TRUE
str_detect("  padded", "\\s")                    # \\s matches whitespace: TRUE
str_detect(c("ac", "abc", "abbc"), "ab*c")       # * = zero or more: TRUE TRUE TRUE
str_detect(c("ac", "abc", "abbc"), "ab+c")       # + = one or more: FALSE TRUE TRUE
str_detect(c("color", "colour"), "colou?r")      # ? = zero or one: TRUE TRUE
str_detect(c("45062", "4506"), "[0-9]{5}")       # {5} = exactly five: TRUE FALSE
str_detect("45062", "\\d{2,}")                   # {2,} = two or more: TRUE
str_detect(c("1.5", "1x5"), "1.5")               # bare dot matches anything: TRUE TRUE
str_detect(c("1.5", "1x5"), "1\\.5")             # "\\.": literal dot: TRUE FALSE

# Read "^0\\d{9}$" aloud: starts with 0, then exactly nine digits,
# then ends -- a ten-digit national phone number.

# ---- 9. Putting it to work: counties, phones, and gapminder --
sum(str_detect(gapminder$country, "Kenya"))    # 12 (12 rows per country)
kenya_rows <- str_subset(gapminder$country, "Kenya")
length(kenya_rows)                             # 12

guinea_countries <- str_subset(unique(gapminder$country), "Guinea")
guinea_countries       # every country name containing "Guinea"

country_names <- unique(gapminder$country)
country_names[which.max(str_length(country_names))]    # the longest country name

messy_counties <- c("  kilifi ", "TURKANA", "garissa ")
clean_counties <- str_to_title(str_trim(messy_counties))
clean_counties         # "Kilifi" "Turkana" "Garissa"

# Done. Tick Module 04 in PROGRESS.md and move to the exercises.
