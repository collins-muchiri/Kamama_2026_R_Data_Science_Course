# Module 33 - Git and GitHub best practices

**Estimated time:** 3-5 hours
**Prerequisites:** Module 32 (Databases and SQL from R)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Explain what version control adds to data work that emailed files and folder copies do not: a complete, labeled history of every change to every file.
2. Describe the git mental model - commits as snapshots, history as a chain - and the three places a file can live: working directory, staging area, repository.
3. Run the daily loop of git status, git add, git commit, git log, and git diff, and write commit messages with short imperative subjects.
4. Connect a local repository to GitHub with `usethis::use_git()` and `usethis::use_github()`, and keep the two in sync with git push and git pull.
5. Create branches, merge them, and describe how pull requests and issues organize collaboration on GitHub.
6. Keep .Rhistory, .RData, outputs/, large data files, and .Renviron secrets out of version control with a .gitignore file.
7. Undo mistakes safely with git restore and git revert, and explain why force-pushing shared branches is never acceptable.

## 1. Why version control for data work

Every analyst has met the folder that grows report.R, report_v2.R, report_v2_final.R, report_v2_final_fixed.R. File names cannot carry history: they do not say what changed, when, or why, and they do not protect you when two people edit the same file. Version control replaces the folder of copies with a single repository that remembers every version, who made it, and why - and lets any of them be recovered in seconds.

For data work the stakes are higher than convenience. An analysis is only trustworthy if you can say exactly which code produced which numbers, and a repository gives you that answer for every date in the project's life. It also lets you experiment fearlessly (branch, try, discard), and it is the transport layer for collaboration: the same tooling that moves your commits to GitHub brings a colleague's back. The course repository you are working through right now is itself version controlled - every script, template, and query you have written since Module 21 deserves the same protection.

## 2. The mental model: snapshots and history

Git (created by Linus Torvalds in 2005 to manage the Linux kernel source) records snapshots, not differences: a commit stores the state of the whole project at one moment, plus metadata - author, timestamp, message, and a pointer to the previous commit. History is therefore a chain of named snapshots you can walk in either direction, and each commit is identified by a unique hash.

The second idea is that a file lives in three places:

```
working directory  --git add-->  staging area  --git commit-->  repository (history)
```

You edit files in the working directory; `git add` stages exactly the changes you want; `git commit` writes the staged snapshot permanently. The staging area is what makes commits deliberate: you choose what goes into each one rather than sweeping in everything at once.

## 3. Getting started: configure git, create a repository

Git needs to know who you are, once per machine:

```bash
git config --global user.name "Wanjiru Kamau"
git config --global user.email "wanjiru@example.com"

git config --global --get user.name
#> Wanjiru Kamau

git --version
#> git version 2.x.y (any recent version is fine)
```

Inside RStudio, the friendliest way to turn a project folder into a repository is the usethis package:

```r
# install.packages("usethis")   # run once, first time only
usethis::use_git()
#> initializes a git repository in the project and writes a
#> starter .gitignore with the standard R entries; answer Yes
#> if it offers to restart R

usethis::git_sitrep()
#> a situation report: your user.name, user.email, and whether
#> git is ready to work
```

The terminal equivalent, run in the project folder, is simply `git init`.

## 4. The daily loop: status, add, commit, log, diff

Most days of data work are just this loop, run many times: check state, stage deliberately, commit with a message your future self can read.

```bash
git status
#> On branch main
#> Untracked files:
#>   analysis.R
#>
#> nothing added to commit but untracked files present
# (the branch is main or master, depending on your git version)

git add analysis.R
git status
#> Changes to be committed:
#>   new file:   analysis.R

git commit -m "Load gapminder and plot life expectancy by year"
#> [main (root-commit) <hash>] Load gapminder and plot life
#> expectancy by year

git log --oneline
#> <hash> Load gapminder and plot life expectancy by year
```

When you want to see what changed before committing, `git diff` is the answer:

```bash
git diff
#> a patch of unstaged edits: removed lines start with -,
#> added lines start with +

git diff --staged
#> the same view for edits already staged with git add
```

Commit messages deserve care. The subject line should be short and imperative - written to complete the sentence "If applied, this commit will ...". Commit small and often, one logical change per commit:

```bash
# Weak subjects - vague, verbless, or versioned by name:
#   update
#   fixed stuff
#   final version 2

# Strong subjects - short, imperative, specific:
git commit -m "Add province totals to county report"
git commit -m "Fix year filter in clean_survey.R"
```

## 5. Remotes: push, pull, and GitHub

A remote is a second copy of the repository on another machine - for this course, GitHub. GitHub adds backup, sharing, pull requests, and issues on top of plain git, but the transport itself is two commands: push publishes your local commits, pull brings remote commits home.

The friendliest way to create the remote is another usethis helper (it needs a GitHub account and will walk you through storing a personal access token the first time):

```r
usethis::use_github()
#> creates the repository on GitHub and connects it as the
#> remote "origin"; guides you through authentication if you
#> have no stored credentials yet
```

Then, in the terminal:

```bash
git remote -v
#> origin  https://github.com/<you>/<repo>.git (fetch)
#> origin  https://github.com/<you>/<repo>.git (push)

git push
#> your local commits travel to GitHub

git pull
#> commits made elsewhere (a collaborator, another machine)
#> arrive and are merged into your local copy
```

A habit that prevents most surprises: pull before you start a work session, push when you finish one.

## 6. Branches and merges

A branch is a movable pointer to a commit. Main is the shared truth; a feature branch is a parallel line of work that leaves main untouched until it is ready.

```bash
git switch -c add-kenya-chart    # git 2.23 or newer
#> Switched to a new branch 'add-kenya-chart'
# (on older git: git checkout -b add-kenya-chart)

# ... edit, add, commit on the branch ...

git switch main
git merge add-kenya-chart
#> Fast-forward, when main has not moved since you branched;
#> otherwise a merge commit combining both lines of work

git branch -d add-kenya-chart
#> the branch label is no longer needed once merged
```

If both branches changed the same lines, git pauses the merge and writes both versions into the file between `<<<<<<<` and `>>>>>>>` markers. You edit the file to the version you want, `git add` it, and commit - conflicts are normal, and short-lived branches keep them rare.

## 7. Pull requests, issues, and README discipline

A pull request is how a branch becomes team work: you push the branch to GitHub, open a pull request, and colleagues review, comment, and finally merge it. The terminal part is only the push:

```bash
git push -u origin add-kenya-chart
#> the branch and its commits appear on GitHub, ready to open
#> as a pull request from the repository's web page
```

Issues are numbered threads for bugs, questions, and tasks; commits and pull requests can reference them, so a fix always carries the reason it exists. Even working alone, opening a pull request for each feature builds the review habit early.

README discipline completes the picture. The README is the front door of the repository: what the project is, how to install and run it, and where the data comes from. Keep it current in the same commit that changes behavior, and tick `PROGRESS.md` as part of your module commit - a repository whose front door lies is worse than no repository at all.

## 8. What stays out: .gitignore, large data, and secrets

The R-flavored .gitignore written by `usethis::use_git()` keeps machine-local and regenerable files out of history. The entries that matter most for this course:

```bash
# R session state: machine-local noise, regenerated constantly
.Rhistory
.RData
.Rproj.user/

# generated outputs: rebuilt by the scripts on demand
outputs/
```

.Rhistory is an automatic log of past commands and .RData an automatic image of past objects; restoring a stale workspace silently changes what your scripts see, so neither belongs in history. Files under outputs/ are produced by code - version the code, not the product. Large data files stay out too: GitHub rejects files larger than 100 MB, and even smaller files bloat every future clone because history keeps every version forever. Keep data outside the repository and document in the README how each file is fetched or produced.

Secrets are the sharpest edge of the same rule. `.Renviron` stores API keys and tokens as NAME=value lines that R loads at startup:

```r
usethis::edit_r_environ()
#> opens .Renviron, where keys live as NAME=value lines
```

Never commit `.Renviron` - anyone who clones the repository gets your keys, and a credential that once entered history must be treated as compromised and rotated even after the file is removed, because every old commit still holds it. A common pattern is to commit a `.Renviron.example` listing the variable names but no values.

## 9. Undoing mistakes safely

Git makes mistakes cheap - if you undo them the right way:

```bash
git restore analysis.R
#> discards uncommitted edits to analysis.R (they are gone;
#> this is the one destructive command in the daily loop)

git restore --staged analysis.R
#> takes the file back out of the staging area; the edits
#> remain safely on disk

git revert <hash>
#> creates a NEW commit that undoes an earlier one; nothing in
#> history is rewritten
```

The distinction that matters on shared work: `git revert` adds a corrective commit and preserves history, so it is safe on branches other people already have; `git reset --hard` rewrites history, and `git push --force` overwrites the remote - together they destroy collaborators' work, so never force-push a shared branch. If you committed a secret, revert the commit and rotate the credential; the old commits still contain it.

## Key Takeaways

- Version control gives data work what folders and file names cannot: a complete, labeled, recoverable history of every change.
- Commits are snapshots; `git add` stages deliberately, `git commit` records, and the trio working directory - staging area - repository is the mental model behind every command.
- The daily loop is status, add, commit, log, diff; subjects stay short, imperative, and specific, and you commit small and often.
- GitHub is the remote: push publishes, pull synchronizes, branches isolate risky work, pull requests review it, and issues track it.
- .gitignore keeps .Rhistory, .RData, outputs/, large data files, and .Renviron out of history; any credential that touched history must be rotated.
- Undo safely: git restore for uncommitted edits, git revert for published ones - and never force-push a shared branch.

## Checklist before Module 34

- [ ] I can explain commits as snapshots and name the three places a file lives between edits.
- [ ] I ran the daily loop (status, add, commit, log, diff) in a real repository and wrote short imperative subjects.
- [ ] My project is connected to GitHub, and push and pull both work.
- [ ] My .gitignore keeps .Rhistory, .RData, outputs/, and large data files out of history.
- [ ] I practiced git restore and git revert in a scratch repository and can say when each is appropriate.
- [ ] I ran the exercises and checked my answers against the solutions.

**Next:** Module 34 - Deployment basics: Shiny and Quarto publishing, where the reports you have automated, queried, and now version-controlled finally reach their readers on the web.

## Free YouTube video and hands-on practice

Open the [free Module 33 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-33-git-and-github). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
