# Mini-Project 1 - A Well-Organized Analysis Script (Phase 1)

## Task

Write one well-organized R script, `mini_project_phase_1.R`, that takes a small real dataset from raw import to a tidy, checked output using three to five single-purpose functions. The goal is to practise engineering habits on data with a known source, not simply to produce a file.

## Input options

Choose one:

- **Recommended real data:** run `Rscript data/fetch_scripts/fetch_worldbank_kenya.R` from the course root. Use one or more cached Kenya indicators (life expectancy, GDP per capita, population, under-five mortality). Record the indicator code, World Bank source, access date and licence. Do not treat the four indicators as interchangeable or assume complete years.
- **Offline real data:** Gapminder, loaded with `source(file.path("data", "gapminder", "load_data.R"))`.
- **Software-testing fixture:** a 20-50 row CSV you author yourself. Label it as self-authored; it is not empirical evidence about a population.

## Requirements checklist

- [ ] Between three and five functions, each doing exactly one job.
- [ ] Roxygen-style documentation (`#' @param`, `#' @return`) on every function.
- [ ] Input validation at the start of every data-handling function; check required columns, types, ranges, duplicates and missingness.
- [ ] No absolute paths; use `here::here()` or `file.path()`.
- [ ] Keep raw input unchanged; write cleaned output to `outputs/`.
- [ ] Preserve provenance columns or a separate metadata note identifying source, indicator and retrieval date.
- [ ] Report the number of rows read, rows excluded, missing values and duplicate keys.
- [ ] Runs top to bottom in a fresh session without unexplained warnings.
- [ ] R 4.3 or newer, native pipe `|>`, snake_case names, no `sapply()`.

## Expected deliverables

1. `mini_project_phase_1.R`
2. A data-source note (or a self-authored fixture note).
3. A tidy output under `outputs/`.
4. A short script-header description of the transformation and the unit of observation.

## Self-check

- Can a classmate reproduce the result from the documented source?
- Does the script fail loudly if a required field is missing?
- Are unknown or missing values preserved and reported rather than silently converted?
- Can every output row be traced to its input and transformation?
- Is a self-authored fixture kept distinct from a real-world dataset?
