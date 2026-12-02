# Hypotheses
 
Written and committed **before** any per-test analysis.
 
## Setup
 
- **Data:** exploratory set after exclusions: **3,817 tests**.
- **Metric:** click-through rate (CTR) = clicks / impressions, per variant.
- **Significance level:** α = 0.05, two-sided.
- **Multiple testing:** Benjamini-Hochberg correction (FDR 5%), because thousands of tests are run.
- **SRM check first:** for each test, a chi-square test on impressions across variants (expected: equal split). Tests with SRM at p < 0.01 are excluded.
## H1: Do variants really differ?
 
- **Question:** Do headline variants inside a test differ in CTR more often than chance would produce?
- **H0:** In every test, all variants have the same true CTR.
- **H1:** In some tests, at least one variant has a different CTR.
- **Test:** chi-square test per test (variants × clicked / not clicked).
- **Decision rule:** If H0 were true everywhere, about 5% of tests would have p < 0.05. Reject H0 if the share is clearly above 5% and some tests remain significant after BH correction.
## H2: Are editors' winners backed by evidence?
 
- **Question:** How many editor-selected winners (`winner = True`) come from tests with a statistically significant difference?
- **Metrics:**
  - share of tests with a selected winner that are significant after BH correction
  - share of selected winners that are also the variant with the highest CTR
- **Note:** the `significance` column is not a statistical measure (per archive documentation), so it is not used as evidence.
- **Decision rule:** descriptive; reported as shares with counts.
 