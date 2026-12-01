# Module 06 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

## Exercise 1 - Parse the field notes

```r
logged_dates <- c("2026-10-15", "15/10/2026", "Oct 15, 2026", "15-10-2026")

parsed_dates <- c(
  ymd(logged_dates[1]),      # "2026-10-15"
  dmy(logged_dates[2]),      # "2026-10-15"
  mdy(logged_dates[3]),      # "2026-10-15"
  dmy(logged_dates[4])       # "2026-10-15"
)
parsed_dates                       # four copies of "2026-10-15"
parsed_dates == ymd("2026-10-15")  # TRUE TRUE TRUE TRUE

time_stamp <- ymd_hm("2026-10-15 09:30")
class(time_stamp)                  # "POSIXct" "POSIXt"

ymd("15/10/2026")                  # NA, with a warning
```

Each parser name spells the order of the text it accepts, so matching parser to text is the whole skill. The warning on the mismatched call is protective: R refuses to guess between day-first and month-first text, which is exactly the mistake that quietly swaps January 3rd and March 1st.

## Exercise 2 - Madaraka Day, dissected

```r
madaraka <- ymd("2026-06-01")

year(madaraka)                      # 2026
month(madaraka)                     # 6
month(madaraka, label = TRUE)       # "Jun"
day(madaraka)                       # 1
mday(madaraka)                      # 1
wday(madaraka, label = TRUE)        # "Mon"

format(madaraka, "%A, %d %B %Y")    # "Monday, 01 June 2026"
format(madaraka, "%j")              # "152": the 152nd day of 2026
```

`month(..., label = TRUE)` and `wday(..., label = TRUE)` return factors, which is convenient for tables and plots. The `%j` code counts from 1 January, so 1 June is day 152 of a common year.

## Exercise 3 - Durations versus periods

```r
leave_start <- ymd("2026-12-23")

leave_start + days(9)    # "2027-01-01"
leave_start + ddays(9)   # "2027-01-01"

days(9)     # "9d 0H 0M 0S": a period, in calendar units
ddays(9)    # "777600s (~9 days)": a duration, in exact seconds

leap_year(2026)   # FALSE
leap_year(2024)   # TRUE
leap_year(2100)   # FALSE
```

The two additions agree because Kenya stays at UTC+3 all year with no daylight saving, so a calendar day is always exactly 86,400 seconds. In zones with daylight saving, `days(9)` would follow the calendar while `ddays(9)` would count 777,600 exact seconds, and the two could land an hour apart. Century years are leap years only when divisible by 400, which is why 2100 fails the test.

## Exercise 4 - Give airquality a calendar

```r
airquality <- airquality |>
  mutate(date = make_date(1973, Month, Day))

nrow(airquality)               # 153
min(airquality$date)           # "1973-05-01"
max(airquality$date)           # "1973-09-30"
sum(is.na(airquality$Ozone))   # 37

airquality <- airquality |>
  mutate(month_label = month(date, label = TRUE))

airquality |> count(month_label)
# May 31, June 30, July 31, August 31, September 30: one reading per day

hottest <- airquality |>
  group_by(month_label) |>
  summarize(mean_temp = mean(Temp)) |>
  arrange(desc(mean_temp)) |>
  slice(1)
hottest$month_label   # the hottest month by mean temperature
```

The counts match the month lengths exactly, which is a quick integrity check that `make_date()` aligned every row. The hottest month is whatever your computed table reports; the code, not a remembered fact, does the deciding.

## Exercise 5 - The survey timeline

```r
binti_survey <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  col_types = readr::cols(submission_date = readr::col_character())
)

binti_survey <- binti_survey |>
  mutate(interview_date = ymd(submission_date))

sum(is.na(binti_survey$interview_date))    # 0: every submission parsed

range(binti_survey$interview_date)         # first and last interview day
n_distinct(binti_survey$interview_date)    # number of distinct fieldwork days

binti_survey |>
  count(weekday = wday(interview_date, label = TRUE), sort = TRUE)
# one row per weekday that occurred, busiest first
```

Forcing `submission_date` to text at import makes the parsing step explicit and keeps you in control. The range tells the coordinator how long fieldwork lasted; the distinct count tells how many of those days actually had visits.

## Exercise 6 - Duplicate audit

```r
sum(duplicated(binti_survey$submission_id))   # 3

dups <- binti_survey |>
  filter(submission_id %in% c("BR-0100", "BR-0125", "BR-0251")) |>
  arrange(submission_id, interview_date)
dups   # six rows: the three ids, each appearing twice

binti_unique <- binti_survey |>
  filter(!duplicated(submission_id))

nrow(binti_survey) - 3 == nrow(binti_unique)   # TRUE
```

`duplicated()` marks the second and later occurrence of each ID, so its sum counts the extra rows. Arranging by ID and date places each pair side by side so you can judge whether the repeat was a same-day resubmission or a genuine revisit.

## Exercise 7 - A fieldwork report line

```r
first_day <- min(binti_survey$interview_date)
last_day  <- max(binti_survey$interview_date)

field_window <- first_day %--% last_day

time_length(field_window, "days")               # the fieldwork span in days
time_length(field_window, "seconds") / 86400    # the same number

report <- paste0(
  "Fieldwork ran from ", format(first_day, "%d %B %Y"),
  " to ", format(last_day, "%d %B %Y"),
  " across ", n_distinct(binti_survey$interview_date), " working days."
)
report

wday(first_day, label = TRUE)   # weekday of the first interview
wday(last_day, label = TRUE)    # weekday of the last interview
leap_year(2026)                 # FALSE
```

The two `time_length()` results agree exactly because East Africa Time has no daylight saving: every day in the window is exactly 86,400 seconds, so days and seconds describe the same span without rounding. The report line is built once from real values, so it updates automatically if the file changes.

## Where to go next

Tick Module 06 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 07.
