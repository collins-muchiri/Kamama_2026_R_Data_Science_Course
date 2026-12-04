# Shared Portfolio Evidence Standard

This standard makes project evidence comparable across the Academy, AI/ML and R Data Science courses. Individual project rubrics may add subject-specific criteria; they should not weaken these minimum requirements.

## 1. Problem definition
- State the intended user, decision or research purpose.
- Define the question, population, unit of analysis, target and time window where relevant.
- Distinguish descriptive, predictive and causal claims.
- State out-of-scope uses.

## 2. Data and model provenance
- Identify the original data source, access route, retrieval date and licence/terms.
- Include a data dictionary and explain exclusions, missingness and transformations.
- Record synthetic data as synthetic.
- Identify model/software/library versions and applicable licences.
- Never include personal, health, beneficiary or restricted data in a public repository.

## 3. Method and technical implementation
- Explain the method and why it answers the stated question.
- Identify assumptions, baseline and validation strategy.
- Demonstrate appropriate testing and error handling.
- Record seeds and dependency requirements.
- Prevent leakage between training, validation and test data.
- For AI systems, document model limits, subgroup performance, safety risks and human oversight.

## 4. Reproducibility
A reviewer unfamiliar with the project should be able to:
- Clone the repository.
- Follow the setup instructions.
- Retrieve or construct permitted data.
- Run the documented scripts/notebooks in the stated order.
- Recreate the reported tables, metrics and figures.
- Identify expected runtime, memory, hardware and network needs.

If a step cannot be reproduced without credentials, paid services, large models or external approvals, document the limitation and provide a deterministic fixture or offline demonstration.

## 5. Results and interpretation
- Report appropriate metrics and uncertainty.
- Compare with a baseline.
- Explain what the results mean in plain language.
- Distinguish measured findings from assumptions and hypotheses.
- Include failure cases, limitations and potential harms.
- Do not claim causal impact from a predictive or descriptive analysis.

## 6. Communication and review
The project README should include:
- Problem and objectives.
- Data provenance and licence.
- Setup and reproduction commands.
- Methods and validation.
- Results and interpretation.
- Limitations, ethics and intended-use boundaries.
- A list of artefacts and how to inspect them.

Include a short reflection describing what changed after assessment or peer review.

## 7. Common marking dimensions

| Dimension | Suggested weight |
|---|---:|
| Problem framing and method choice | 15% |
| Data/model governance and quality | 15% |
| Technical correctness and tests | 20% |
| Evaluation and analytical reasoning | 20% |
| Reproducibility and engineering | 15% |
| Communication, ethics and limitations | 15% |

Course-specific rubrics take precedence where they are more demanding. A high technical score does not compensate for unlawful data use, leakage, unsupported conclusions or hidden limitations.
