# Learning Experience Standard

**Applies to:** Kamama 2026 R Data Science Course  
**Purpose:** Keep the nine-stage course coherent, supportive and assessable for independent learners and instructors.

## Required module sequence

1. Orient the learner with estimated time, prerequisites, track and expected artifact.
2. State measurable learning objectives.
3. Explain the concept and assumptions in plain language.
4. Demonstrate a worked example and show expected output.
5. Provide guided and independent exercises.
6. Give a knowledge check with a separate answer guide.
7. Provide a reproducible practical activity or project.
8. Ask learners to interpret results and state limitations.
9. Record progress and retain a portfolio artifact.

## Assessment requirements

Every module should map to at least one observable outcome and an assessment artifact. Use knowledge checks for concept understanding, code exercises for technical execution, projects for integrated performance, and capstones for independent application.

The common rubric should distinguish:
- Correctness and method choice.
- Code quality.
- Reproducibility.
- Interpretation and communication.

Solutions are for feedback after a genuine first attempt. Automated checks may verify syntax, output and required files; human review is still needed for statistical reasoning, visualization quality, ethics and argumentation.

## Technical validation

- Static: file structure, Markdown references and module template.
- Parsing: all R files parse under the supported R version.
- Harness: automated tests validate the assessment checker only.
- Execution: a selected set of local, deterministic module/lab scripts must run against fixtures.
- Portfolio: capstone scripts and reports require a clean-session review.

A parse-only CI pass must never be described as full course execution.

## Accessibility and inclusive delivery

Use semantic headings, meaningful links, text descriptions for charts, accessible palettes, keyboard-accessible web content and plain-text alternatives to interactive tutorials. Document internet, hardware and package requirements. Preserve the local/offline path for all required outcomes. Keep videos supplemental rather than required assessment evidence.

## Learner support

Provide a reproducible-question template, peer-review prompts and clear support boundaries. Never ask learners to publish real participant data, credentials or restricted datasets.

## Release gate

A release requires green static/harness checks, complete module assessment mapping, current resource links, an updated learner path and documented manual validation debt.
