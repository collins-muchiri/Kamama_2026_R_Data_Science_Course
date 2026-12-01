# ============================================================
# Lab 02 - Vector skills on real country data
# Course: Kamama_2026_R_Data_Science_Course
#
# Replace every # TODO below with working code, then run the
# file top to bottom (Ctrl+Enter line by line, or select all
# and click Run). A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

source(file.path("data", "gapminder", "load_data.R"))

# ---- 1. Meet the frame ---------------------------------------

# TODO 1a: print the number of rows with nrow() and the number
#          of columns with ncol()

# TODO 1b: print the column names with names()

# TODO 1c: run any(is.na(gapminder)) and note the result in a
#          comment

# ---- 2. Logical subsetting -----------------------------------

# TODO 2a: build kenya_rows <- gapminder$country == "Kenya" and
#          count the TRUE values with sum()

# TODO 2b: extract the Kenya rows with gapminder[kenya_rows, ]
#          (note the comma) into kenya

# TODO 2c: compute Kenya's mean lifeExp and its year range

# TODO 2d: predict in a comment what c("Kenya", NA) == "Kenya"
#          returns, then run it and check yourself

# ---- 3. Record hunting ---------------------------------------

# TODO 3a: find the position of the highest lifeExp with
#          which.max() and print the country, year, and value
#          of that row

# TODO 3b: repeat with which.min() on gdpPercap

# TODO 3c: subset year == 1992 into y1992, then use which.min()
#          on lifeExp to print the country with the lowest 1992
#          value and that value (it should be Rwanda, 23.6)

# ---- 4. A log-scale column -----------------------------------

# TODO 4a: add a log10_gdp column to gapminder with
#          log10(gdpPercap)

# TODO 4b: print range(gapminder$log10_gdp)

# TODO 4c: in a comment, explain what a difference of 1 on the
#          log10 scale means for the underlying income

# ---- 5. Growth 1952 vs 2007 per continent --------------------

# TODO 5a: subset the 1952 rows into g1952 and the 2007 rows
#          into g2007

# TODO 5b: use tapply() to compute mean lifeExp per continent
#          in each of the two years

# TODO 5c: subtract the 1952 means from the 2007 means, round to
#          one decimal, and print the result

# TODO 5d: reproduce the table with dplyr: filter(year %in%
#          c(1952, 2007)), group_by(continent, year),
#          summarize(mean_life_exp = mean(lifeExp))
