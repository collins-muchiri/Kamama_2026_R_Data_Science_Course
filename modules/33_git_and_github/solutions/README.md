# Module 33 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Commands run in a terminal (RStudio Terminal pane or Git Bash). Hashes differ every time; wherever you see `<hash>`, read the real value from your own `git log --oneline`.

## Exercise 1 - First contact: init and commit

```bash
mkdir git_practice
cd git_practice

git init
#> Initialized empty Git repository in <...>/git_practice/.git/

git status
#> On branch main            (or master, depending on your setup)
#> No commits yet
#> nothing to commit (create/copy files and use "git add" to track)

echo "My practice repository plan" > plan.txt

git status
#> Untracked files:
#>   plan.txt

git add plan.txt

git status
#> Changes to be committed:
#>   new file:   plan.txt

git commit -m "Add plan for practice repository"
#> [main (root-commit) <hash>] Add plan for practice repository

git log --oneline
#> <hash> Add plan for practice repository
```

Explanation: `git init` builds the history machinery; the file then moves from untracked (working directory only) to staged (`git add`) to committed (`git commit`) - the three-places model from the lesson in action.

## Exercise 2 - The daily loop

```bash
echo "Practice the loop daily" >> plan.txt

git diff
#> diff --git a/plan.txt b/plan.txt
#> ...
#> +Practice the loop daily

git add plan.txt

git diff
#> (empty: nothing unstaged any more)

git diff --staged
#> +Practice the loop daily

git commit -m "Explain the practice goal in plan.txt"

git log --oneline
#> <hash> Explain the practice goal in plan.txt
#> <hash> Add plan for practice repository
```

Explanation: before staging, `git diff` shows the unstaged edits and `git diff --staged` is empty; after `git add` the roles swap, which is the clearest proof that the staging area exists.

## Exercise 3 - Commit message clinic

```bash
# a1b2c3d update
#   -> "Update province totals in county report"
#   Weakness: "update" says nothing about what changed or where.

# e4f5a6b fixed stuff
#   -> "Fix year filter in clean_survey.R"
#   Weakness: no repair named, no file, no bug described.

# 9c8d7e6 final version 2 FINAL
#   -> "Switch report layout to two columns"
#   Weakness: version-history-by-filename; "final" is meaningless
#   in a history where every commit is final.
```

Explanation: each rewrite passes the sentence test - "If applied, this commit will update province totals ...", "will fix the year filter ...", "will switch the layout ..." - which is exactly what a short imperative subject is for.

## Exercise 4 - Branch, commit, merge

```bash
git switch -c add-timeline
#> Switched to a new branch 'add-timeline'
# (older git: git checkout -b add-timeline)

echo "Timeline: finish practice by Friday" >> plan.txt
git add plan.txt
git commit -m "Add timeline to plan"

git branch
#>   add-timeline
#> * main          (or master - the asterisk marks where you are)

git switch main
#> Switched to branch 'main'

# plan.txt on main no longer shows the timeline line: the edit
# exists only on the branch, which is the whole point of branching.

git merge add-timeline
#> Updating <hash>..<hash>
#> Fast-forward
#>  plan.txt | 1 +

git branch -d add-timeline
#> Deleted branch add-timeline (was <hash>).

git log --oneline --graph
#> the same chain of commits, drawn with lines and stars
```

Explanation: the branch isolated the work, main stayed untouched until the merge, and the fast-forward merge simply moved main up to the branch's last commit.

## Exercise 5 - Build the R-flavored .gitignore

```bash
mkdir outputs
touch .Rhistory
echo "generated" > outputs/report.html

git status
#> Untracked files:
#>   .Rhistory
#>   outputs/

printf ".Rhistory\n.RData\n.Rproj.user/\noutputs/\n" > .gitignore

git status
#> Untracked files:
#>   .gitignore

git add .gitignore
git commit -m "Ignore R session state and generated outputs"

git status
#> nothing to commit, working tree clean
```

Explanation: `.RData` is actively dangerous because it stores objects under fixed names and is restored automatically at startup, so a stale workspace can silently change what your scripts compute; `.Rhistory` is session noise, `outputs/` is regenerable by code, and `.Rproj.user/` is per-machine IDE state - none belong in history.

## Exercise 6 - Secrets and safe undo

```bash
mkdir secrets_practice
cd secrets_practice
git init

echo "DEMO_TOKEN=not-a-real-token" > .Renviron
git add .Renviron
git commit -m "Add environment file"
#> the mistake is made: the token is now permanently in history

git rm --cached .Renviron
#> removes the file from tracking while keeping it on disk

printf ".Renviron\n" >> .gitignore
git add .gitignore
git commit -m "Stop tracking .Renviron and ignore it"

git log -p -- .Renviron
#> the diff of the first commit still shows DEMO_TOKEN=...:
#> removal is not erasure

# Comment for step 3: the token must be revoked and replaced
# (rotated) with the provider, because every clone of the
# repository still carries it in history.

echo "Agreed actions from Monday meeting" > notes.txt
git add notes.txt
git commit -m "Add meeting notes"

echo "Draft totals - to be corrected" >> notes.txt
git add notes.txt
git commit -m "Add draft totals"

git log --oneline
#> <hash> Add draft totals
#> <hash> Add meeting notes

git revert --no-edit <hash-of-Add-draft-totals>
#> [main <hash>] Revert "Add draft totals"

git log --oneline
#> <hash> Revert "Add draft totals"
#> <hash> Add draft totals
#> <hash> Add meeting notes

# notes.txt is back to its correct content, and history is intact.
```

Explanation: revert adds a corrective commit and rewrites nothing, so it is safe on branches others already have; `git reset --hard` would rewrite the commits they hold and `git push --force` would overwrite their work on the remote - which is why force-pushing a shared branch is never acceptable. The leaked token, meanwhile, stays in history, so rotating the credential is still required.

## Where to go next

Tick Module 33 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 34.
