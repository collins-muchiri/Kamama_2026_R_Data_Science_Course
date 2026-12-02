# Module 37 - Capstone project: portfolio write-up and publishing

**Estimated time:** 4-8 hours
**Prerequisites:** Module 36 (Capstone project: analysis, model and report)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Structure a project README with the six sections a stranger needs: question, data, method, findings, reproducibility, and contact.
2. Write a findings section that leads with the answer and stays readable to a non-technical audience.
3. Run `audit_project()` over a project folder and fix the red flags it reports: absolute paths, `setwd()` calls, and missing `set.seed()` before sampling or splitting.
4. Capture `sessionInfo()` to disk and explain what it documents about your analysis environment.
5. Choose and add a LICENSE (the course uses MIT) and record it in your repository.
6. Publish a capstone: create your own repository, push the project, and add a descriptive repo description and topics.
7. Complete the final self-audit and close out Milestone 4 in `PROGRESS.md`.

## 1. From project to portfolio

After Module 36, your capstone runs. After this module, your capstone works for you when you are not in the room: a stranger - a hiring manager, a collaborator, a future you - lands on the repository, understands the question within a minute, re-runs the pipeline, and trusts the findings because every claim traces to code. That is the difference between a project and a portfolio piece.

The work is deliberately unglamorous: a README, a hygiene pass, a LICENSE, a push. Each step is small; together they are what separates a folder of scripts from a published, citable piece of work.

## 2. The project README: six sections

The README is the front door. Six fixed sections, in this order:

```markdown
# Project title

## Question
The SMART data question, in one sentence.

## Data
What the data is, where it came from, its license and download date,
and its size - the record your data/README.md already carries.

## Method
The pipeline in order: import, clean, EDA, model, evaluate, export -
with the script and folder names a reader needs.

## Findings
Lead with the answer. Then the evidence. Then the limits.

## Reproducibility
How to re-run everything: required packages, the seed, sessionInfo().

## Contact
Name, GitHub handle, email.
```

Two of the sections do disproportionate work. Findings is the only section many readers will finish, and Reproducibility is the section that turns a claim into a checkable one. Write both with care; the rest can be brief but must be complete.

The module script writes this skeleton to `outputs/capstone_README_template.md` with `Answer here:` prompts under every section, ready to copy into your capstone repository.

## 3. Findings for non-technical readers: lead with the answer

Non-technical readers do not want your method first; they want your answer first, then the evidence that earns it, then the caveat that keeps it honest. The pattern is three sentences deep, and every claim carries exactly one number from your own tables:

```r
# Findings pattern for the capstone report:
#   1. ANSWER   - one sentence stating the result in plain words.
#   2. EVIDENCE - the number behind it, quoted from the coefficient
#                 table or the metrics CSV, with its units.
#   3. CAVEAT   - what this cannot prove, stated without hedging
#                 into uselessness.
#
# Example shape (using the Module 36 model):
#   "In 2007, richer countries tended to live longer."        (answer)
#   "Each tenfold rise in GDP per capita went with about the
#    log10_gdp slope from the model table, in years, and the model
#    beat the mean baseline on countries it never saw."      (evidence)
#   "This is an association, not proof that income causes
#    longevity."                                             (caveat)
```

The discipline is subtraction: cut every sentence a busy reader does not need. Jargon that survives the cut - rmse, regression - gets one parenthetical of plain language the first time it appears, and never again.

## 4. The final code hygiene pass: audit_project()

Before publishing, audit your own code the way a reviewer would. The module script defines `audit_project(project_dir)`, which scans every `.R` and `.Rmd` file under a folder for three red flags: absolute paths (`C:/`, `/Users/`, `/home/` spellings), calls to `setwd()`, and files that use `sample()` or `initial_split()` without a `set.seed()` anywhere in them.

```r
audit_one_file <- function(f) {
  lines <- readLines(f, warn = FALSE)
  needs_seed <- any(grepl("sample\\(|initial_split\\(", lines))
  has_seed   <- any(grepl("set\\.seed\\(", lines))
  tibble::tibble(
    file           = f,
    n_lines        = length(lines),
    absolute_paths = any(grepl("C:/|/Users/|/home/", lines)),
    setwd_found    = any(grepl("setwd\\(", lines)),
    seed_ok        = !needs_seed || has_seed
  )
}

audit_project <- function(project_dir = ".", exclude = character()) {
  r_files <- list.files(
    project_dir,
    pattern     = "\\.R$|\\.Rmd$",
    recursive   = TRUE,
    ignore.case = TRUE,
    full.names  = TRUE
  )
  r_files <- r_files[!basename(r_files) %in% exclude]
  if (length(r_files) == 0) {
    return(tibble::tibble(
      file = character(), n_lines = integer(),
      absolute_paths = logical(), setwd_found = logical(), seed_ok = logical()
    ))
  }
  dplyr::bind_rows(lapply(r_files, audit_one_file))
}
```

The checks are text heuristics - they read comments as readily as code - so the audit's verdict is a filter for a human read, not a replacement for one. The script runs the audit on the course root itself as a live demonstration, then collapses the per-file findings into a three-row pass-or-review checklist:

```r
audit_results <- audit_project(".", exclude = "37_capstone_publishing.R")

audit_checklist <- tibble::tibble(
  check = c(
    "No absolute paths in .R/.Rmd files",
    "No setwd() calls in .R/.Rmd files",
    "set.seed() present wherever sample()/initial_split() is used"
  ),
  files_flagged = c(
    sum(audit_results$absolute_paths),
    sum(audit_results$setwd_found),
    sum(!audit_results$seed_ok)
  ),
  status = ifelse(files_flagged == 0, "PASS", "REVIEW")
)

audit_checklist
#> three rows, PASS or REVIEW per check, computed live from the
#> course's own files - read any REVIEW rows before dismissing them
```

Why these three flags: an absolute path breaks the moment anyone else runs the code; `setwd()` is the fingerprint of a script that only works from one folder; and an unseeded split means no one - including you - can reproduce the results you are about to publish. For your capstone, run `audit_project()` on your project folder and drive every row to PASS before the push.

## 5. sessionInfo() and set.seed() discipline

Reproducibility is two artifacts, both cheap. The seed: one `set.seed()` call before the first random draw in every script that samples or splits, so a rerun rebuilds the same numbers. The environment record: `sessionInfo()`, which documents your R version, locale, and attached packages - the context another machine needs to match your results.

```r
R.version.string
#> the R version string on your machine; your value will differ -
#> record it in the report's reproducibility section

writeLines(
  capture.output(sessionInfo()),
  file.path("outputs", "sessionInfo.txt")
)
# -> outputs/sessionInfo.txt: the full R version, locale, and
#    attached-packages record for the report's appendix
```

The rule the course has followed since Module 23: the seed comes before the randomness, and the environment record ships with the results. Your capstone repository should contain a `sessionInfo.txt` (or a reproducibility section quoting it) and a named seed in every script that needs one.

## 6. Choosing a LICENSE

A repository without a license is not public domain; it is "all rights reserved by default," which means nobody can legally reuse your work. Code projects overwhelmingly use one of the short permissive licenses, and this course uses MIT: short, permissive, and requiring only that the copyright notice and permission text accompany copies of the code.

```r
# In YOUR capstone repository (not the course repo):
# usethis::use_mit_license("Your Name")
# -> writes LICENSE (and LICENSE.md) with the MIT text and your
#    copyright line
```

Reports and datasets often carry a creative license instead - data needs attribution more than it needs code-style permissions, and licenses such as CC BY serve that case. The minimum for this course: a LICENSE file for the code, and the data's own license recorded in `data/README.md`, as Module 35 required.

## 7. Publishing: your own repository

Publishing is Module 33's mechanics pointed at your own work. Two routes to the same place. Route one, by hand: create an empty repository at `github.com/new` with a descriptive name, then initialize, commit, and push your project folder to it. Route two, from R: run `usethis::use_github()` from inside the project, which creates the repository and pushes for you (it needs git configured and a GitHub account connected, exactly as in Module 33).

```r
# Publishing checklist, run in YOUR capstone project folder:
#   1. Create the repository: github.com/new, a descriptive name,
#      or usethis::use_github() from the project.
#   2. Push everything: the scripts, README, LICENSE, data
#      documentation, and outputs.
#   3. About (the gear icon on the repo page): add a one-sentence
#      description and topics such as r, data-science, capstone.
#   4. Confirm the LICENSE file and data/README.md citations are
#      in the pushed tree.
```

The description and topics are not decoration: they are what search and profile visitors see first, and a repository named `final-project` with no description is indistinguishable from an abandoned one.

## 8. Making it discoverable and viewable

Three finishing touches turn a pushed repository into a findable one. First, render a viewable report: enable GitHub Pages in the repository settings (deploying from a branch or with an action), or run `quarto publish gh-pages` from the terminal for a Quarto-based report - remember from Module 34 that Pages hosts static files, so a Shiny app needs shinyapps.io or Posit Connect instead. Second, pin the capstone: on your GitHub profile, use "Customize your pins" to place the repository at the top of your profile, where every visitor sees it. Third, keep the README's contact section truthful - a handle and an email a stranger can actually reach.

```r
# Discoverability checklist:
#   [ ] the report is viewable online (GitHub Pages or quarto publish)
#   [ ] the capstone is pinned on your GitHub profile
#   [ ] the repo description and topics are filled in
#   [ ] the README contact section names a real channel
```

## 9. The final self-audit

Close the course the way a reviewer would: run the checks, read the flags, publish only when the checklist is green. The audit covers the code; the README, license, seed, and environment record cover the rest. Then close the loop with `PROGRESS.md`: completing Module 37 completes Milestone 4, so tick Modules 35, 36, and 37 there, and record the published repository's URL beside the milestone - the course is designed so that finishing Module 37 and publishing the capstone are the same act.

## Key Takeaways

- A portfolio piece is a repository a stranger can understand in a minute and re-run without you; the README's six sections are the front door.
- Findings lead with the answer, carry one number per claim, and end with the caveat; non-technical readers finish Findings and Reproducibility and skim the rest.
- `audit_project()` turns reviewer instincts into a checklist: absolute paths, `setwd()`, and unseeded sampling or splitting - drive every row to PASS before publishing.
- Reproducibility ships two artifacts: the seed before every random draw, and `sessionInfo()` written to disk with the results.
- Unlicensed code is all-rights-reserved by default; the course uses MIT for code, with the data license recorded separately in `data/README.md`.
- Publishing is create, push, describe, license, and optionally render online - then pin the repository so your profile leads with your best work.

## Course Complete Checklist

- [ ] `audit_project()` passes on my capstone folder: no absolute paths, no `setwd()`, and a `set.seed()` wherever I sample or split.
- [ ] My capstone README has all six sections, and the Findings section leads with the answer.
- [ ] A `sessionInfo()` record ships with my capstone (in the report appendix or `outputs/sessionInfo.txt`).
- [ ] My repository has a LICENSE (MIT for code) and the data license recorded in `data/README.md`.
- [ ] My repository has a one-sentence description and topics, and the report is viewable online (GitHub Pages or `quarto publish`) or shared as a rendered file.
- [ ] The capstone repository is pinned on my GitHub profile.
- [ ] I ticked Modules 35, 36, and 37 in `PROGRESS.md` - Milestone 4 is complete - and I published my capstone.

**Course complete.** Finishing this checklist completes Milestone 4 in `PROGRESS.md`: tick Modules 35-37, publish your capstone, and you have finished the Kamama 2026 R Data Science Course - with a working, licensed, published project to show for it.

## Free YouTube video and hands-on practice

Open the [free Module 37 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-37-capstone-portfolio-publishing). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
