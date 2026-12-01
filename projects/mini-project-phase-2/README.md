# Mini-Project 2 - End-to-End EDA Report (Phase 2)

## Task

Produce a complete exploratory data analysis report, rendered with R Markdown, on one of the two course datasets. The report should read as a document: prose that introduces and interprets, code that reproduces, and figures that earn their place. File name: `mini_project_phase_2.Rmd`.

## Dataset options

- **gapminder**, loaded with `source(file.path("data", "gapminder", "load_data.R"))`: a clean data frame with 1704 rows and 6 columns (`country`, `continent`, `year`, `lifeExp`, `pop`, `gdpPercap`), covering 142 countries and 5 continents across 1952-2007 in five-year steps, with no missing values. Kenya contributes 12 rows; Rwanda's 1992 `lifeExp` is 23.6.
- **The Binti household survey**, `data/binti-rising/kobo-household-survey_synthetic_2026.csv`: a synthetic Kobo export whose known quirks make it excellent cleaning practice. Expect exactly three duplicated submission IDs (`BR-0100`, `BR-0125`, `BR-0251`), 8 missing values and some `-0.0` entries in `girls_enrolled`, comma-formatted text in `cash_amount_kes`, and blank `lead_time_hours` wherever no early warning was received (skip logic). The data covers five counties: Tana River, Turkana, Kilifi, Samburu, Garissa.

## Required sections

1. Introduction and question.
2. Import, with explicit column types where relevant.
3. Cleaning log with documented decisions.
4. Descriptive statistics, grouped meaningfully.
5. At least four figures, each with axis labels, a title, and a caption.
6. One correlation with an honest interpretation.
7. One regression (`lm()`) with a plain-language reading of the coefficient and its limits.
8. Limitations.
9. `sessionInfo()` in a final chunk.

## Rubric alignment

| Dimension | Weight | Evidence in this project |
|---|---|---|
| Correctness | 40% | The report knits from a fresh session; cleaning decisions are correct and traceable; statistics are computed on the intended data. |
| Code quality | 25% | Chunks are short, named, and readable; prose and code alternate naturally. |
| Reproducibility | 20% | Relative paths only; no manual steps; `sessionInfo()` recorded. |
| Interpretation | 15% | Every figure and model result gets a plain-language reading that respects the association-versus-causation line. |

## Submission checklist

- [ ] `mini_project_phase_2.Rmd` knits without errors from a fresh session.
- [ ] The rendered HTML is saved alongside the `.Rmd`.
- [ ] All four-plus figures have labels, titles, and captions.
- [ ] The cleaning log covers every quirk you touched.
- [ ] The correlation and regression interpretations never claim causation.
- [ ] The code uses the native pipe `|>`, snake_case names, and no `sapply()`.
