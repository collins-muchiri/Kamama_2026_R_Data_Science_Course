# Phase 4 Quiz - Capstone (Modules 35-37)

This short quiz checks the capstone habits from Modules 35 through 37: scoping a real question, auditing your data, evaluating models honestly, and publishing work others can reproduce. Answer every question before consulting the key in `assessments/answers/quiz-phase-4-key.md`.

Time: about 10 minutes. Each question has exactly one best answer.

### Module 35

**Q1.** In the SMART framework used to scope the capstone question, what does the "M" require?

- A. That the question mentions a machine learning model
- B. That the question is modular across several scripts
- C. That the question is measurable, so an indicator available in your data can answer it
- D. That the question is mandatory for grading

**Q2.** What does running a dataset audit (`audit_dataset()`) at the start of the capstone achieve?

- A. It grades the dataset against an official standard
- B. It encrypts the data for safe publication
- C. It replaces the need for a cleaning log
- D. It documents row counts, duplicate keys, missingness, and value ranges up front, so every later number can be trusted and explained

### Module 36

**Q3.** Why must the capstone compare its model against a simple baseline?

- A. A model only demonstrates value if it beats a trivial rule, such as predicting the mean outcome or the majority class
- B. tidymodels refuses to fit models without a baseline
- C. Baselines are required by the dataset license
- D. The baseline replaces cross-validation

**Q4.** What `set.seed()` discipline does the course require in the analysis pipeline?

- A. Never call it, so results stay honest
- B. Call it inside every function body
- C. Call it once, before the first random split or resample, and record the value in the script so results can be reproduced exactly
- D. Adjust it until the results look strongest

### Module 37

**Q5.** Which item belongs at the top of the capstone repository README?

- A. The complete raw dataset
- B. A short description of the question, the data source and license, the headline finding, and how to reproduce the results
- C. The full rendered HTML report inlined as text
- D. Only a contact email address

**Q6.** Which publishing option best matches the guidance for the finished capstone?

- A. Emailing a zip archive of the project folder
- B. Keeping the project in a private folder with no README
- C. Publishing a public GitHub repository with a clear README, an organized folder structure, and the rendered report
- D. Publishing only the raw data, with no code
