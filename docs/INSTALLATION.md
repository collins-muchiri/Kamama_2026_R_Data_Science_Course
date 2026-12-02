# Installation Guide

**Related:** `README.md` (quick start), `docs/REPRODUCIBILITY.md`,
`docs/ACCESSIBILITY.md` (low-spec and offline notes)

Everything below is free. Total download is roughly 500 MB (R + RStudio) and
installation takes under 30 minutes on any modern machine.

---

## 1. What to install

| Tool | Version | Required? | Why |
|---|---|---|---|
| R | 4.3.0 or newer | Required | the language itself |
| RStudio Desktop | current release | Required (recommended) | the IDE used throughout the lessons |
| Git | any recent | Required | used by Module 33 and for your capstone |
| Quarto | current release | Optional | Module 34 publishing; `quarto render` reports |

## 2. Windows

1. **R:** download the installer from <https://cran.r-project.org/> (base R,
   "Download R for Windows" > install). Accept the defaults.
2. **RStudio:** <https://posit.co/download/rstudio-desktop/> - choose the
   Windows installer. Install *after* R.
3. **Git:** <https://git-scm.com/download/win> (Git for Windows includes
   Git Bash, which Module 33 uses). During setup, "Git from the command line
   and also from 3rd-party software" is the recommended option.

## 3. macOS

1. **R:** <https://cran.r-project.org/> - "Download R for macOS"; pick the
   installer matching your macOS version (ARM build for Apple Silicon).
2. **RStudio:** <https://posit.co/download/rstudio-desktop/>.
3. **Git:** open Terminal and run `git --version`; macOS prompts to install
   the command-line tools. (Homebrew users: `brew install git`.)

## 4. Linux (Ubuntu/Debian example)

```bash
# R from CRAN (recommended: add the CRAN apt repo for current versions)
sudo apt update && sudo apt install -y r-base r-base-dev
# RStudio: download the .deb for your architecture from
#   https://posit.co/download/rstudio-desktop/  then:
sudo apt install -y ./rstudio-*.deb
# Git
sudo apt install -y git
```

## 5. Verify the installation

Open RStudio and run, line by line, in the console:

```r
R.version.string          # should print R version 4.3.x or newer
sessionInfo()             # note locale and attached base packages
```

In a terminal (outside R):

```bash
git --version             # git version 2.x
```

Then clone and open the course:

```bash
git clone https://github.com/collins-muchiri/Kamama_2026_R_Data_Science_Course.git
cd Kamama_2026_R_Data_Science_Course
```

RStudio: **File > Open Project**, select the `.Rproj` (or open the folder).
The green-project indicator should appear in the toolbar.

## 6. Install the course package stack

The teaching stack is documented in the `Suggests:` field of `DESCRIPTION`.
To install everything in one session (recommended before going offline):

```r
packages <- c(
  "tidyverse", "readr", "dplyr", "tidyr", "stringr", "lubridate", "forcats",
  "ggplot2", "here", "rmarkdown", "knitr", "learnr", "tidymodels", "shiny",
  "jsonlite", "httr", "DBI", "RSQLite", "renv", "testthat"
)
install.packages(packages, repos = "https://cloud.r-project.org")
```

Notes:

- `tidyverse` already includes readr, dplyr, tidyr, stringr, forcats and
  ggplot2; the explicit list keeps every course dependency visible.
- Installation is one-time per machine; loading (`library(packages)`) is
  per-session, as taught in Module 01.
- Disk footprint is under 1 GB. On the smallest machines, install only what
  the current stage needs and return later (every lesson states which
  packages it uses at the top).

## 7. Recommended RStudio settings

Tools > Global Options:

- **Appearance:** increase font size until comfortable (accessibility note
  in `docs/ACCESSIBILITY.md`); a dark theme is fine.
- **Code > Saving:** default text encoding UTF-8.
- **General:** *never* check "Restore .RData into workspace at startup" -
  fresh sessions are the reproducibility habit taught in Module 22.
- **R Markdown:** leave "Show output inline for all R Markdown documents"
  on if you like the notebook view.

## 8. Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `install.packages()` fails with "package not available" | R too old for the package version | update R to >= 4.3 (Section 2-4); re-check `R.version.string` |
| Package install warns "non-zero exit status" (Linux) | missing system build libraries | `sudo apt install build-essential libcurl4-openssl-dev libssl-dev libxml2-dev` then retry |
| `Error: object 'here' not found` in a lab | package not installed/loaded | run Section 6, or `install.packages("here")` |
| Plots do not appear | Plots pane collapsed or device issue | reopen the Plots pane; restart R session (Session > Restart R) |
| `git` not found in RStudio's terminal | Git installed after RStudio, or not on PATH | restart RStudio; on Windows re-run the Git for Windows installer choosing PATH option |
| Module script "cannot open file ..." | working directory is not the course project | reopen via File > Open Project; verify `getwd()` points at the course root |
| CSV loads with wrong types | exactly the exercise in Module 14 | not a bug: the data dictionaries in `data/*/README.md` list expected quirks |

## 9. Low-spec and offline setups

- **4 GB RAM machines:** everything in this course runs comfortably; see
  `docs/ACCESSIBILITY.md` section 1.
- **No RStudio:** any editor + `Rscript file.R` works; reports render with
  `rmarkdown::render()` or `quarto render`.
- **Offline:** complete Section 6 once while connected; the two committed
  datasets ship with the repository, and `load_data.R` scripts cache
  downloads after first use. Network-only content is listed in
  `docs/ACCESSIBILITY.md` section 2.

## 10. When something still fails

Open a GitHub issue (`CONTRIBUTING.md` "Reporting problems") with: OS and R
version (`R.version.string`), the exact command, and the full error text.
Accessibility blockers are prioritized.
