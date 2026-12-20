/* Q10.	If the manager can focus on one complaint type or borough, which one gives the biggest reduction in slow requests, and by how much? The impact is stated as a number.
 * Reduction will mean reducing the resolution time of requests with a time of between 30 to 50 days until they're out of the slow requests threshold (up to 20 days).
 * Groups excluded by the 3,000 requests rule: Unspecified borough, with 2 requests.
 * Groups excluded by the 20,000 requests rule: SAFETY, ELEVATOR and OUTSIDE BUILDING complaint types, with 12,701, 1,635 and 909 total requests respectively.
 * Using the queries below, the type with the most slow request, is UNSANITARY CONDITION, with 10,318 slow requests that fit our rule.
 * The borough with the most slow requests that fit our rule is BRONX, with 15,077 requests, which make 15.2% of all slow requests.
  */

/* slow requests by borough */
WITH slow_focus_by_borough AS (
	SELECT borough,
	  COUNT(*) AS total,
	  COUNT(*) FILTER (WHERE days_to_close > 30) AS slow_requests,
	  COUNT(*) FILTER (WHERE days_to_close > 30 AND days_to_close <= 50) AS slow_requests_focus,
	  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30 AND days_to_close <= 50) / COUNT(*), 1) AS slow_requests_focus_rate,
	  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30 AND days_to_close <= 50) / 
	  	SUM(COUNT(*) FILTER (WHERE days_to_close > 30)) OVER (), 1) AS pct_of_slow
	FROM complaints_view
	GROUP BY borough
)
SELECT * FROM slow_focus_by_borough WHERE total >= 3000 ORDER BY slow_requests_focus DESC;

/* slow requests by complaint type */
WITH slow_focus_by_complaint_type AS (
	SELECT complaint_type,
	  COUNT(*) AS total,
	  COUNT(*) FILTER (WHERE days_to_close > 30) AS slow_requests,
	  COUNT(*) FILTER (WHERE days_to_close > 30 AND days_to_close <= 50) AS slow_requests_focus,
	  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30 AND days_to_close <= 50) / COUNT(*), 1) AS slow_requests_focus_rate,
	  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30 AND days_to_close <= 50) / 
	  	SUM(COUNT(*) FILTER (WHERE days_to_close > 30)) OVER (), 1) AS pct_of_slow
	FROM complaints_view
	GROUP BY complaint_type
)

SELECT * FROM slow_focus_by_complaint_type WHERE total >= 20000 ORDER BY slow_requests_focus DESC;