# Binti Rising household survey (synthetic KoboToolbox export)

## Source and status

This dataset is a synthetic export authored specifically for this course,
written in the exact format KoboToolbox produces when a household survey
form is downloaded as CSV. It contains no real personal data: every row
is simulated. The five counties it covers - Tana River, Turkana, Kilifi,
Samburu, and Garissa - are real Kenyan counties where flood early-warning
and anticipatory-action programmes operate, which makes the practice
realistic, but every household, respondent, and value in the file is
invented for teaching.

Files in this folder:

- `kobo-household-survey_synthetic_2026.csv` - the export itself
- `kobo-data-dictionary_synthetic_2026.csv` - companion data dictionary

## License

Released under the course MIT license. Because every value is synthetic,
the file is safe to use, share, and redistribute without any privacy
review.

## Column dictionary

| Column | Type | Description | Cleaning notes |
|---|---|---|---|
| `submission_id` | text | Unique submission identifier assigned by KoboToolbox, in the style of `BR-0146` | Exactly 3 ids appear twice; deduplicate with `dplyr::distinct(submission_id, .keep_all = TRUE)` |
| `submission_date` | date | Date the household interview was submitted | Covers October-November 2026; parse with `col_date()` or `lubridate::ymd()` |
| `county` | categorical | County where the household lives; 5 levels: Tana River, Turkana, Kilifi, Samburu, Garissa | Convert to factor for modeling and grouping |
| `respondent_age` | integer | Age of the adult respondent in years; values 20-57 | Some values missing; leave as NA, do not impute |
| `respondent_gender` | text | Gender of the respondent: female or male | Convert to factor for modeling |
| `household_size` | integer | Number of people living in the household; values 3-10 | No known issues |
| `girls_enrolled` | integer | Number of school-age girls enrolled in school; values 0-5 | 8 missing entries and some -0.0 artifacts; recode with `pmax(girls_enrolled, 0, na.rm = TRUE)` and then restore the genuine NAs |
| `early_warning_received` | yes/no | Whether the household received a flood early-warning message | Convert to logical with one `dplyr::across()` call |
| `lead_time_hours` | integer | Hours between the early warning and the flood; values 24-95 | Blank exactly when `early_warning_received` is "no" (Kobo skip logic); keep blanks as NA - never impute 0 |
| `early_action_cash_received` | yes/no | Whether the household received anticipatory cash before the flood | Convert to logical; `cash_amount_kes` is blank for the same rows |
| `cash_amount_kes` | numeric (mixed) | Anticipatory cash transfer in Kenyan shillings | Mixes comma strings such as "5,139" with plain numbers, so the column arrives as text; blank means the household did not receive cash; strip commas with `stringr::str_remove_all()`, then coerce with `as.numeric()` so blanks become NA |
| `displacement_days` | integer | Days the household spent displaced by flooding; values 0-11 | No known issues |
| `asset_loss_kes` | numeric | Estimated value of assets lost to flooding; approximately 3,600-300,000 | 25 missing values; leave as NA |
| `school_materials_lost` | yes/no | Whether school materials such as books or uniforms were lost in the flood | Convert to logical |
| `school_disrupted` | yes/no | Whether the flood disrupted the girls' schooling | Convert to logical; this is the survey outcome used by the modeling modules and lab-08 |

## Known quirks

- Exactly 3 duplicated submission ids: BR-0100, BR-0125, and BR-0251 each
  appear twice.
- A few zeros in `girls_enrolled` were exported as -0.0 artifacts.
- `cash_amount_kes` mixes comma thousands separators with plain numbers,
  so `readr::read_csv()` parses the whole column as text.
- `lead_time_hours` is blank exactly when `early_warning_received` is
  "no" - Kobo skip logic, not missing data, so the blanks must never be
  read as zeros.
- The analysis outcome for the modeling modules and lab-08 is
  `school_disrupted`.

## Loading

Canonical load call:

```r
binti_raw <- readr::read_csv(here::here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
```

or simply:

```r
source("data/binti-rising/load_data.R")
```

The loader parses `submission_date` as a Date, converts `county` to a
factor, and leaves every value untouched - cleaning is Module 14 and
lab-04 work.

## Used in modules

Modules 05, 06, 07, 09, 12, 13, 14, 15, 16, 17, 18, 19, 22, 24, 27, 28,
29, 30, and 35, and labs 03, 04, 08, and 09.
