# Docker and Dev Container setup

This repository provides a containerized R runtime for learners who prefer an isolated environment. It uses R 4.3.3 (the repository requires R >= 4.3.0) and installs the teaching package names listed in `DESCRIPTION`.

> **Versioning note:** the Dockerfile pins the R runtime, but CRAN package versions are resolved when the image is built. This is not equivalent to a committed `renv.lock`. Use `renv::snapshot()` inside an individual portfolio or capstone project when exact package versions need to be recorded.

## Build the image

From the repository root:

```bash
docker build -t kamama-r-course:4.3.3 .
```

## Run an interactive R session

macOS/Linux:

```bash
docker run --rm -it -v "$PWD:/workspace" -w /workspace kamama-r-course:4.3.3 R
```

Windows PowerShell:

```powershell
docker run --rm -it -v "${PWD}:/workspace" -w /workspace kamama-r-course:4.3.3 R
```

## Run repository checks in the container

```bash
docker run --rm -v "$PWD:/workspace" -w /workspace kamama-r-course:4.3.3 Rscript scripts/parse_check.R
```

The same static gate runs in GitHub Actions. The CI workflow parses R source files and tests the assessment harness; it intentionally does not execute learner analyses or download external datasets.

## VS Code Dev Containers

1. Install Docker Desktop or Docker Engine and the VS Code Dev Containers extension.
2. Open this repository in VS Code.
3. Run **Dev Containers: Reopen in Container** from the command palette.
4. The container build installs the declared teaching packages and runs `scripts/parse_check.R` after creation.

The dev-container configuration is in `.devcontainer/devcontainer.json`.


## Build-context data protection

The repository includes a `.dockerignore` file. It excludes Git history, local raw/download/cache folders, private or restricted extracts, generated outputs, and local R session state from the Docker build context. Keep any credentials and beneficiary-level data outside the repository as well.
