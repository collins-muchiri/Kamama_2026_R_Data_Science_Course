# Module 35 - Capstone project: scoping and data selection

**Estimated time:** 4-8 hours
**Prerequisites:** Module 34 (Deployment basics: Shiny and Quarto publishing)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Name the five ingredients of a portfolio-worthy capstone and test a project idea against each of them.
2. Apply the course data policy - open license only, no copyrighted or personal data, under about 25 MB, source and license recorded - to any candidate dataset.
3. Rewrite a vague topic as a SMART data question: specific, measurable, achievable with the data, relevant, time-bounded.
4. Run a feasibility audit with `audit_dataset()` and interpret `n_rows`, `n_cols`, `n_complete_cols`, `total_missing`, `duplicate_rows`, and the column classes string.
5. Detect duplicate submission ids in the Binti Rising survey and say what cleaning they will require in Module 36.
6. Plan Weeks 27-32 as concrete milestones aligned with Milestone 4 in `PROGRESS.md`.
7. Draft a one-page proposal covering question, data, method, model, evaluation, milestones, and risks.

## 1. Phase 4 begins: from guided lessons to your own project

Modules 00 through 34 handed you tools one at a time, each on datasets chosen for you. Phase 4 - Modules 35, 36, and 37 - hands you the choosing. You will take one dataset, one question, and one pipeline from scoping to publication: this module scopes it, Module 36 builds the analysis, and Module 37 polishes and publishes it. That finished repository is the portfolio piece: the artifact a reader can open, run, and judge.

Self-paced does not mean unscheduled. The course maps the capstone onto a three-week arc - Weeks 14, 15, and 16 - matching Milestone 4 in `PROGRESS.md`. Work at your own speed, but tick the modules off as you go, because each one leaves a concrete artifact the next one assumes: a proposal, a pipeline, a published repo.

## 2. What makes a capstone portfolio-worthy

Five ingredients, and every capstone in this course needs all five:

1. A real question - not "explore X" but a question whose answer would tell someone something they did not know.
2. Real, openly licensed data - found by you, with a license you can name and a source you can cite.
3. A reproducible pipeline - one script that runs top to bottom on a fresh machine: the discipline of Modules 22 and 29.
4. At least one model with honest evaluation - a test set it never trained on and a comparison against a lazy baseline, as in Modules 23 through 27.
5. A written report a non-technical reader can follow - published, as Module 34 showed.

Weak capstones are usually not short on code; they are short on one of the five. The most common missing ingredient is the honest evaluation: a model graded on its own training rows proves nothing. The second most common is the question: "I will analyze this dataset" is a task, not a question.

## 3. Choosing your dataset: the course data policy

The policy lives in `data/README.md` at the course root, and it has four rules. First, open license only: the dataset must carry a license that permits use and redistribution - open government portals, World Bank Open Data, and similar open publications qualify. Second, no copyrighted or personal data: no scraped content you cannot license, no individual-level records with names, phone numbers, or locations that identify people; aggregate tables and synthetic or anonymized teaching data are the safe zone. Third, keep it under roughly 25 MB so the repository stays light enough to clone and push. Fourth, record the source and license - the URL, the license name, and the date you downloaded it - in your own `data/README.md`.

```r
file.exists(file.path("data", "README.md"))
#> TRUE: read the course data policy before choosing your dataset
```

The Binti Rising survey used throughout the course is the pattern to copy: a synthetic household survey file, clearly labeled as synthetic, with its structure documented in the data folder. Your capstone dataset should be describable in the same three lines: what it is, where it came from, under what license.

## 4. From topic to SMART data question

A topic is a word; a question is a sentence with a testable answer. The course uses the SMART test: specific, measurable, achievable with the data you actually have, relevant to a real audience, and time-bounded. Watch a vague topic earn each letter:

```r
# Topic:    "Development in Africa."
# SMART rewrite:
#   "In gapminder's 2007 data for African countries, how strongly is
#    life expectancy associated with log10 GDP per capita, and how
#    much of the country-to-country variation does that association
#    explain?"
#
# Specific   -> life expectancy and income, not "development"
# Measurable -> association strength and explained variation
# Achievable -> both variables exist in the data, per country, 2007
# Relevant   -> a reader who funds health programs can use it
# Time-bounded -> the year 2007, one snapshot, not all history
```

The fastest SMART check is the data check: write the question, then name the response variable and the features the model would use. If you cannot name them from columns you have, the question is not achievable with this data yet - either rescope it or find better data.

## 5. The feasibility audit: audit_dataset()

Before committing to a dataset, audit it. The module script defines one reusable function, `audit_dataset(df, name)`, that returns a compact tibble summarizing what you would be getting into: row and column counts, how many columns are complete, how many values are missing, how many full rows are duplicated, and a string of the column classes.

```r
audit_dataset <- function(df, name) {
  tibble::tibble(
    dataset         = name,
    n_rows          = nrow(df),
    n_cols          = ncol(df),
    n_complete_cols = sum(colSums(is.na(df)) == 0),
    total_missing   = sum(is.na(df)),
    duplicate_rows  = sum(duplicated(df)),
    column_classes  = paste(
      unique(vapply(df, function(x) class(x)[1], character(1))),
      collapse = ", "
    )
  )
}

audit_dataset(gapminder, "gapminder")
#> one compact row: 1704 rows, 6 columns, no missing values
```

Two design details repay attention. `vapply()` (not `sapply()`) extracts each column's first class because it names the expected output type and fails loudly otherwise. And the audit reads the data as it is - it does not fix anything. Its job is to tell you the price of admission before you pay it.

## 6. Auditing the course datasets

The script audits four datasets so you can calibrate your eye. gapminder is the clean extreme: 1704 rows by 6 columns, no missing values, no duplicate rows - every country-year appears once, so two full rows cannot match. iris has 150 rows across 3 species; ToothGrowth has 60 rows.

```r
library(readr)

binti <- readr::read_csv(
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)

audit_dataset(binti, "binti_rising")
#> one compact row; every value is computed live from the CSV itself
```

The Binti audit teaches the more realistic lesson: real survey files carry wrinkles. It contains exactly three duplicated submission ids - BR-0100, BR-0125, and BR-0251 - which the script surfaces directly:

```r
binti |>
  count(submission_id) |>
  filter(n > 1)
#> BR-0100, BR-0125, BR-0251: the ids that appear more than once
```

Note the distinction the audit draws: `duplicate_rows` counts full-row duplicates, while id-level duplicates can differ in other columns and still be the same submission twice. Cleaning that distinction is exactly the kind of decision Module 36's pipeline stage will make - and knowing it now, not mid-analysis, is the point of auditing first.

## 7. The Weeks 27-32 milestone plan

Milestone 4 in `PROGRESS.md` is the capstone, and it decomposes into three weekly milestones:

- Week 27 - this module. Question written as SMART, dataset chosen under the data policy, audit run, one-page proposal drafted, data placed in your project's `data/` folder with source and license recorded.
- Weeks 28-30 - Module 36. The reference pipeline - import, clean, EDA, model, evaluate, interpret, export - running top to bottom on your data, with a seeded split and a baseline comparison.
- Weeks 31-32 - Module 37. Hygiene pass passed, README and LICENSE in place, repository published, findings written for non-technical readers, capstone pinned.

Each week ends with an artifact, not a feeling. If Week 27 ends without a written proposal and an audited dataset, Weeks 28-30 has nothing to analyze - the milestones are sequential on purpose.

## 8. Common pitfalls

Three pitfalls account for most stalled capstones. First, too broad: "what drives health outcomes" is a book, not a project; scope down by year, by country, by one outcome and two or three candidate features. Second, data too clean or too dirty: a pre-summarized table with one row per group leaves nothing for a model to learn from, while a file with unfixable identifiers or ambiguous units cannot be cleaned into honesty - the audit exposes both before you commit. Third, the model as afterthought: choosing data first and discovering later that no column can serve as a response variable. The fix is the same every time: run the SMART check and the audit before you commit, not after.

## 9. The one-page proposal

The module ends with a one-page proposal, drafted in the exercises with explicit `Answer here:` fields: working title; the SMART question; the data (file, source, license, size, and why it can answer the question); the method (import, clean, EDA steps); the model (response, features, family and engine); the honest evaluation plan (split, seed, baseline); the Week 27-16 milestones; and risks with a fallback. One page is a budget: if it will not fit on one page, the project is too broad - return to Section 4 and scope down.

## Key Takeaways

- A portfolio-worthy capstone needs all five: a real question, openly licensed real data, a reproducible pipeline, one honestly evaluated model, and a report a non-technical reader can follow.
- The data policy has four rules: open license only, no copyrighted or personal data, under about 25 MB, source and license recorded.
- SMART turns topics into questions: specific, measurable, achievable with the data, relevant, time-bounded - and the achievability check is naming the response and features.
- `audit_dataset()` prices admission in one compact row: sizes, completeness, missingness, duplicates, and column classes, computed live from the file.
- Full-row duplicates and id-level duplicates are different problems; the Binti survey's three repeated submission ids (BR-0100, BR-0125, BR-0251) are the second kind.
- Weeks 27-32 map to Milestone 4: proposal, pipeline, publication - each week ends with an artifact.

## Checklist before Module 36

- [ ] I can name the five capstone ingredients and say which one my idea is weakest on.
- [ ] My dataset passes the data policy: open license, no personal data, under about 25 MB, source and license recorded.
- [ ] I wrote my question as one SMART sentence and can name the response variable and features it implies.
- [ ] I ran `audit_dataset()` on my chosen dataset and can interpret every column of its output.
- [ ] I know which of my columns will need cleaning, using the Binti duplicates and classes as my example.
- [ ] My one-page proposal is drafted, and Weeks 27-32 milestones are written down.
- [ ] I ran the exercises and checked my answers against the solutions.

**Next:** Module 36 - Capstone project: analysis, model and report, where your proposal becomes a pipeline you can run top to bottom.

## Free YouTube video and hands-on practice

Open the [free Module 35 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-35-capstone-scoping). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
