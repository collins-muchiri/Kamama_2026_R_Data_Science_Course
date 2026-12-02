# Contributing to the Kamama 2026 R Data Science Course

**Version:** 2.0 (2026 curriculum upgrade)

Thank you for considering a contribution. This course is open source (MIT,
see `LICENSE`) and built to be maintained in public. This document explains
how to contribute safely and effectively.

## Ways to contribute

| Type | Where | Notes |
|---|---|---|
| Fix a bug in lesson code or exercises | `modules/`, `labs/` | run the script first; state your R version and what failed |
| Improve a lesson's clarity or add further reading | `modules/*/README.md` | follow the module template (`docs/MODULE_TEMPLATE.md`) |
| Add or fix quiz questions | `assessments/quizzes/` + matching key in `assessments/answers/` | every question must state the module section it targets |
| Add a dataset | `data/` + `data/DATASETS.md` | read the data rules below; synthetic or open-license real data only |
| Add a fetch script | `data/fetch_scripts/` | cache to a git-ignored folder; never commit raw downloads |
| Improve assessments or the harness | `assessments/`, `tests/` | update `tests/testthat/` in the same change |
| Documentation and accessibility | `docs/`, README | plain language; define terms at first use |
| Report a bug | GitHub Issues | include the file path, the error text, and your R version |

## Ground rules

1. **No fabricated content.** No invented data sources, no placeholder text
   presented as real content, no claims of execution that did not happen.
   If you did not run something, say so.
2. **Open data only.** Anything added to `data/` must satisfy
   `data/README.md`: openly licensed source, documented provenance and
   license, no personal or scraped data, small files (under ~25 MB), naming
   convention `dataset-name_source_year.csv`.
3. **Respect licensing.** The course is MIT; third-party datasets keep their
   own licenses, which must be recorded in the dataset README.
4. **Template compliance.** New or edited modules must follow Template A-H
   (`docs/MODULE_TEMPLATE.md`) and declare estimated time, prerequisites,
   objectives, and the assessment hook they connect to.
5. **Assessment integrity.** Answer keys live only in `assessments/answers/`.
   Never embed answers in learner-facing quiz or exercise files.
6. **Version safety.** Code must run on R >= 4.3 without relying on
   undocumented behavior changes between R or package versions.

## Workflow

1. Fork or branch from `main`. Suggested branch names: `fix/<topic>`,
   `docs/<topic>`, `module/<topic>`, `assessment/<topic>`.
2. Make your changes.
3. Run the local hygiene gate before opening a pull request:

   ```bash
   Rscript scripts/parse_check.R
   ```

   It parses every course `.R` file, checks module template compliance, and
   verifies required root documents exist. It must exit 0.

4. If you touched `assessments/interactive/check_submission.R`, update and
   run the tests:

   ```r
   testthat::test_dir("tests/testthat")
   ```

5. Open a pull request against `main` with:
   - what changed and why,
   - what you actually ran to verify it (be precise; if you could not run
     something, say so explicitly),
   - links to any issues.

CI runs the same checks on every PR (`.github/workflows/course-checks.yml`).
A maintainer reviews for correctness, template compliance, data policy, and
honesty of claims before merge.

## Style conventions

- Code: tidyverse style, snake_case, `<-` assignment, comments explaining
  *why* and *expected output*.
- Lessons: concepts before code; every code block's output stated in a
  comment or the surrounding text; Key Takeaways and self-check at the end.
- Documentation: plain international English, short sentences, define terms
  at first use and add recurring terms to `docs/GLOSSARY.md`.
- Commits: imperative mood, one logical change per commit.

## Licensing

By contributing you agree that your contributions are licensed under the
repository's MIT license.
