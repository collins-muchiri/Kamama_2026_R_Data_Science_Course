# Module 33 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

This module lives in the terminal rather than in R: open the RStudio Terminal pane (or Git Bash on Windows), create scratch folders outside the course project, and run each command there. Never practice on a repository that other people depend on.

## Exercise 1 - First contact: init and commit (Easy)

1. Create a scratch folder and move into it: `mkdir git_practice`, then `cd git_practice`.
2. Run `git init`, then `git status`. Note the words git uses about having no commits yet.
3. Create a one-line file with `echo "My practice repository plan" > plan.txt`, then run `git status` again. What changed?
4. Stage the file with `git add plan.txt` and run `git status` a third time. Where does the file now sit - working directory, staging area, or repository?
5. Record it: `git commit -m "Add plan for practice repository"`, then show history with `git log --oneline`.

## Exercise 2 - The daily loop (Easy)

1. Add a second line to plan.txt with `echo "Practice the loop daily" >> plan.txt` (the double arrow appends).
2. Run `git diff` and read the patch: which line carries the `+`?
3. Run `git add plan.txt`, then run `git diff` and `git diff --staged`. Explain in a comment why the two commands now show different things.
4. Commit with `git commit -m "Explain the practice goal in plan.txt"` and view `git log --oneline`.

## Exercise 3 - Commit message clinic (Medium)

A colleague's log reads:

```bash
a1b2c3d update
e4f5a6b fixed stuff
9c8d7e6 final version 2 FINAL
```

1. Rewrite each subject as a short imperative line that would still make sense in six months. Invent plausible content for what each commit did - this is a writing drill, not a git command.
2. In a comment per message, name the specific weakness: vagueness, missing verb, or version-history-by-file-name.
3. Test your subjects against the lesson's sentence test: "If applied, this commit will ...". Fix any that fail.

## Exercise 4 - Branch, commit, merge (Medium)

1. From the practice repository, create and switch to a branch: `git switch -c add-timeline` (on older git: `git checkout -b add-timeline`).
2. Append a line with `echo "Timeline: finish practice by Friday" >> plan.txt` and commit it as "Add timeline to plan".
3. List your branches with `git branch`, then switch back to the default one (`git switch main` or `git switch master`, whichever your setup shows).
4. Look at plan.txt on the default branch. Why is the timeline line missing?
5. Merge with `git merge add-timeline`, confirm the line is back, delete the branch label with `git branch -d add-timeline`, and view the history with `git log --oneline --graph`.

## Exercise 5 - Build the R-flavored .gitignore (Medium)

1. In the practice repository, create the noise git should ignore: `mkdir outputs`, `touch .Rhistory`, and `echo "generated" > outputs/report.html`.
2. Run `git status` and note how much untracked clutter appears.
3. Create a `.gitignore` file containing `.Rhistory`, `.RData`, `.Rproj.user/`, and `outputs/`.
4. Run `git status` again: only `.gitignore` itself should remain visible. Stage and commit it as "Ignore R session state and generated outputs".
5. In a comment, answer: why is committing `.RData` actively dangerous, not just untidy?

## Exercise 6 - Secrets and safe undo (Hard)

1. Make a fresh scratch folder and repository (`mkdir secrets_practice`, `cd secrets_practice`, `git init`). Create a fake credential file with `echo "DEMO_TOKEN=not-a-real-token" > .Renviron`, then commit it as "Add environment file" - deliberately reproducing a classic mistake.
2. Fix forward without deleting your local copy: `git rm --cached .Renviron`, append `.Renviron` to `.gitignore`, and commit as "Stop tracking .Renviron and ignore it".
3. Run `git log -p -- .Renviron` and find the token in the first commit's diff. In a comment, state what you must do besides removing the file, and why.
4. In the same repository, create `notes.txt`, commit it as "Add meeting notes", then append a line with `echo "Draft totals - to be corrected" >> notes.txt` and commit it as "Add draft totals". Undo the second commit with `git revert --no-edit <hash>` (copy the hash from `git log --oneline`), confirm notes.txt is back to its correct content, and confirm `git log --oneline` shows the revert as a new commit.
5. In comments, answer: why is revert the right tool here, while `git reset --hard` plus `git push --force` would be unacceptable on a branch shared with others?
