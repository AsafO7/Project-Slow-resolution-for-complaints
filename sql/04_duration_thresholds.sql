/* Stage 2: choosing the thresholds, and checking resolution_action_updated_date.
 * Population: Closed requests with a duration above zero (770,586).
 * Query 1: share of requests closed in under 30 and under 100 days, using whole-day bins (FLOOR).
 *   Result: about 87.1% close in under 30 days and 96.4% in under 100, so slow = over 30 days
 *   (round number, about 13% of requests) and very slow = over 100 days (about 3.6%).
 * Query 2: gap between resolution_action_updated_date and closed_date in whole days (FLOOR), on raw_data.
 *   Result: 325,748 requests at 0 and 445,700 at -1 (771,448 = Closed plus the 6 Open rows with a closed_date);
 *   the field is never more than one day from closed_date, so closed_date is used as the end of the clock.
 * Output: one row of shares; one table of day gaps with counts. */

WITH duration_row_count AS (
	SELECT FLOOR(days_to_close) AS days, COUNT(*) AS num_of_rows
	FROM complaints_view
	WHERE FLOOR(days_to_close) IS NOT NULL AND status = 'Closed' AND days_to_close <> 0
	GROUP BY FLOOR(days_to_close)
), perc_per_day AS (
	SELECT num_of_rows, days, (num_of_rows / SUM(num_of_rows) OVER()) * 100 AS perc_of_total
	FROM duration_row_count
	GROUP BY num_of_rows, days
	ORDER BY days
)

/* slow and very slow threshold query */
SELECT 
	ROUND(SUM(num_of_rows) FILTER(WHERE days < 100) / (SELECT SUM(num_of_rows) FROM perc_per_day) * 100, 2) AS share_without_very_slow,
	ROUND(SUM(num_of_rows) FILTER(WHERE days < 30) / (SELECT SUM(num_of_rows) FROM perc_per_day) * 100, 2) AS share_without_slow
FROM perc_per_day;

/* relationship between closed_date and resolution_action_updated_date */
WITH row_count AS (
	SELECT
	COUNT(*) AS total_rows,
	FLOOR(EXTRACT(epoch FROM (resolution_action_updated_date::timestamp  - closed_date::timestamp))/86400) AS difference
	FROM raw_data
	WHERE resolution_action_updated_date IS NOT NULL AND resolution_action_updated_date <> '' AND closed_date <> '' AND closed_date IS NOT NULL
	GROUP BY FLOOR(EXTRACT(epoch FROM (resolution_action_updated_date::timestamp  - closed_date::timestamp))/86400)
)

SELECT * FROM row_count