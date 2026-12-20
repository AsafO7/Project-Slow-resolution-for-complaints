/* Q5. Does resolution time change by the month a request was created?
 * Population: complaints_view (770,586 requests created in 2025).
 * Method: median and P90 of days_to_close per month, overall and within the 3 biggest types (Q2).
 *   Groups under 3,000 requests are dropped (see Analysis rules): 1 cell, HEAT/HOT WATER in August (2,926).
 * Result: overall median ranges 2.25 days (Nov) to 9.11 (Jul).
 * 	 Total requests fall from 110,359 in January to 43,942 in July, while HEAT/HOT WATER falls from 60.9% of requests to 6.8%
 *   Within PLUMBING and UNSANITARY CONDITION, P90 is about 100+ days in Nov-Jan and about 21-23 in Sep.
 * Output: overall table by month (with the HEAT/HOT WATER share); month x type table.
 * Meaning and caveat: findings summary, Q5. */

/* By month overall */
SELECT 
    EXTRACT(MONTH FROM created_date) AS request_month,
    PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY days_to_close)::decimal(8,2) AS median_res_time,
    PERCENTILE_CONT(0.9) WITHIN GROUP(ORDER BY days_to_close)::decimal(8,2) AS p90_res_time,
    COUNT(*) AS total_cases
FROM complaints_view
GROUP BY EXTRACT(MONTH FROM created_date)
ORDER BY request_month;

/* By the top 3 types */
SELECT 
	EXTRACT(MONTH FROM created_date) AS request_month,
	complaint_type,
	PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY days_to_close)::decimal(8,2) AS median_res_time,
	PERCENTILE_CONT(0.9) WITHIN GROUP(ORDER BY days_to_close)::decimal(8,2) AS p90_res_time,
	COUNT(*) AS total_cases
FROM complaints_view
WHERE complaint_type = 'HEAT/HOT WATER' OR complaint_type = 'UNSANITARY CONDITION' OR complaint_type = 'PLUMBING'
GROUP BY EXTRACT(MONTH FROM created_date), complaint_type
HAVING COUNT(*) >= 3000
ORDER BY complaint_type, request_month;