# Module 22 - Reproducible workflows: R Markdown, projects, here

**Estimated time:** 3-6 hours
**Prerequisites:** Module 21 (Linear regression)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain why rerunnable scripts and rendered reports are more reproducible than console memory and point-and-click analysis.
2. Work inside an RStudio Project (.Rproj) so every session opens with the working directory set to the project root.
3. Build portable file paths with `file.path()` and `here::here()`, and explain which one survives a drifting working directory.
4. Identify the three parts of an R Markdown document: the YAML header, markdown prose with inline code, and fenced R chunks.
5. Control a report with chunk options (echo, eval, include, cache, message, warning, fig.width, fig.height) and set document-wide defaults in a setup chunk.
6. Render a report programmatically with `rmarkdown::render()` behind a `rmarkdown::pandoc_available()` check, and verify the output file exists.
7. Record the software environment with `sessionInfo()` and describe what renv adds for larger projects.

## 1. Why reproducibility matters

An analysis can live in three places: the console history that vanishes the moment the window closes, your memory of which steps you ran, and the clicks between them. Only one of those is durable. A script reruns from a fresh session and rebuilds every artifact exactly; the printed output is disposable, the script is the analysis. Modules 00 through 21 trained you to work this way, one script at a time. This module adds the wrapper that makes the whole analysis travel: a document that computes its own numbers every time it is built.

```r
source(file.path("data", "gapminder", "load_data.R"))
gap_2007 <- gapminder |> dplyr::filter(year == 2007)

nrow(gap_2007)    # 142: one row per country, recomputed on every rerun
```

When a colleague asks where a number came from, the honest answer is "run this file" - and the file must run top to bottom, in a fresh session, inside the course project. Anything short of that is a story about an analysis, not the analysis itself.

## 2. RStudio Projects (.Rproj)

An RStudio Project binds a folder to R: File > New Project... creates (or attaches) a folder with an `.Rproj` file, and opening that file makes R start with the working directory already set to the project root. Environment history and open files travel with it. Every script in this course assumes you are inside the project - the working directory is the folder that contains README.md.

```r
getwd()
#> the project root, e.g. ".../Kamama_2026_R_Data_Science_Course";
#> if it prints a subfolder, reopen the project before running scripts
```

The habit that matters: open the project, never patch the directory by hand afterwards. Module 11 put it well - there is no `setproj()` in R; the Project IS the setting.

## 3. Paths that survive: file.path() and here::here()

`file.path()` joins path pieces with the correct separator for your operating system, but a relative path is still anchored to the working directory - move the anchor and the path breaks. `here::here()` anchors paths to the project root instead: it walks up the folder tree looking for a project marker (an `.Rproj` file, a `.here` file, a `.git` folder, a DESCRIPTION file) and builds paths from there. Scripts that use `here()` keep working even when R was launched from a subfolder.

```r
# install.packages("here")    # run once, first time only
library(here)

here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
#> a path anchored at the project root, wherever R was launched

file.exists(here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"))
#> [1] TRUE

identical(
  here("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv"),
  file.path("data", "binti-rising", "kobo-household-survey_synthetic_2026.csv")
)
#> [1] TRUE while the working directory is the project root; the moment
#> R starts somewhere else, file.path() drifts and here() stays right
```

The rule of thumb from Module 11 is worth repeating: `file.path()` builds the pieces, `here()` anchors them to the project.

## 4. R Markdown anatomy

An `.Rmd` file is plain text with three ingredients. First, a YAML header between two `---` lines that names the metadata: title, author, date, and output format. Second, markdown prose - the narrative, where inline code computes numbers at knit time instead of letting you type them. Third, fenced R chunks that run when the document is knit.

The skeleton of every report in this course:

````
---
title: "Binti Rising: county summary report"
author: "Kamama 2026 R Data Science Course"
date: "`r Sys.Date()`"
output: html_document
---

Prose in markdown. Inline code like `r nrow(gap_2007)` is computed
at knit time, never typed by hand.

```{r county-table, echo = FALSE}
head(gap_2007)
```
````

Reading the YAML keys: `title` is the headline, `author` the byline, `date` the dated stamp (here computed by inline `r Sys.Date()` so it refreshes on every render), and `output` the format Pandoc will produce, such as `html_document` or `pdf_document`. Everything below the second `---` is the body: prose and chunks, in document order.

## 5. Chunk options

Chunk options, written inside the chunk header braces, steer what each chunk shows:

- `echo`: show the code in the report (`FALSE` hides it, common in polished reports).
- `eval`: run the code (`FALSE` leaves the code as display only).
- `include`: run the code but hide its output - the standard choice for side effects such as saving a file.
- `cache`: store chunk results between knits so slow chunks skip rework; a stale cache can mask data that changed underneath it, so use it deliberately.
- `message`, `warning`: suppress package chatter and warnings in the rendered report.
- `fig.width`, `fig.height`: figure dimensions in inches.

The setup chunk sets defaults once for the whole document; individual chunks override them:

````
```{r setup, include = FALSE}
knitr::opts_chunk$set(echo = FALSE, message = FALSE, warning = FALSE)
library(dplyr)
library(ggplot2)
```

```{r lead-time-plot, fig.width = 7, fig.height = 4}
ggplot(binti, aes(county, lead_time_hours)) +
  geom_boxplot(fill = "grey85")
```
````

Here the plot chunk keeps the hidden-code default but overrides the figure size.

## 6. Inline code

Inline code is one backtick, the letter r, a space, an expression, and a closing backtick. It runs in document order like any chunk, so objects created by earlier chunks are available to it - and the prose can never drift from the data.

````
The export covers **`r nrow(gap_2007)` countries** across
**`r nrow(dplyr::distinct(gapminder, continent))` continents**.
````

```r
nrow(gap_2007)                               # 142: the first inline value
nrow(dplyr::distinct(gapminder, continent))  # 5: the second inline value
```

Verify inline values in the console by running the same expression. The report and the console must agree - and after the data is updated next month, they still will, because nothing was hand-typed.

## 7. The setup chunk convention

Name the first chunk `setup`, give it `include = FALSE`, and put in it everything every other chunk depends on: packages and document-wide chunk defaults. It is the `.Rmd` equivalent of a script's header block, and knitr runs it before anything else.

```r
# The setup chunk's contents:
knitr::opts_chunk$set(echo = FALSE, message = FALSE, warning = FALSE)
library(dplyr)
library(ggplot2)
```

When a report misbehaves, the setup chunk is the first place to look: a missing `library()` call there explains most "object not found" errors at knit time.

## 8. Rendering: rmarkdown::render() and Pandoc

The Knit button and `rmarkdown::render()` do the same job: evaluate every chunk, weave the results into the prose, and hand the finished markdown to Pandoc - the document converter bundled with RStudio - to produce the output format named in the YAML. Before rendering programmatically, check that Pandoc is available; the module script does exactly that and prints an informative message when it is not.

```r
# install.packages("rmarkdown")   # run once, first time only
library(rmarkdown)

rmarkdown::pandoc_available()
#> TRUE on standard RStudio installs; FALSE means reports will not
#> render until Pandoc is present
```

One detail worth knowing: `render()` evaluates the document in a fresh R session whose working directory is the folder holding the `.Rmd` file. Our report lives in `outputs/`, so its setup chunk re-anchors the knit root one level up, at the project root that contains `data/`. Run `22_workflows.R` top to bottom; it builds `outputs/binti_county_summary.Rmd` with `writeLines()`, renders it behind the Pandoc check, and verifies the HTML exists.

## 9. sessionInfo() and renv

Reproducible means reproducible on a recorded environment. End every analysis - and every report - with `sessionInfo()`, and paste its output into help requests and handovers.

```r
si <- sessionInfo()
si$R.version$version.string   # your R version; the patch number varies
                              # by machine, which is exactly the point
names(si$otherPkgs)           # the packages loaded in this session
```

When a project outgrows a `sessionInfo()` footnote, renv pins the exact package versions in a lockfile so the same library can be rebuilt elsewhere:

```r
# install.packages("renv")   # run once, first time only
# renv::init()               # start tracking the project's library
# renv::snapshot()           # record current versions in renv.lock
# renv::restore()            # rebuild that library from renv.lock
```

`sessionInfo()` is a note in the margin; renv is the full receipt. Start with the habit, reach for the machinery when a project has collaborators or a deployment to satisfy.

## Key Takeaways

- The script is the analysis: console output and clicks evaporate, while a script reruns from a fresh session and rebuilds every artifact.
- An `.Rproj` pins the working directory to the project root; `here::here()` re-anchors paths to that root even when R starts elsewhere, and `file.path()` joins path pieces portably.
- An `.Rmd` has three parts: a YAML header (title, author, date, output), markdown prose, and fenced ```{r} chunks; inline `r ...` code computes prose numbers at knit time.
- Chunk options steer the report: echo, eval, and include control visibility, cache trades freshness for speed, message and warning quiet the console, and fig.width and fig.height size figures in inches; the setup chunk sets defaults once.
- Render with the Knit button or `rmarkdown::render()`, checking `rmarkdown::pandoc_available()` first, then verify the output file exists.
- End every analysis with `sessionInfo()`, and let renv lock exact package versions when a project outgrows notes.

## Checklist before Module 23

- [ ] I can explain in two sentences why a script plus a rendered report beats console memory and clicking.
- [ ] I work inside the course RStudio Project, and `getwd()` prints the project root before I run module scripts.
- [ ] I built paths with both `file.path()` and `here::here()` and can say which one survives a drifted working directory.
- [ ] I ran `22_workflows.R`, rendered `outputs/binti_county_summary.Rmd`, and verified the HTML exists in `outputs/`.
- [ ] I can say what echo, eval, include, cache, message, warning, fig.width, and fig.height each control, and why the setup chunk comes first.
- [ ] I printed `sessionInfo()` and can explain in one sentence what `renv::snapshot()` and `renv::restore()` would add.

**Next:** Module 23 - Machine learning fundamentals with tidymodels, where the rerunnable-project discipline you just built becomes the container for your first train-and-test machine learning workflows.

## Free YouTube video and hands-on practice

Open the [free Module 22 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-22-reproducible-workflows). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
