/* Q3. Does resolution time differ by borough, and does the pattern hold within the biggest complaint types?
 * Population: complaints_view, excluding 2 'Unspecified' borough rows (770,584 requests).
 * Method: median and P90 of days_to_close per borough, overall and within the top 3 types by volume (Q2).
 *   Groups under 3,000 requests are dropped (see Analysis rules); in the top-3 query this removes 2 cells (0.78% of requests).
 * Result: overall, STATEN ISLAND has the slowest median (4.06) but the fastest P90 (21.64);
 *   in HEAT/HOT WATER, the only type where it passes the rule, it is second fastest on both.
 * Output: overall table by borough; borough x type table with the spread (max - min) per type.
 * Meaning and caveat: findings summary, Q3. */

/* All borough */
SELECT borough,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close)::decimal(8,2) AS median_res_time,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close)::decimal(8,2) AS p90_res_time,
	COUNT(*) AS total_cases
FROM complaints_view
WHERE borough <> 'Unspecified'
GROUP BY borough
HAVING COUNT(*) >= 3000
ORDER BY median_res_time;

/* Top 3 according to Q2 */
WITH res_time_by_borough AS (
	SELECT borough, complaint_type,
		PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close)::decimal(8,2) AS median_res_time,
		PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close)::decimal(8,2) AS p90_res_time,
		COUNT(*) AS total_cases
	FROM complaints_view
	WHERE borough <> 'Unspecified'
	GROUP BY borough, complaint_type
)

SELECT borough, complaint_type, median_res_time, p90_res_time, total_cases,
MAX(median_res_time) OVER(PARTITION BY complaint_type) - MIN(median_res_time) OVER(PARTITION BY complaint_type) AS median_diff,
MAX(p90_res_time) OVER(PARTITION BY complaint_type) - MIN(p90_res_time) OVER(PARTITION BY complaint_type) AS p90_diff
FROM res_time_by_borough 
WHERE total_cases >= 3000 AND (complaint_type = 'HEAT/HOT WATER' OR complaint_type = 'UNSANITARY CONDITION' OR complaint_type = 'PLUMBING')
ORDER BY complaint_type, median_res_time 