# Upworthy Headline Experiments
 
**Do A/B test winners really win?** A re-analysis of 3,731 headline A/B tests run by Upworthy in 2013–2015: how often headline variants really differed in click-through rate (CTR), and how often the winners chosen by editors were backed by statistical evidence.
 
**Tools:** PostgreSQL (data understanding, cleaning, test-level tables) · Python (pandas, SciPy, statsmodels) · Tableau Public
 
**[View the interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/marta.narozhnyak/viz/upworthy-headline-experiments/Dashboard2)**
 
<img width="950" height="855" alt="upworthy-headline-experiments" src="https://github.com/user-attachments/assets/7dce5614-5029-4925-966c-df5c42a58cef" />
 
## Key findings
 
- **Headlines often matter, but not in most tests.** 44.3% of tests show a CTR difference at p < 0.05, about 9× more than the ~5% expected by chance. After Benjamini-Hochberg correction, **1,264 tests (33.9%)** remain significant. In about two thirds of tests, there is no evidence that any headline performed better.
- **Most editor-picked winners are not backed by evidence.** Of 872 tests with a selected winner, only **226 (25.9%)** were significant after correction.
- **Editors usually picked the leader, even when the lead could be chance.** The winner had the highest CTR in **72.5%** of tests (632). In 440 of these, the difference was not significant. Only **192 winners (22%)** were both the top variant and significant.
- Tests with a selected winner were significant *less* often than tests overall (25.9% vs 33.9%), so declaring a winner was not driven by stronger evidence.
## Dataset
 
[The Upworthy Research Archive](https://osf.io/jd64p/): randomized headline tests run by Upworthy from January 2013 to April 2015.
 
- **Exploratory set** used here: 22,666 packages (variants) from 4,873 tests.
- One row = one **package** (variant): a headline + image version of a story, randomly shown to visitors as part of a test.
Citation: Matias, J. N., Munger, K., Aubin Le Quere, M., & Ebersole, C. (2021). *The Upworthy Research Archive, a time series of 32,487 experiments in U.S. media.* Scientific Data, 8, 195. [doi:10.1038/s41597-021-00934-7](https://doi.org/10.1038/s41597-021-00934-7)
 
License: data published under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Raw data files are not included in this repository; see [How to reproduce](#how-to-reproduce).
 
## Approach
 
1. **Data understanding (SQL):** completeness, value ranges, variants per test, traffic and CTR per variant, what changes between variants. See `sql/02_data_understanding.sql`.
2. **Cleaning and test-level table (SQL):** typed variants table, data-quality checks, flags, and one row per test with test type and exclusion flags. See `sql/03_quality_checks.sql`, `sql/04_test_level_tables.sql`.
3. **Hypotheses written before analysis:** see [`hypotheses.md`](hypotheses.md).
4. **A/B tests (Python):** for every test, an SRM check on impressions and a chi-square test on clicks across all variants, then Benjamini-Hochberg correction across tests. See `notebooks/01_ab_analysis.ipynb`.
5. **Dashboard (Tableau):** p-value distribution (H1) and editors' winners vs. evidence (H2).
## Exclusions
 
| Step | Tests remaining | Removed |
| --- | --- | --- |
| All tests | 4,873 | – |
| Randomization-problem window (Jun 25, 2013 – Jan 10, 2014) | 3,823 | 1,050 |
| Tiny variant (< 100 impressions) | 3,822 | 1 |
| Unclassified (all image ids empty) | 3,817 | 5 |
| Sample ratio mismatch (SRM, p < 0.01) | **3,731** | 86 |
 
Other data-quality checks: no missing test ids, no zero-impression variants, no rows with clicks > impressions. 476 groups of identical-looking variants (2,017 variants in 463 tests) were kept, because each was randomized separately.
 
## Data dictionary
 
Raw data is loaded into PostgreSQL as text (`upworthy.raw_packages_explore`) and cast to the types below during cleaning. Meanings follow the [archive documentation](https://upworthy.natematias.com/about-the-archive).
 
| Column | Type after cleaning | Meaning | Note |
| --- | --- | --- | --- |
| `row_idx` | integer | Unnamed index column in the source file | Used as `variant_id` |
| `clickability_test_id` | text | Test ID. Viewers were randomly assigned to packages sharing the same test ID | 4,873 tests; 0 empty |
| `created_at` | timestamp | When the package was created (timezone unknown) | 2013-01-26 to 2015-04-29; 0 empty |
| `updated_at` | timestamp | Last time the package was updated in Upworthy's system | Not used |
| `test_week` | integer | Week the package was created (YYYYWW, weeks start on Sunday), built by the archive creators for stratified sampling | Not used |
| `headline` | text | The headline being tested | 0 empty |
| `excerpt` | text | The article excerpt | 2,417 empty (10.7%) |
| `lede` | text | The story's opening sentence or paragraph | Not used |
| `slug` | text | Internal name used in the web address | Not used |
| `eyecatcher_id` | text | Image ID. Image files are not available; packages with the same image share an ID | 22 empty (0.1%), all in 5 tests |
| `share_text` | text | Summary shown when shared on social media; not shown in tests | 85.8% empty; not used |
| `square` | text | Part of the social media sharing suggestion; not shown in tests | 67.2% empty; not used |
| `impressions` | integer | Number of viewers assigned to the package | Median 3,122 per variant |
| `clicks` | integer | Number of viewers who clicked the package | Median 42 per variant |
| `significance` | numeric | Score shown to editors. **Not** a statistical significance estimate; how it was calculated is unknown | Not used as evidence |
| `first_place` | boolean | Shown to editors with `significance` to help choose a package | 4,823 variants True |
| `winner` | boolean | Whether editors selected the package for use on the site after the test | 1,152 variants True |
 
## Limitations
 
- Impressions are viewer assignments, not necessarily unique people.
- The `significance` column could not be interpreted, so editors' decisions are compared only with p-values computed here.
- Only the exploratory set was analyzed; the confirmatory set was not used.
- Data is from 2013–2015; results describe Upworthy's testing practice at that time.
## Repository structure
 
```
├── README.md
├── hypotheses.md                  # hypotheses, committed before analysis
├── sql/
│   ├── 01_load.sql                # create raw table, import, post-load validation
│   ├── 02_data_understanding.sql  # data understanding
│   ├── 03_quality_checks.sql      # cleaned variants table, quality checks, flags
│   └── 04_test_level_tables.sql   # tests table, exclusion log
├── notebooks/
│   └── 01_ab_analysis.ipynb       # SRM check, chi-square tests, BH correction, H1/H2
├── outputs/
│   └── test_results.csv           # per-test results used in Tableau
└── images/
    └── dashboard.png
```
 
## How to reproduce
 
1. Download `upworthy-archive-exploratory-packages-03.12.2020.csv` from [OSF](https://osf.io/jd64p/) into `data/exploratory/` (add `.csv` to the file name if missing).
2. Create a PostgreSQL database `upworthy`, run the `CREATE SCHEMA` / `CREATE TABLE` statements in `sql/01_load.sql`, and import the CSV into `upworthy.raw_packages_explore` (settings are documented in the file).
3. Run `sql/02` to `sql/04` in order.
4. Run `notebooks/01_ab_analysis.ipynb` (set your own database login in the first cell).
 
