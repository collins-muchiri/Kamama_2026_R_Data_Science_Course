# ============================================================
# Module 33 - Git and GitHub best practices
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
# ============================================================

# This module needs no R packages. The script talks to git the
# same way your terminal does, through system2(), and every
# command runs inside a throwaway repository under tempdir(),
# so nothing here can touch the course project or your own
# repositories. The lesson's bash blocks are the commands you
# will one day run for real.

# ---- 1. Guard: is git available? ----------------------------

has_git <- nzchar(Sys.which("git"))

if (!has_git) {
  message("git was not found on your PATH, so the demo below")
  message("is skipped. Install git from https://git-scm.com,")
  message("restart R, and run this file again.")
}

# Helpers: run_git() captures output, show_git() prints it.
# Printing explicitly keeps every result visible no matter how
# you run the file.

run_git <- function(args) {
  suppressWarnings(
    system2("git", args, stdout = TRUE, stderr = TRUE)
  )
}

show_git <- function(args) {
  out <- run_git(args)
  if (length(out) > 0) cat(out, sep = "\n")
  invisible(out)
}

repo_dir <- file.path(tempdir(), "kamama_git_demo")

# ---- 2. A scratch repository under tempdir() ----------------

if (has_git) {
  if (dir.exists(repo_dir)) {
    unlink(repo_dir, recursive = TRUE)   # start fresh
  }
  dir.create(repo_dir)

  show_git(c("init", repo_dir))
  #> Initialized empty Git repository in <...>/kamama_git_demo/.git/
  #> (the path is machine-dependent; the default branch will be
  #> main or master depending on your git version and settings)
}

# ---- 3. Who is committing? the identity check ---------------

# Every commit records an author. If git does not know your
# user.name and user.email yet, the commit steps are skipped
# with instructions rather than an error.

git_name  <- character(0)
git_email <- character(0)

if (has_git) {
  git_name  <- run_git(c("config", "--get", "user.name"))
  git_email <- run_git(c("config", "--get", "user.email"))
}

identity_ok <- length(git_name) > 0 &&
  nzchar(trimws(git_name[1])) &&
  length(git_email) > 0 &&
  nzchar(trimws(git_email[1]))

if (has_git && identity_ok) {
  cat("user.name:", trimws(git_name[1]), "\n")
  cat("user.email:", trimws(git_email[1]), "\n")
  #> user.name: <your configured name>
  #> user.email: <your configured email>
}

if (has_git && !identity_ok) {
  message("git user.name / user.email are not set, so the")
  message("commit steps are skipped. In any terminal, run:")
  message('  git config --global user.name "Your Name"')
  message('  git config --global user.email "you@example.com"')
  message("Then restart R and run this file again.")
}

# ---- 4. First commit: status, add, commit, log --------------

if (has_git && identity_ok) {
  writeLines(
    c(
      "# Kamama demo notes",
      "",
      "This file gives the scratch repository something to",
      "track. It lives under tempdir() and is removed at the",
      "end of this script."
    ),
    file.path(repo_dir, "notes.md")
  )

  show_git(c("-C", repo_dir, "status", "--short"))
  #> ?? notes.md
  #> "??": untracked - git sees the file but is not recording it

  show_git(c("-C", repo_dir, "add", "."))
  #> (no output: staging is silent)

  show_git(c("-C", repo_dir, "status", "--short"))
  #> A  notes.md
  #> "A": staged, ready for the next snapshot

  show_git(c("-C", repo_dir, "commit", "-m", "first commit"))
  #> [<branch> (root-commit) <hash>] first commit
  #> 1 file changed, 5 insertions(+)

  show_git(c("-C", repo_dir, "log", "--oneline"))
  #> <hash> first commit

  current_branch <- trimws(run_git(c(
    "-C", repo_dir, "rev-parse", "--abbrev-ref", "HEAD"
  )))
  cat("current branch:", current_branch, "\n")
  #> current branch: main (or master, depending on your setup)
}

# ---- 5. The daily loop: edit, diff, commit again ------------

if (has_git && identity_ok) {
  writeLines(
    c(
      "# Kamama demo notes",
      "",
      "This file gives the scratch repository something to",
      "track. It lives under tempdir() and is removed at the",
      "end of this script.",
      "",
      "## Summary",
      "",
      "Version control keeps every revision, not just the",
      "latest one."
    ),
    file.path(repo_dir, "notes.md")
  )

  show_git(c("-C", repo_dir, "diff"))
  #> a short patch: the added lines carry a leading +

  show_git(c("-C", repo_dir, "add", "."))
  show_git(c("-C", repo_dir, "commit", "-m", "Add summary to notes"))
  #> [<branch> <hash>] Add summary to notes
  #> 1 file changed, 5 insertions(+)

  show_git(c("-C", repo_dir, "log", "--oneline"))
  #> two lines, newest first; the second subject is short and
  #> imperative, so it will still make sense months from now
}

# ---- 6. A quick branch and merge ----------------------------

if (has_git && identity_ok) {
  show_git(c("-C", repo_dir, "checkout", "-b", "add-glossary"))
  #> Switched to a new branch 'add-glossary'

  writeLines(
    c(
      "# Kamama demo notes",
      "",
      "This file gives the scratch repository something to",
      "track. It lives under tempdir() and is removed at the",
      "end of this script.",
      "",
      "## Summary",
      "",
      "Version control keeps every revision, not just the",
      "latest one.",
      "",
      "## Glossary",
      "",
      "- commit: a named snapshot of the whole project",
      "- branch: a line of work that can be merged back"
    ),
    file.path(repo_dir, "notes.md")
  )

  show_git(c("-C", repo_dir, "add", "."))
  show_git(c("-C", repo_dir, "commit", "-m", "Add glossary to notes"))

  show_git(c("-C", repo_dir, "checkout", current_branch))
  #> Switched to branch '<main or master>'

  show_git(c("-C", repo_dir, "merge", "add-glossary"))
  #> Updating <old hash>..<new hash>
  #> Fast-forward
  #> (plus a one-line summary of notes.md: 5 insertions)
  #> a fast-forward merge: the branch simply extended main

  show_git(c("-C", repo_dir, "log", "--oneline"))
  #> three commits, newest first
}

# ---- 7. Cleanup ---------------------------------------------

if (has_git && dir.exists(repo_dir)) {
  unlink(repo_dir, recursive = TRUE)
  #> the scratch repository is gone; the course project was
  #> never touched
}

# What the demo did not cover: push and pull need a second copy
# of the repository - a remote such as GitHub. The lesson shows
# how usethis::use_git() and usethis::use_github() set that up.
# The commands you will run daily on the real course project -
# status, add, commit, log, diff, push, pull - are exactly the
# ones you just rehearsed.

# Done. Tick Module 33 in PROGRESS.md and move to the exercises.
