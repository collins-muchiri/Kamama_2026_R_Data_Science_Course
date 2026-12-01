# ============================================================
# Module 06 - Dates and times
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
library(lubridate)
library(readr)

# ---- 1. Two classes for time: Date and POSIXct ---------------
# Date counts whole days since 1970-01-01 (the "epoch").
# POSIXct counts seconds since the same point and carries a
# time zone. Use Date for calendar days, POSIXct for moments.
interview <- as.Date("2026-10-15")
class(interview)     # "Date"
unclass(interview)   # 20741: whole days since 1970-01-01

visit_time <- as.POSIXct("2026-10-15 09:30:00", tz = "Africa/Nairobi")
class(visit_time)    # "POSIXct" "POSIXt"
unclass(visit_time)  # seconds since the epoch: a very large number
as.Date(visit_time)  # "2026-10-15": conversion keeps only the calendar day

today <- Sys.Date()
today                # today's date on your machine
today - interview    # a difftime object, in days

# ---- 2. Parsing dates with lubridate -------------------------
# The parser name spells the order the text must arrive in.
ymd("2026-10-15")         # "2026-10-15"
dmy("15/10/2026")         # "2026-10-15"
dmy("15-10-2026")         # "2026-10-15"
mdy("Oct 15, 2026")       # "2026-10-15"
ymd_hm("2026-10-15 09:30")   # "2026-10-15 09:30:00 UTC"

# A parser that cannot make sense of the text warns and returns
# NA instead of silently producing a wrong date:
ymd("15/10/2026")         # NA, with a warning: the order does not match

# ---- 3. Accessor functions -----------------------------------
interview <- ymd("2026-10-15")
year(interview)                   # 2026
month(interview)                  # 10
month(interview, label = TRUE)    # "Oct", a factor
day(interview)                    # 15
mday(interview)                   # 15: day of the month
wday(interview)                   # 5: Thursday, with Sunday counted as 1
wday(interview, label = TRUE)     # "Thu", a factor
wday(interview, label = TRUE, week_start = 1)   # "Thu", weeks start Monday

# ---- 4. Building dates from parts: make_date() ---------------
# airquality holds 153 daily readings from May to September 1973
# with the calendar split across Month and Day. A real Date makes
# them ordered and comparable:
airquality <- airquality |>
  mutate(date = make_date(year = 1973, month = Month, day = Day))

nrow(airquality)               # 153 daily readings
class(airquality$date)         # "Date"
min(airquality$date)           # "1973-05-01"
max(airquality$date)           # "1973-09-30"
sum(is.na(airquality$Ozone))   # 37: the well-documented missing ozone values

leap_year(2026)   # FALSE
leap_year(2024)   # TRUE
leap_year(2100)   # FALSE: a century year must divide evenly by 400

# ---- 5. Date arithmetic and differences ----------------------
start <- ymd("2026-10-15")
start + days(21)    # "2026-11-05": a period keeps the Date class
start + 21          # "2026-11-05": plain numbers on a Date mean days

span <- ymd("2026-11-05") - ymd("2026-10-15")
span                # Time difference of 21 days
as.numeric(span)    # 21: the bare number

difftime(ymd("2026-12-12"), ymd("2026-10-15"), units = "days")
# Time difference of 58 days

# ---- 6. Intervals, durations, and periods --------------------
field_window <- ymd("2026-10-15") %--% ymd("2026-11-05")
field_window                      # "2026-10-15 UTC--2026-11-05 UTC"
int_start(field_window)           # "2026-10-15"
int_end(field_window)             # "2026-11-05"
time_length(field_window, "days") # 21
int_length(field_window)          # 1814400: 21 days in exact seconds

days(1)               # "1d 0H 0M 0S": a period, in calendar units
ddays(1)              # "86400s (~1 days)": a duration, in exact seconds
days(1) + hours(3)    # "1d 3H 0M 0S"
ddays(1) + dhours(3)  # 97200 seconds: 1 day and 3 hours, exactly

# Kenya stays at UTC+3 all year with no daylight saving, so here
# a period of one day and a duration of one day always agree.

# ---- 7. Time zones, briefly ----------------------------------
Sys.timezone()    # your machine's setting, e.g. "Africa/Nairobi"

nairobi <- ymd_hms("2026-11-05 09:00:00", tz = "Africa/Nairobi")
nairobi                   # "2026-11-05 09:00:00 EAT"
with_tz(nairobi, "UTC")   # "2026-11-05 06:00:00 UTC": same instant, new label
force_tz(nairobi, "UTC")  # "2026-11-05 09:00:00 UTC": same digits, new instant

# ---- 8. Formatting dates with format() -----------------------
interview <- ymd("2026-10-15")
format(interview, "%d %B %Y")       # "15 October 2026"
format(interview, "%A, %d %b %Y")   # "Thursday, 15 Oct 2026"
format(interview, "day %j of %Y")   # "day 288 of 2026"

# format() returns character. Keep the Date for computing and
# format only when something must be read by a person.

# ---- 9. Case study: the binti-rising survey timeline ---------
# The survey file stores submission_date as YYYY-MM-DD text. Ask
# readr to keep it as text, then parse it yourself with ymd():
binti_survey <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  col_types = cols(submission_date = col_character())
)

binti_survey <- binti_survey |>
  mutate(interview_date = ymd(submission_date))

sum(is.na(binti_survey$interview_date))    # 0: every submission parsed cleanly
range(binti_survey$interview_date)         # first and last interview day (Oct-Nov 2026)
n_distinct(binti_survey$interview_date)    # how many distinct fieldwork days
sort(unique(binti_survey$interview_date))  # the fieldwork calendar, in order

binti_survey |>
  count(weekday = wday(interview_date, label = TRUE), sort = TRUE)
# one row per weekday that occurred in the file, busiest first

binti_survey |>
  count(month_label = month(interview_date, label = TRUE))
# two rows: October and November 2026

# Duplicate submissions: the file contains exactly three rows
# whose submission_id appears more than once.
sum(duplicated(binti_survey$submission_id))   # 3
binti_survey |>
  filter(submission_id %in% c("BR-0100", "BR-0125", "BR-0251")) |>
  arrange(submission_id, interview_date)
# six rows: the three duplicated ids, each appearing twice

# Done. Tick Module 06 in PROGRESS.md and move to the exercises.
