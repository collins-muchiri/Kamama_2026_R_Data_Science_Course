# Data

Course datasets live here. Rules for anything added to this folder:

1. **Licence-compatible sources only.** Prefer open licences (for example CC0, CC BY and Open Data Commons). A source with non-commercial or share-alike terms may be used only for clearly labelled non-commercial learning/research where all conditions are satisfied; identify it as restricted-use rather than open data. Record the exact source and licence in the dataset's own README.
2. **No copyrighted or personal data.** Never commit scraped content, restricted publications or anything containing personal identifiers.
3. **Naming convention:** `dataset-name_source_year.csv` (lowercase, hyphens, no spaces), for example `hiv-prevalence_knbs_2023.csv`.
4. **Small files only.** Keep raw files under ~25 MB; larger data should be downloaded by a script in the module, not committed.

Each dataset folder contains: the raw file, a `README.md` (source, license, column dictionary, known quirks) and, where useful, a `load_data.R` script showing the canonical way to import it.


## Additional licence controls

5. **Kaggle is not a licence.** Treat every Kaggle dataset as individually licensed. Record the uploader, canonical URL, version, access date and exact licence text. Do not commit or redistribute data with missing, unknown, "Other" or incompatible terms unless written permission establishes the required rights.
6. **Non-commercial restrictions must be honoured.** CC BY-NC sources (including the KNBS Economic Survey 2026 traffic summary extract) are not covered by this repository's MIT software licence and must not be used commercially without separate permission. Keep third-party source notices beside extracted data.
7. **Separate data from code licensing.** The repository licence does not supersede a dataset's licence. Never commit API keys, personal data, restricted source files or credentials.

8. **CC BY-NC-SA datasets require special handling.** The optional Kaggle US Weather Events dataset is non-commercial and ShareAlike. Use it only for non-commercial learning/research, cite the uploader and research paper, and do not redistribute raw files or adapted database extracts under the repository MIT licence. Re-check the current dataset page before use.
