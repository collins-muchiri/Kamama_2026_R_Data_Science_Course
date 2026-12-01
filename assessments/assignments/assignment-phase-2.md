# Assignment - Phase 2 (Weeks 4-8)

## Purpose

Phase 2 gave you the wrangling and EDA toolkit: importing with readr, reshaping with tidyr, transforming with dplyr, visualizing with ggplot2, and a first honest look at correlation and regression. This assignment asks for a complete exploratory report on one real dataset from the course.

## The task

Create `assignment_phase_2.Rmd`, an R Markdown report that runs end to end and documents a full exploratory analysis of one dataset:

- gapminder, loaded with `source(file.path("data", "gapminder", "load_data.R"))`: 1704 rows, 6 columns, no missing values, years 1952-2007; or
- the Binti household survey at `data/binti-rising/kobo-household-survey_synthetic_2026.csv`: expect three duplicated submission IDs (`BR-0100`, `BR-0125`, `BR-0251`), comma-formatted text in `cash_amount_kes`, 8 missing values and `-0.0` entries in `girls_enrolled`, and skip-logic blanks in `lead_time_hours`.

## Required report structure

1. **Introduction.** One paragraph: what the data is and what you set out to learn.
2. **Import.** Load the data with explicit, justified column types where relevant.
3. **Cleaning log.** Every decision you made (duplicates, missing values, impossible values), with the reason written where the decision happens.
4. **Descriptive statistics.** A summary table of the key variables, grouped meaningfully.
5. **Figures (at least four).** Each with informative axis labels, a title, and a caption; at least one must show covariation between a categorical and a numeric variable.
6. **One correlation.** Report the coefficient with its interpretation, and state explicitly what it does not show.
7. **One regression.** Fit a simple `lm()` model, interpret the coefficient of interest in plain language, and note the limitations.
8. **Limitations.** What the analysis cannot claim.
9. **`sessionInfo()`.** In a final chunk.

## Requirements

- [ ] The `.Rmd` knits without errors from a fresh session, and the rendered HTML is included with your submission.
- [ ] All file paths are relative; no absolute paths.
- [ ] Cleaning decisions are documented where they are made, not remembered afterwards.
- [ ] Every figure has labeled axes, a title, and a caption.
- [ ] Interpretations distinguish association from causation, every time.
- [ ] Code style: native pipe `|>`, snake_case, no `sapply()`.
- [ ] `set.seed()` is set once, if any randomness is used.

## Deliverables

1. `assignment_phase_2.Rmd`
2. The knitted HTML report.
3. Any figure files, if you choose to save them under `outputs/` with `ggsave()`.

## How this assignment is graded

The course rubric applies with these weights: Correctness 40%, Code quality 25%, Reproducibility 20%, Interpretation 15%. In this report, interpretation carries real weight: numbers alone earn less than numbers connected to honest claims.

## Self-grading

| Dimension | Weight | Ask yourself |
|---|---|---|
| Correctness | 40% | Does every chunk run in order from a blank session? Can each cleaned number be traced to a decision in the cleaning log? |
| Code quality | 25% | Is the report readable as prose plus code? Are chunks short, named, and purposeful? |
| Reproducibility | 20% | Does it knit from a fresh session with no manual steps? Is `sessionInfo()` recorded? |
| Interpretation | 15% | Does each figure and model result come with a plain-language sentence that stays within what the data supports? |
