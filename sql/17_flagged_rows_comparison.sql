/* Flagged-rows check (Stage 3): do the headline results depend on the flagged "still open" and duplicate-notice rows?
 * Population: complaints_view (770,586 requests). Flagged rows in it: 92,900 (12.1%), those with the
 *   "conditions are still open" message or a duplicate notice (flags open_case_closed_status, open_case_closed_status_dupe).
 * Method: Q1 (median, P90) and Q6 (slow share and slow requests by type) computed twice, with and without the flagged rows.
 * Result: without them (677,686 requests) the median rises from 3.30 to 4.19 days, the P90 from 39.85 to 44.84,
 *   and the share over 30 days from 12.88% to 14.52%. The top 4 contributors to slow requests stay in the same order
 *   and the slow rate per type moves by 0.3 points at most. HEAT/HOT WATER loses 86,628 requests but only 39 slow ones.
 * Output: Q1 with and without; Q6 by type with and without.
 * Meaning and caveat: findings summary, flagged-rows check. */

/* Q1 with flagged rows */
SELECT
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS median_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS p90_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) - PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS difference
FROM complaints_view;

/* Q1 without flagged rows */
SELECT
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS median_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS p90_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) - PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS difference
FROM complaints_view
WHERE open_case_closed_status_dupe <> 'Flagged dupe' AND open_case_closed_status <> 'Flagged';

/* Q6 with flagged rows */
SELECT complaint_type,
  COUNT(*) AS total,
  COUNT(*) FILTER (WHERE days_to_close > 30) AS slow_requests,
  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30) / COUNT(*), 1) AS slow_requests_rate,
  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30) / SUM(COUNT(*) FILTER (WHERE days_to_close > 30)) OVER (), 1) AS pct_of_all_slow
FROM complaints_view
GROUP BY complaint_type
ORDER BY slow_requests DESC;

/* Q6 without flagged rows */
SELECT complaint_type,
  COUNT(*) AS total,
  COUNT(*) FILTER (WHERE days_to_close > 30) AS slow_requests,
  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30) / COUNT(*), 1) AS slow_requests_rate,
  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30) / SUM(COUNT(*) FILTER (WHERE days_to_close > 30)) OVER (), 1) AS pct_of_all_slow
FROM complaints_view
WHERE open_case_closed_status_dupe <> 'Flagged dupe' AND open_case_closed_status <> 'Flagged'
GROUP BY complaint_type
ORDER BY slow_requests DESC;