# Module Template A-I - the standard every module follows

**Version:** 2.0 (2026 curriculum upgrade)  
**Scope:** every directory in `modules/`, existing and future.

---

## Why a template

A learner who finishes Module 02 knows exactly how Module 20 will feel: same fixed sections in the same order, with the same promise - concepts before code, every output verifiable, every exercise answered. The template is the course's contract with the learner. Maintainers add modules by filling this contract, not by inventing a new one.

## Eight core sections plus one recommended companion

| Section | Where it lives | Required content | Verified by |
|---|---|---|---|
| **A. Module guide** | top of `README.md` | Estimated time; Prerequisites; Track (Required / Optional / Advanced); Learning objectives (numbered, measurable); one-paragraph orientation linking to the previous module | lesson audit |
| **B. Concepts first** | `README.md` numbered sections | Concept explanations **before** any code; definitions of every term at first use; why the skill matters in real analysis | lesson audit |
| **C. Annotated implementation** | `README.md` code blocks + companion `NN_name.R` | Every concept realized in runnable code; expected outputs in comments; data either committed under `data/` or defined inline; script runs top-to-bottom in a fresh session | `scripts/parse_check.R` + peer review |
| **D. Guided exercises** | `exercises/README.md`, part 1 | 3-5 tasks that mirror the lesson, each with a hint and a stated expected shape of the answer | exercises audit |
| **E. Independent exercises** | `exercises/README.md`, part 2 | 2-4 open tasks on a new angle of the same skill; explicitly marked as unguided | exercises audit |
| **F. Knowledge check** | end of `README.md` ("Check yourself") | 5-10 questions mixed recall + reasoning, with the answer key **separated** (in the module's `solutions/` or `assessments/answers/`) | quiz audit |
| **G. Independent answers file** | `solutions/README.md` | Worked answers to D, E, and F; each answer explains *why*, not just *what*; opens with a "try first" warning | solutions audit |
| **H. Further reading** | end of `README.md` | 2-4 external references (free, stable links) + the Next-module bridge | lesson audit |
| **I. Free video + practical transfer** | module `README.md` link to `resources/youtube-practice-pathway.md` | one topic-matched free YouTube walkthrough and one practical task with a concrete learner artifact; video is optional and the repository lesson remains authoritative | link + task audit |

## Decision-first note companion

Every module is now linked to a one-page note in [`docs/DECISION_FIRST_NOTES.md`](DECISION_FIRST_NOTES.md). That note begins with a practical artefact and the sentence `After this note, you can ...`, explains the decision in plain language, names one common wrong intuition and places optional formalism in a collapsible lane. The module README remains the authoritative full lesson, with runnable code, exercises and solutions.

After each cohort, capture de-identified learner questions. When two or more distinct learners in one cohort ask the same conceptual question, add the clarification and a worked example to the next note revision. Do not invent questions when no feedback record exists.

## Fixed learner sequence (unchanged from v1)

1. Read the lesson (A, B).  
2. Run the companion script (C).  
3. Do guided exercises with hints (D).  
4. Do independent exercises without hints (E).  
5. Take the knowledge check before looking at answers (F).  
6. Compare everything against the solutions file (G).  
7. Follow further reading if useful (H).
8. Optionally watch the linked free video and complete its practical transfer task (I); save your code and output as evidence.
9. Tick the module in `PROGRESS.md`.

## Writing rules

- Every code block states expected output as a comment (`#> ...`) or is visibly computed in the narrative.
- Kenya/East-African context first (counties, KES, survey, health, climate); global datasets only when they serve the lesson.
- No invented statistics: if a number is not computed by the code shown, it is not stated.
- Accessibility: short sentences, glossary links on first use of technical terms (see `docs/GLOSSARY.md`), figures described in words, no meaning carried by color alone.
- Difficulty tiers: sections tagged `[Required]`, `[Optional]`, `[Advanced]` inline so fast/deep tracks can navigate.

## Retrofit status (2026 upgrade)

The I companion is now available for every module 00-40 through
`resources/youtube-practice-pathway.md`; each module README links to its own
video/task section. Maintain links as supplementary learning resources,
verify availability periodically, and never make a paid subscription a
prerequisite.

All 38 original modules satisfy A-E, G, and the Next-module part of H (verified in `docs/REPOSITORY_AUDIT.md`, section 4). The upgrade adds:

1. **F retrofit:** modules 38-40 ship knowledge checks from birth; existing modules keep their phase-quiz hook until the per-module check retrofit wave lands (tracked in `docs/IMPLEMENTATION_STATUS.md`).
2. **H retrofit:** a further-reading line is added to module lessons during the documentation wave, starting with the Stage 4-5 modules where external references add the most value.
3. The compliance matrix below records the standard; `scripts/parse_check.R` enforces the mechanical parts (file presence, script parseability).

## Compliance matrix (mechanical checks)

| Check | Rule |
|---|---|
| Directory naming | `NN_topic_snake_case` |
| Files | `README.md` + companion `.R` + `exercises/README.md` + `solutions/README.md` |
| Header block | Estimated time, Prerequisites, Track, Learning Objectives |
| Script hygiene | parses cleanly; no absolute paths; no `install.packages()` uncommented; seeded randomness where random |
| Data hygiene | data referenced exists under `data/` or is defined inline; loader uses `here()`-style relative paths |

Maintainers run `Rscript scripts/parse_check.R` before every content PR; the GitHub Action `.github/workflows/course-checks.yml` runs the same checks on push.
