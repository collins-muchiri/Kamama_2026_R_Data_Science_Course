# tidyr Cheatsheet

tidyr reshapes data between wide and long layouts and tidies cells. Long format is the course default for analysis and plotting.

## pivot_longer()

Wide to long: collapse columns into name/value pairs.

```r
gap_wide |>
  pivot_longer(
    cols = starts_with("19"),     # columns to collapse
    names_to = "year",            # new column holding old column names
    values_to = "life_exp"        # new column holding the values
  )
```

## pivot_wider()

Long to wide: spread name/value pairs into columns.

```r
gap_long |>
  pivot_wider(
    names_from = year,            # column whose values become new names
    values_from = life_exp,       # column whose values fill the cells
    values_fill = NA              # filler for missing combinations
  )
```

## separate() and unite()

```r
separate(submission_id, into = c("prefix", "number"), sep = "-")
unite(full_name, given_name, family_name, sep = " ")
```

## Missing values

| Function | Job |
|---|---|
| `drop_na(df, lead_time_hours)` | drop rows missing the named column |
| `replace_na(df, list(cash_amount_kes = 0))` | replace `NA` with a chosen value |
| `complete(df, county, year)` | add missing level combinations, filled with `NA` |
| `fill(df, county, .direction = "down")` | carry the last value forward (use sparingly) |

## Rectangling

Nested lists inside columns, common in JSON exports, are straightened with `unnest_longer()`, `unnest_wider()`, and `hoist()`.

## Joins reminder

Reshaping and joining solve different problems: pivots move values between rows and columns, joins combine tables. In dplyr:

```r
left_join(survey, county_lookup, by = "county")   # keep all survey rows
anti_join(survey, county_lookup, by = "county")   # survey rows with no match
```

---

Official function documentation: https://www.rdocumentation.org/ and the tidyverse style guide: https://style.tidyverse.org/
