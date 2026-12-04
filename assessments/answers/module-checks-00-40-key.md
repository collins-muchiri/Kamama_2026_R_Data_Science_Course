# Expected Responses: Module Knowledge Checks 00-40

This is a marking guide, not a script of exact answers. Accept alternative explanations when they are technically sound and appropriately qualified.

## Module 00
- R is the language, RStudio is an IDE, Git versions changes.
- The script should execute and print a version plus message.
- Incorrect project root, missing files or package/path errors indicate setup problems.

## Module 01
- Console executes commands, editor stores scripts, environment shows objects, working directory resolves relative paths.
- Help pages describe arguments and return values.
- Scripts preserve a rerunnable record and can be reviewed and versioned.

## Module 02
- Atomic vector types have distinct storage and coercion behaviour; factors encode categorical levels.
- Combining character and numeric values typically coerces to character.
- Inspect `str()`, `typeof()`, `class()` and value distributions.

## Module 03
- Named access uses names; positional access uses index.
- Vectorized arithmetic operates over compatible vectors.
- Recycling and NA propagation must be checked explicitly.

## Module 04
- Normalize whitespace and case before matching where substantively justified.
- Regex identifies patterns but should be tested on valid and invalid examples.
- Document locale, encoding and transformations to avoid changing meaning.

## Module 05
- Factor levels should be explicit and ordered only where the concept is ordinal.
- `droplevels()` removes unused levels after filtering.
- Level order changes plotting and reference-category interpretation.

## Module 06
- Parse with explicit format where possible; standardize to Date/POSIXct.
- Date subtraction returns a time difference.
- Time zones and day/month order can shift dates or elapsed time.

## Module 07
- Conditional categories require mutually exclusive, complete conditions.
- Vectorized conditions should handle NA explicitly.
- Scalar `if` expects a single non-missing condition; `ifelse` is vectorized and can coerce output types.

## Module 08
- A loop or map should return one documented result per group.
- Compare output equality before comparing speed.
- Loops are often clearer for sequential state or side effects.

## Module 09
- Validate type, length, range and missingness; return a documented result.
- Test normal, boundary and invalid cases.
- Hidden globals make behaviour dependent on session state.

## Module 10
- Identify the failing call and relevant stack frame.
- Assertions or explicit stops protect assumptions.
- Syntax prevents parsing, runtime prevents execution, analytical errors may still execute and produce wrong conclusions.

## Module 11
- Relative project paths work after a clean clone.
- Read through a path helper or an explicit project-root convention.
- Absolute paths encode a particular machine's folder structure.

## Module 12
- Specify types and missing-value encodings, then audit the imported data.
- Record shape, types, duplicates, ranges and missingness.
- Identifiers and dates are often incorrectly inferred as numeric or character.

## Module 13
- CSV is interoperable text; RDS preserves R object structure and attributes.
- Re-import and compare row count, names, values and types as relevant.
- CSV does not preserve R classes, factor levels or date-time metadata automatically.

## Module 14
- Identify anomalies before changing records.
- Log counts and rules before/after.
- Missing, unknown, not applicable and zero are different states.

## Module 15
- Pivoting changes representation but should preserve intended observations.
- Check key uniqueness, expected join type and row counts.
- Many-to-many joins can duplicate rows and inflate totals or standard errors.

## Module 16
- A sound EDA checks distribution, missingness, outliers and relationships.
- Investigate source/context before removing outliers.
- A descriptive association is not an explanation or causal effect.

## Module 17
- Chart choice follows the analytical question and variable types.
- Labels, units and source are required for interpretation.
- Truncated axes and misleading aggregation distort comparisons.

## Module 18
- Facets/scales/themes should improve comparison without hiding values.
- Pair color with labels, shape or pattern.
- A text alternative should state the main trend/comparison and uncertainty.

## Module 19
- Mean is sensitive to extremes; median and quantiles are more robust.
- Use robust summaries for skew or outliers.
- Mean alone may conceal distributional differences.

## Module 20
- Pearson measures linear association; Spearman measures monotonic rank association.
- Interpret strength and direction in context.
- Confounding, reverse causation and selection can explain association.

## Module 21
- Coefficients are conditional associations in the chosen model and units.
- Check linearity, residual behaviour, collinearity and influence.
- Significance does not establish practical importance or causality.

## Module 22
- Reproducibility needs code, data provenance, dependencies and recorded random seeds.
- A clean-session rebuild must regenerate outputs.
- Parsing verifies syntax only; execution tests behaviour.

## Module 23
- A recipe defines preprocessing, a spec defines model, workflow combines them, resampling estimates performance.
- Split before estimating preprocessing parameters.
- Fold-local preprocessing prevents information from validation folds leaking into training.

## Module 24
- Confusion matrix gives class-specific counts.
- Choose precision/recall/threshold according to error consequences; ROC-AUC alone is not enough.
- Imbalance can make accuracy misleading.

## Module 25
- Scaling matters when distance depends on magnitude.
- Compare stability across seeds/samples or plausible parameters.
- Clusters depend on representation, metric and algorithm.

## Module 26
- Preserve time order in evaluation.
- Compare with naive or seasonal-naive baselines.
- Random splitting can let future observations inform past predictions.

## Module 27
- Use resampling and a baseline to compare models.
- Report mean and variability across folds or repeats.
- Leakage contaminates evaluation; the final test set should remain untouched until final assessment.

## Module 28
- Global explanation describes overall model behaviour; local explanation concerns an individual prediction.
- Compare explanation results with model behaviour and domain knowledge.
- Correlated features and approximation choices can destabilize explanations.

## Module 29
- Map functions preserve a predictable result per input.
- Use safe/error-handling patterns with explicit result status.
- Silent error suppression hides failed data and corrupts reports.

## Module 30
- Parameterized reports should render with changed inputs.
- Check generated artifacts from a clean render.
- Stale cache can retain old data or figures.

## Module 31
- API pagination retrieves all required pages and records metadata.
- Cache and source date support reproducibility.
- Respect rate limits, validate schema, store credentials outside source control.

## Module 32
- SQL joins/filters/aggregations should agree with a comparable R result.
- Validate schema and keys before joining.
- Credentials and personal data must not enter a public repository.

## Module 33
- A branch isolates work; a PR enables review; a merge integrates the change.
- Resolve conflicts by understanding both intended changes and then test.
- Version control records changes, not correctness.

## Module 34
- A report or Shiny app must render/run from a documented environment.
- State hosting, dependency and data needs.
- Validate input and provide a safe, understandable failure state.

## Module 35
- SMART question has scope, population, outcome, time and decision relevance.
- Licence, provenance, quality, access and feasibility determine suitability.
- Ethical review includes privacy, consent, bias and potential harm.

## Module 36
- Analysis must match the tier and question.
- Compare baseline, validate assumptions and report uncertainty.
- Each conclusion must trace to a data transformation or computation.

## Module 37
- README records reproducible project context and results.
- Clean rerun regenerates all reported artifacts.
- Peer-review response documents decision, evidence and change.

## Module 38
- Sampling means approach a limiting distribution under stated conditions.
- Choose tests based on design, variable type and assumptions; report effect size and interval.
- A p-value is the probability of results at least as extreme under the null model, not the posterior probability that the null is true.

## Module 39
- State estimand, treatment, comparator, outcome and population.
- A DAG makes assumed causal structure explicit.
- Randomization balances measured/unmeasured factors in expectation; DiD requires assumptions including parallel trends.

## Module 40
- Posterior is proportional to prior times likelihood.
- Credible intervals assign posterior probability to an interval conditional on the model; confidence intervals have repeated-sampling coverage interpretation.
- Check prior sensitivity and whether simulated data from the posterior predictive distribution resemble relevant observed patterns.
