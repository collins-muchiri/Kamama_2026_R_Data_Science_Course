# Phase 2 Quiz - Wrangling, EDA and Statistics (Modules 12-22)

This quiz checks the Phase 2 toolkit: importing and cleaning real survey data, reshaping and joining tables, exploratory visualization, and a first honest look at correlation and regression. Answer every question before consulting the key in `assessments/answers/quiz-phase-2-key.md`.

Time: about 20 minutes. Each question has exactly one best answer.

### Module 12

**Q1.** You are importing the Binti household survey and want column types fixed at read time rather than guessed. Which `readr::read_csv()` argument controls this?

- A. `col_types`
- B. `types`
- C. `spec`
- D. `guess_max`

### Module 13

**Q2.** A wide table records one column per survey year. Which tidyr function reshapes it into a long table with `year` and `value` columns?

- A. `pivot_wider()`
- B. `pivot_longer()`
- C. `separate()`
- D. `unnest()`

### Module 14

**Q3.** The survey table has one row per household, and a county lookup table has one row per county. You want to keep every household row and attach county metadata where it exists. Which call does this?

- A. `inner_join(survey, county_lookup, by = "county")`
- B. `left_join(survey, county_lookup, by = "county")`
- C. `full_join(survey, county_lookup, by = "county")`
- D. `anti_join(survey, county_lookup, by = "county")`

### Module 15

**Q4.** The Binti survey contains exactly three submission IDs (`BR-0100`, `BR-0125`, `BR-0251`) that each appear twice. What is the defensible first response?

- A. Silently run `unique()` on the whole data frame and move on
- B. Leave them in place, because duplicated IDs are always meaningful
- C. Inspect the duplicated rows, confirm they are true repeats, keep one row per `submission_id`, and record the decision
- D. Assign new submission IDs to the extra rows

**Q5.** `girls_enrolled` contains 8 missing values and some `-0.0` entries. Which treatment matches the course's cleaning principles?

- A. Replace every `NA` with zero and delete the `-0.0` rows
- B. Drop every row that contains any missing value
- C. Leave the column untouched and never mention it in the report
- D. Keep the missing values as `NA`, treat `-0.0` as `0`, and document both decisions in the cleaning log

### Module 16

**Q6.** `lead_time_hours` is blank whenever a household did not receive an early warning (skip logic). What is the correct treatment when you later summarize lead time?

- A. Replace the blanks with `0` so the mean computes
- B. Keep them as `NA` and summarize lead time only for households that received a warning
- C. Fill the blanks with the county average lead time
- D. Delete every household that did not receive a warning

### Module 17

**Q7.** You want to see how `household_size` varies across the five counties. Which display best shows covariation between a categorical and a numeric variable?

- A. Side-by-side boxplots (or density plots) of `household_size`, one per county
- B. A scatterplot with county on one axis
- C. A single histogram of `county`
- D. A line plot of `household_size` against `submission_date`

### Module 18

**Q8.** In ggplot2, what is the difference between `aes(color = county)` and `color = "steelblue"` inside a geom?

- A. They are interchangeable
- B. `aes(color = county)` maps the variable, so colors and a legend differ by county, while `color = "steelblue"` sets one fixed color for the whole layer
- C. `color = "steelblue"` creates a mapping, and `aes()` sets a constant
- D. Both work only with `geom_point()`

### Module 19

**Q9.** Which code formats the y-axis of a cash-amount chart with thousands separators?

- A. `scale_y_continuous(labels = scales::label_comma())`
- B. `scale_y_percent()`
- C. `ylab("comma")`
- D. `scale_y_discrete(labels = comma)`

### Module 20

**Q10.** In the Binti data, households that received cash assistance tend to report fewer disrupted school days. Which interpretation is honest?

- A. Cash assistance causes fewer disruptions, and the report can say so directly
- B. Any correlation above 0.5 proves causation
- C. The pattern is an association; claiming causation would require a design that rules out confounding, since households that receive cash may differ in other ways
- D. A correlation this strong means there is no real relationship

### Module 21

**Q11.** You fit `lm(lifeExp ~ gdpPercap, data = gapminder)`. How should the coefficient on `gdpPercap` be read?

- A. As proof that income causes longer life
- B. As the predicted life expectancy of the richest country
- C. As the share of variance explained by the model
- D. As the average change in predicted `lifeExp` associated with a one-unit increase in `gdpPercap`

### Module 22

**Q12.** In an R Markdown report, which chunk option keeps a figure in the output while hiding the code that produced it?

- A. `eval = FALSE`
- B. `include = FALSE`
- C. `warning = FALSE`
- D. `echo = FALSE`
