/* What is the median resolution time, the 90th-percentile resolution and the difference between them?
 * Median resolution time is around 3.3 days, and the 90th-percentile resolution time is around 39.9 days
 * The difference, 36.5 days, shows the median complaints are solved much faster than the 10% most time consuming complaints
 */

/* Using PERCENTILE_CONT */
SELECT
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS median_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS p90_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) - PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS difference
FROM complaints_view

/* Using NTILE */
--WITH res_percentiles AS (
--	SELECT days_to_close, NTILE(10) OVER(ORDER BY days_to_close) AS perc_group
--	FROM complaints_clean cc 
--	WHERE cc.resolution_duration_valid = 'Has resolution duration' AND status = 'Closed'
--), median AS (
--	SELECT days_to_close
--	FROM res_percentiles rp
--	WHERE rp.perc_group = 5
--	ORDER BY rp.days_to_close DESC
--	LIMIT 1
--), perc_90 AS (
--	SELECT days_to_close
--	FROM res_percentiles rp
--	WHERE rp.perc_group = 10
--	ORDER BY rp.days_to_close
--	LIMIT 1
--)
--
--SELECT days_to_close AS median_val, (SELECT days_to_close FROM perc_90) AS percen_90, (SELECT days_to_close FROM perc_90) - days_to_close AS difference
--FROM median