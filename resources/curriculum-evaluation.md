> Historical review of the pre-v2.0 course. It predates Modules 38-40 and the current 32-week Standard pacing. Use `README.md`, `SYLLABUS.md`, and `docs/LEARNING_PATH.md` for current course structure.

# Curriculum Evaluation: Kamama 2026 R Data Science Course

**Evaluation date:** December 2026
**Evaluator role:** independent curriculum review for educational stakeholders (instructors, programme coordinators, funding partners)
**Overall rating: 8.5 / 10**

---

## Overall assessment

The Kamama 2026 R Data Science Course is a well-conceived, unusually complete self-contained curriculum that takes a learner from zero R proficiency to a portfolio-grade capstone in 12-16 weeks. Its most distinctive quality is structural coherence: thirty-eight numbered modules are organised into four phases with explicit prerequisites, estimated hours, and required-versus-optional markings, and every structural claim in the README is verifiable in the repository itself - the labs, quizzes, solutions, rubrics and datasets all exist where the syllabus says they do. This verifiability, rare in volunteer-built courses, earns a high confidence rating.

The course practises what it teaches. Data policy is written down and enforced (open licences only, documented sources, no committed large files), the capstone is assessed against a published rubric with honest-evaluation requirements, and the newer portfolio projects model exactly the reproducibility discipline the modules preach: relative paths, sanity gates, cached fetches and stated limitations. The Kenya-contextualised datasets give the material local relevance without compromising openness.

The 8.5 rating reflects an excellent core with identifiable, fixable gaps. The principal weaknesses are not in content but in feedback mechanics and breadth: the course is static by construction, offers no automated checking of learner code, stops short of modern statistical depth (causal inference, experimental design, Bayesian methods), and assumes a single uniform learner profile. None of these undermines the core learning path; all of them bound how far a self-directed learner can go without external support. The recommendations below are sequenced so that the highest-impact, lowest-effort improvements come first.

## Content quality analysis

**Curriculum architecture (strong).** The 00-37 module sequence is logically ordered: foundations (syntax, vectors, functions, debugging) precede wrangling and EDA, which precede tidymodels, automation and production skills. Module 35's SMART-scoping framework feeds directly into the capstone weeks, so assessment design and content design are aligned. Progress tracking via PROGRESS.md and four phase milestones gives learners observable checkpoints.

**Practice and assessment (strong, with one gap).** Nine labs with starter code, exercises-with-solutions in every module, quizzes, coding challenges and a graded capstone form a coherent assessment spine. The gap is mechanical: because everything is static Markdown, the learner receives no automated feedback. Quiz answers must be compared by eye; lab code cannot be checked against expected output without an instructor. Self-directed learners - the stated audience - therefore bear the full burden of self-assessment.

**Data and tooling (exemplary).** The `data/README.md` source policy (open licences, naming convention, size limits, per-dataset documentation) is better than what many university courses publish. Datasets are real and openly licensed (gapminder; the Kenya-contextualised binti-rising set). The toolchain is deliberately minimal - R, RStudio, Git - which maximises accessibility and durability, at the modest cost of skipping interactive-web formats.

**Portfolio orientation (exemplary).** Mini-projects per phase, a rubric-graded capstone, and two interview-grade portfolio projects (urban traffic analysis; climate impact assessment with SPI drought indexing) mean a completing learner leaves with artefacts, not just knowledge. The portfolio projects additionally demonstrate the honesty standards - stated limitations, computed-not-asserted findings - that the rubric demands.

**Scope boundaries (adequate).** Statistics stop at regression, classification, clustering and model evaluation/interpretability. There is no experimental design, causal inference or Bayesian content, and deployment coverage (module 34) is introductory. This is a defensible scope for 12-16 weeks, but it means graduates are not yet equipped for A/B-testing or quasi-experimental work common in industry roles.

## Strengths

1. **Complete, verifiable structure.** 38 modules across four phases; every README claim (labs, quizzes, solutions, rubrics, datasets) checks out against the repository contents.
2. **Practice-first pedagogy.** Nine starter-code labs, per-module exercises with solutions, and a capstone assessed against a published rubric keep the learner producing artefacts continuously.
3. **Data discipline.** A written, enforced open-data policy with documented sources and licences; real datasets, including locally relevant Kenyan data.
4. **Portfolio-grade outputs.** Three mini-projects, a rubric-graded capstone and two standalone portfolio projects give graduates interview-ready evidence of skill.
5. **Zero-cost accessibility.** MIT-licensed, tool-minimal (R + RStudio + Git), no paid platforms; plain Markdown keeps the material durable, diff-able and easy to fork.

## Weaknesses

1. **No automated feedback loop.** Static materials cannot validate learner code or quiz answers; self-directed learners get no hints, syntax-error detection or correctness checks.
2. **Statistical depth ceiling.** No experimental design, causal inference or Bayesian content; model coverage ends at classical supervised learning plus interpretation.
3. **Single learner path.** One linear sequence at a fixed 8-10 hours/week pace; experienced learners have no fast track and struggling learners no remedial branches.
4. **Thin collaboration layer.** No peer-review workflow, discussion-channel conventions or contribution guide for course iteration; the course is effectively solitary.
5. **Interaction limited to reading and running.** No interactive visualisation or tutorial formats (learnr/Shiny) beyond an introductory deployment module; engagement mechanics rely entirely on learner discipline.

## Suggestions for enhancement

1. **Add an automated feedback layer (highest impact, lowest effort).** Introduce learnr tutorials - or a lightweight R checking harness - for the highest-traffic modules (00, 12-18, 23), with multi-level hints, syntax-error notification and expected-output checks. This directly converts weakness 1 into strength and is additive: existing Markdown content is unchanged.
2. **Extend the statistics spine.** Add one module each on experimental design and causal inference basics (confounding, DAGs, difference-in-differences intuition), plus an optional Bayesian primer; position them as Phase 3 extensions so the core path is untouched.
3. **Differentiate the path.** Publish a fast track (required-only modules for experienced learners) and define remedial pointers (specific module sections) at each milestone; enforce the Required/Optional/Advanced tags consistently across all modules.
4. **Build the collaboration layer.** Add a peer-review rubric for lab and capstone milestones, a GitHub Discussions convention for Q&A, and a CONTRIBUTING.md so the course can accept community fixes.
5. **Institute an annual evaluation cycle.** Track milestone completion and capstone outcomes, review package-version currency each January, and refresh datasets on a documented schedule so the curriculum stays current without ad-hoc edits.

---

*This evaluation is grounded in direct inspection of the repository at commit range `11bf3345`..`d80ed453` (December 2026): all module, lab, assessment, data and project directories were examined, and every claim above cites observable repository content.*
