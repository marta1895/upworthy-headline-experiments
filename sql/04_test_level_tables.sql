-- Tests table: one row per test, with test type and exclusion flags
DROP TABLE IF EXISTS upworthy.tests;

CREATE TABLE upworthy.tests AS
WITH cte AS (
	SELECT
		clickability_test_id,
		MIN(created_at)                    AS test_start,
		COUNT(*)                           AS n_variants,
		SUM(impressions)                   AS total_impressions,
		SUM(clicks)                        AS total_clicks,
		COUNT(DISTINCT eyecatcher_id)      AS distinct_images,
		COUNT(DISTINCT headline)           AS distinct_headlines,
		COUNT(DISTINCT excerpt)            AS distinct_excerpt,
		BOOL_OR(DATE(created_at) BETWEEN '2013-06-25' AND '2014-01-10') AS flag_randomization_window,
		BOOL_OR(impressions < 100)         AS flag_tiny_variant
	FROM upworthy.variants
	GROUP BY clickability_test_id
)
SELECT
	clickability_test_id,
	test_start,
	n_variants,
	total_impressions,
	total_clicks,
	CASE
		WHEN distinct_headlines >= 2 AND distinct_images = 1 AND distinct_excerpt = 1 THEN 'headline_only'
		WHEN distinct_headlines >= 2 AND distinct_images = 1 AND distinct_excerpt > 1 THEN 'headline_and_excerpt'
		WHEN distinct_headlines = 1  AND distinct_images >= 2 THEN 'image_only'
		WHEN distinct_headlines >= 2 AND distinct_images >= 2 THEN 'both_changed'
		WHEN distinct_headlines = 1  AND distinct_images = 1  THEN 'nothing_changed'
		ELSE 'unclassified'
	END AS test_type,
	flag_randomization_window,
	flag_tiny_variant
FROM cte;



-- Sanity check: upworthy.tests
SELECT 
	COUNT(*) AS total_rows,
	COUNT(*) FILTER (WHERE flag_randomization_window = true)	AS tests_with_randomization_window,
	COUNT(*) FILTER (WHERE flag_tiny_variant = true)	AS tests_with_tiny_variant_flag,
	COUNT(*) FILTER (WHERE test_type = 'headline_only')	AS headline_only_tests
FROM upworthy.tests;
-- Result: 4,873 tests; 1,050 in randomization window; 4 with tiny variant;
--   2,044 headline-only. All match Phase 1 and Phase 2 checks.


-- Exclusion log: tests remaining after each rule (applied in order)
SELECT
	COUNT(*)                                                       AS step0_all_tests,
	COUNT(*) FILTER (WHERE NOT flag_randomization_window)          AS step1_after_window,
	COUNT(*) FILTER (WHERE NOT flag_randomization_window
	                   AND NOT flag_tiny_variant)                  AS step2_after_tiny,
	COUNT(*) FILTER (WHERE NOT flag_randomization_window
	                   AND NOT flag_tiny_variant
	                   AND test_type <> 'unclassified')            AS step3_analysis_set,
	COUNT(*) FILTER (WHERE NOT flag_randomization_window
	                   AND NOT flag_tiny_variant
	                   AND test_type = 'headline_only')            AS phase6_headline_only_set
FROM upworthy.tests;
-- Result: 4,873 -> 3,823 (window, -1,050) -> 3,822 (tiny, -1)
--   -> 3,817 (unclassified, -5) = main analysis set (78.3% of tests).
--   Of the 4 tiny-variant tests, 3 were already in the window.
--   Phase 6 headline-only set: 1,624 tests (2,044 before the window exclusion).