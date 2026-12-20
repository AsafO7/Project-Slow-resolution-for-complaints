/* Q9.	Within the slowest complaint type, do descriptor or resolution_description help explain the delay? 
 * We've found in Q2 that the slowest type by p90 is GENERAL
 * Rule: a value "helps explain" the delay if, compared with GENERAL overall,
 * its slow rate differs by 10 or more percentage points OR its P90 differs by 20 or more days.
 * Applied the same way to both columns. Both outputs were seen before this rule was written. */ 

SELECT COUNT(*) AS total_cases, resolution_description FROM complaints_view WHERE complaint_type = 'GENERAL' GROUP BY resolution_description;

/* GENERAL baseline */
SELECT 
	COUNT(*) AS g_cases,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS g_median_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS g_p90_days,
	100.0 * COUNT(*) FILTER(WHERE days_to_close > 30) / COUNT(*) AS g_slow_rate_pct
FROM complaints_view
WHERE complaint_type = 'GENERAL';

WITH desc_cte AS (
	SELECT days_to_close,
		CASE 
			WHEN COUNT(*) OVER (PARTITION BY descriptor) >= 3000 THEN descriptor
			ELSE 'Other'
		END AS descriptors
	FROM complaints_view
	WHERE complaint_type = 'GENERAL'
)
SELECT
	descriptors,
	COUNT(*) AS total_cases,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS median_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS p90_days,
	100.0 * COUNT(*) FILTER(WHERE days_to_close > 30) / COUNT(*) AS slow_rate_pct
FROM desc_cte 
GROUP BY descriptors
ORDER BY p90_days DESC;

WITH desc_cte AS (
	SELECT days_to_close,
		CASE 
			WHEN COUNT(*) OVER (PARTITION BY resolution_description) >= 3000 THEN resolution_description
			ELSE 'Other'
		END AS resolution_group
	FROM complaints_view
	WHERE complaint_type = 'GENERAL'
)
SELECT
	resolution_group,
	COUNT(*) AS total_cases,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS median_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS p90_days,
	100.0 * COUNT(*) FILTER(WHERE days_to_close > 30) / COUNT(*) AS slow_rate_pct
FROM desc_cte 
GROUP BY resolution_group
ORDER BY p90_days DESC;