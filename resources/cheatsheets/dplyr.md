# dplyr Cheatsheet

The dplyr verbs for transforming data frames, plus joins and the patterns the course uses most. Examples use the native pipe `|>`.

## The verbs

| Verb | Job | Example |
|---|---|---|
| `filter()` | keep rows | `filter(survey, county == "Turkana")` |
| `arrange()` | sort rows | `arrange(survey, desc(household_size))` |
| `select()` | keep columns | `select(survey, county, household_size)` |
| `mutate()` | new or changed columns | `mutate(survey, cash = parse_number(cash_amount_kes))` |
| `summarise()` | collapse to one row per group | `summarise(survey, mean_size = mean(household_size))` |
| `group_by()` | declare groups | `group_by(survey, county)` |
| `count()` | tally rows | `count(survey, county)` |
| `distinct()` | unique rows | `distinct(survey, submission_id, .keep_all = TRUE)` |
| `rename()` | rename columns | `rename(survey, size = household_size)` |
| `relocate()` | move columns | `relocate(survey, submission_id)` |
| `slice_max()` | pick rows by position | `slice_max(survey, household_size, n = 5)` |

## select() helpers

```r
select(survey, starts_with("school"))
select(survey, ends_with("_kes"))
select(survey, contains("cash"))
select(survey, where(is.numeric))
select(survey, !submission_date)
```

## across()

```r
survey |>
  group_by(county) |>
  summarise(
    across(c(household_size, respondent_age), \(x) mean(x, na.rm = TRUE))
  )
```

## Joins

| Join | Keeps |
|---|---|
| `left_join(x, y, by = "county")` | all rows of `x`, matches from `y`; unmatched cells become `NA` |
| `inner_join(x, y, by = "county")` | only rows present in both tables |
| `full_join(x, y, by = "county")` | all rows of both tables |
| `semi_join(x, y, by = "county")` | rows of `x` that have a match in `y` (no columns from `y`) |
| `anti_join(x, y, by = "county")` | rows of `x` with no match in `y` |

## The native pipe

```r
survey |>
  filter(!is.na(cash_amount_kes)) |>
  group_by(county) |>
  summarise(
    households  = n(),
    median_cash = median(cash_amount_kes, na.rm = TRUE)
  )
```

## Common patterns

- Grouped summary: `group_by()`, then `summarise()`, then `arrange()` the result.
- Use the `.groups` argument of `summarise()` to be explicit about what happens to grouping.
- Ranking within groups: `group_by() |> mutate(rank = rank(desc(x)))`.
- Checking duplicates: `count(x, submission_id) |> filter(n > 1)`.
- Replacing `sapply()`: prefer `map_dbl()` or `vapply()` for predictable output types.

---

Official function documentation: https://www.rdocumentation.org/ and the tidyverse style guide: https://style.tidyverse.org/
