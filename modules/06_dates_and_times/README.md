# Module 06 - Dates and times

**Estimated time:** 4 hours
**Prerequisites:** Module 05 - Factors
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain the difference between the Date class (whole days since 1970-01-01) and POSIXct (seconds since 1970-01-01), and convert text into both.
2. Parse messy date text with the lubridate parsers `ymd()`, `dmy()`, `mdy()`, and `ymd_hm()`, and recognize what a failed parse looks like.
3. Extract calendar parts from dates with `year()`, `month()`, `day()`, `mday()`, and `wday()`.
4. Build a proper date column from separate parts with `make_date()` and check calendar facts with `leap_year()`.
5. Add and subtract dates, measure spans with `difftime()`, and distinguish intervals, durations, and periods.
6. Handle time zones at a practical level with `Sys.timezone()`, the `tz` argument, and `with_tz()` versus `force_tz()`.
7. Format dates for reports with `format()` and audit the timeline of a real survey file.

A survey date that arrives as text is not yet data you can compute with. You cannot sort it reliably, you cannot measure the gap between two visits, and you cannot say which visits fell on a weekend. This module turns text like `"15/10/2026"` into real dates, then shows you what those dates unlock: spans, weekday patterns, intervals, and clean report lines. We work with two datasets: the binti-rising household survey, whose `submission_date` column is stored as text, and R's built-in `airquality` data, which records the month and day of each reading but no date at all. The companion script is `06_dates_times.R`.

## 1. Two classes for time: Date and POSIXct

R stores dates as numbers under the hood. A `Date` counts whole days since 1970-01-01, a reference point known as the epoch. A `POSIXct` counts seconds since the same point and carries a time zone. The practical rule: use `Date` for calendar days such as interview dates, and `POSIXct` for moments such as the exact time a form was submitted.

```r
# install.packages("tidyverse")  # run once, first time only
library(dplyr)
library(lubridate)
library(readr)

interview <- as.Date("2026-10-15")
class(interview)    # "Date"
unclass(interview)  # 20741: whole days since 1970-01-01

visit_time <- as.POSIXct("2026-10-15 09:30:00", tz = "Africa/Nairobi")
class(visit_time)   # "POSIXct" "POSIXt"
as.Date(visit_time) # "2026-10-15": conversion keeps only the calendar day
```

Because both classes are numeric underneath, arithmetic and comparisons just work. Subtracting two Dates gives a difference in days; comparing dates with `<` and `>` orders a fieldwork log correctly. When you convert a POSIXct value to Date with `as.Date()`, the clock time is discarded and only the day is kept.

## 2. Parsing dates with lubridate

Real exports arrive as `"2026-10-15"`, `"15/10/2026"`, `"Oct 15, 2026"`, or worse. The lubridate parsers are named after the order the text must arrive in: `ymd()` expects year first, `dmy()` day first, `mdy()` month first. Each returns a proper Date and tolerates different separators. For text with a clock time attached, use `ymd_hm()` or `ymd_hms()`.

```r
ymd("2026-10-15")        # "2026-10-15"
dmy("15/10/2026")        # "2026-10-15"
dmy("15-10-2026")        # "2026-10-15"
mdy("Oct 15, 2026")      # "2026-10-15"
ymd_hm("2026-10-15 09:30")   # "2026-10-15 09:30:00 UTC"

ymd("15/10/2026")        # NA, with a warning: the order does not match ymd
```

That last line is a feature, not a nuisance. A parser that cannot make sense of the text warns you and returns `NA` instead of silently inventing a wrong date. Note also that readr may guess a Date column for you at import; parsing explicitly with lubridate keeps you in control and makes the intent of your code obvious to a reader.

## 3. Accessor functions

Once text has become a Date, the calendar parts are one call away. `month()` and `wday()` can return labeled factors, which connects directly to Module 05: labeled accessors give you plot-ready categories. By default `wday()` counts Sunday as 1; pass `week_start = 1` if you prefer Monday-based weeks.

```r
interview <- ymd("2026-10-15")
year(interview)                  # 2026
month(interview)                 # 10
month(interview, label = TRUE)   # "Oct", a factor
day(interview)                   # 15
mday(interview)                  # 15: day of the month
wday(interview)                  # 5: Thursday, with Sunday counted as 1
wday(interview, label = TRUE)    # "Thu", a factor
wday(interview, label = TRUE, week_start = 1)   # "Thu", weeks start Monday
```

## 4. Building dates from parts: make_date()

Sometimes the parts arrive separately. The built-in `airquality` dataset holds 153 daily readings from May to September 1973, with the calendar split across `Month` and `Day` columns and no date column at all. `make_date()` assembles one from parts, and because it is vectorized, it builds all 153 dates in a single call.

```r
airquality <- airquality |>
  mutate(date = make_date(year = 1973, month = Month, day = Day))

nrow(airquality)               # 153 daily readings
class(airquality$date)         # "Date"
min(airquality$date)           # "1973-05-01"
max(airquality$date)           # "1973-09-30"
sum(is.na(airquality$Ozone))   # 37: the well-documented missing ozone values
```

The same section of your toolkit should include `leap_year()`, which answers calendar questions that otherwise invite hand-waving:

```r
leap_year(2026)   # FALSE
leap_year(2024)   # TRUE
leap_year(2100)   # FALSE: a century year must divide evenly by 400
```

## 5. Date arithmetic and differences

Add a period to a Date and the result stays a Date; add a plain number and R interprets it as days. Subtracting two Dates produces a `difftime` object, which carries its unit as an attribute.

```r
start <- ymd("2026-10-15")
start + days(21)    # "2026-11-05": a period keeps the Date class
start + 21          # "2026-11-05": plain numbers on a Date mean days

span <- ymd("2026-11-05") - ymd("2026-10-15")
span                # Time difference of 21 days
as.numeric(span)    # 21: the bare number

difftime(ymd("2026-12-12"), ymd("2026-10-15"), units = "days")
# Time difference of 58 days
```

Two habits protect you here. First, always look at the unit of a `difftime` object before treating its number as days; R picks the most convenient unit automatically, and one difference may come back in hours while another comes back in days. Second, `as.numeric()` strips the unit away, so use it only once you know which unit the object carries.

## 6. Intervals, durations, and periods

lubridate distinguishes three related ideas. An interval anchors a start and an end, created with the `%--%` operator. A period counts calendar units, such as `days(1)`. A duration counts exact seconds, such as `ddays(1)`. In Kenya, which stays at UTC+3 all year with no daylight saving time, one calendar day is always exactly 86,400 seconds; in time zones with daylight saving the two can disagree by an hour, which is why the distinction exists.

```r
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
```

A good rule of thumb: reach for periods when the math should follow the calendar people think in, such as adding one month to a reporting date; reach for durations when the math should follow the clock, such as timing how long a data upload took.

## 7. Time zones, briefly

Every POSIXct value carries a time zone attribute. `Sys.timezone()` reports your machine's setting. When parsing, pass the zone the timestamps were recorded in with the `tz` argument; `"Africa/Nairobi"` is East Africa Time, UTC+3, with no daylight saving. Two converters then cover the important distinction: `with_tz()` keeps the same instant and changes its display, while `force_tz()` keeps the same clock digits and changes the instant.

```r
Sys.timezone()   # your machine's setting, e.g. "Africa/Nairobi"

nairobi <- ymd_hms("2026-11-05 09:00:00", tz = "Africa/Nairobi")
nairobi                   # "2026-11-05 09:00:00 EAT"
with_tz(nairobi, "UTC")   # "2026-11-05 06:00:00 UTC": same instant, new label
force_tz(nairobi, "UTC")  # "2026-11-05 09:00:00 UTC": same digits, new instant
```

The working policy is simple: declare the zone when you parse, convert with `with_tz()` when you display, and reach for `force_tz()` only when a file's timestamps were recorded in the wrong zone and you need to correct the record itself.

## 8. Formatting dates with format()

`format()` turns a date into any character string a report needs, using percent codes: `%d` for day of month, `%m` for month number, `%b` and `%B` for abbreviated and full month names, `%a` and `%A` for weekdays, `%Y` for the four-digit year, and `%j` for the day of the year.

```r
interview <- ymd("2026-10-15")
format(interview, "%d %B %Y")       # "15 October 2026"
format(interview, "%A, %d %b %Y")   # "Thursday, 15 Oct 2026"
format(interview, "day %j of %Y")   # "day 288 of 2026"
```

Because `format()` returns character, it is a display tool, not an analysis tool. Keep your Date column for computing and format at the last step, when something must be read by a person.

## 9. Case study: auditing the binti-rising survey timeline

The survey file stores `submission_date` as YYYY-MM-DD text. We ask readr to keep that column as text, parse it ourselves with `ymd()`, and then audit the fieldwork: how long it ran, which days interviewers worked, and whether any submissions were duplicated.

```r
binti_survey <- read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  col_types = cols(submission_date = col_character())
)

binti_survey <- binti_survey |>
  mutate(interview_date = ymd(submission_date))

sum(is.na(binti_survey$interview_date))    # 0: every submission parsed cleanly
range(binti_survey$interview_date)         # first and last interview day, October-November 2026
n_distinct(binti_survey$interview_date)    # how many distinct fieldwork days
binti_survey |>
  count(weekday = wday(interview_date, label = TRUE), sort = TRUE)
# one row per weekday that actually occurred, busiest first

sum(duplicated(binti_survey$submission_id))   # 3 duplicate submission rows
```

The duplicate check confirms three repeated submission IDs (BR-0100, BR-0125, BR-0251). Now that visits carry real dates, a later module can decide whether each pair was a same-day resubmission or a genuine repeat visit. That is the pattern for this whole course: parse once, audit immediately, and reuse the clean column everywhere downstream, starting with the conditional logic in Module 07.

## Key Takeaways

- Date counts whole days since 1970-01-01; POSIXct counts seconds and carries a time zone. Choose by whether you need calendar days or clock moments.
- lubridate parsers are named for the order of the text: `ymd()`, `dmy()`, `mdy()`. A mismatched parser warns and returns `NA` rather than inventing a wrong date.
- Accessors (`year()`, `month()`, `wday()`, `mday()`) and `make_date()` convert between whole dates and the calendar parts you group, plot, and report by.
- Intervals anchor a start and end with `%--%`; periods count calendar units (`days()`); durations count exact seconds (`ddays()`).
- `with_tz()` relabels an instant; `force_tz()` moves it. Parse with an explicit `tz`, and remember East Africa Time is UTC+3 with no daylight saving.
- `format()` is for display, computation stays in the Date class.

## Checklist before Module 07

- [ ] I can explain the difference between Date and POSIXct in one sentence.
- [ ] I parsed the binti survey's `submission_date` with `ymd()` and confirmed zero parse failures.
- [ ] I computed the survey's fieldwork span and its weekday distribution myself.
- [ ] I can predict what `days(1)` and `ddays(1)` print, and explain why the two classes exist.
- [ ] I converted an instant between "Africa/Nairobi" and UTC with `with_tz()` and understand what `force_tz()` would change.
- [ ] I formatted a date as "15 October 2026" with `format()`.

**Next:** Module 07 - Conditionals: if, else, ifelse, switch, where the date columns you built here start driving decisions about households, warnings, and eligibility.

## Free YouTube video and hands-on practice

Open the [free Module 06 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-06-dates-and-times). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
