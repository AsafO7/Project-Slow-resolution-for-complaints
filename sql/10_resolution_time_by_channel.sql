/* Q4.	Does the channel a request came in through (open_data_channel_type) relate to resolution time? 
 * Population: complaints_view (770,586 requests).
 * Method: median and P90 of days_to_close per channel, overall and within the 3 biggest types (Q2).
 *   Groups under 3,000 requests would be dropped (see Analysis rules); none are.
 * Result: overall (median / P90, days): MOBILE 1.48 / 3.01, ONLINE 2.92 / 36.41, PHONE 5.35 / 48.07.
 *   MOBILE appears only in HEAT/HOT WATER, so within types the comparison is ONLINE minus PHONE:
 *   HEAT/HOT WATER +0.10 / +0.03, PLUMBING -1.07 / +2.36, UNSANITARY CONDITION +2.42 / +18.62.
 * Output: overall table by channel; channel x type table for the 3 biggest types.
 * Meaning and caveat: findings summary, Q4. */

SELECT
	open_data_channel_type,
	complaint_type,
	PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY days_to_close)::decimal(8,2) AS median_res_time,
	PERCENTILE_CONT(0.9) WITHIN GROUP(ORDER BY days_to_close)::decimal(8,2) AS p90_res_time,
	COUNT(*) AS total_cases
FROM complaints_view
WHERE complaint_type = 'HEAT/HOT WATER' OR complaint_type = 'UNSANITARY CONDITION' OR complaint_type = 'PLUMBING'
GROUP BY open_data_channel_type, complaint_type
ORDER BY complaint_type, median_res_time;

SELECT open_data_channel_type,
  PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close)::decimal(8,2) AS median_res_time,
  PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close)::decimal(8,2) AS p90_res_time,
  COUNT(*) AS total_cases,
  ROUND(100.0 * COUNT(*) FILTER (WHERE complaint_type = 'HEAT/HOT WATER') / COUNT(*), 1) AS pct_heat
FROM complaints_view
GROUP BY open_data_channel_type
ORDER BY median_res_time;