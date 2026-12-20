/*Q8.	How should the still-open requests (3,093 in the count query) be treated, and does leaving them out bias the results?
 * Omit them from closed-cases-only analysis. Keep them for the rest. 
 * The share of open request of the total cases is 0.3993%.
 * The "as of" date for open cases, since they don't have a closed date, is the latest closed_date - created. */

WITH closed_date_no_nulls AS (
	SELECT status,
		CASE 
			WHEN closed_date IS NOT NULL THEN closed_date - created_date 
			ELSE (SELECT MAX(closed_date) FROM complaints_clean) - created_date
		END AS duration
	FROM complaints_clean
)

SELECT
	(SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS median_days FROM complaints_view),
    (SELECT PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS p90_days FROM complaints_view),
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM duration) / 86400) AS median_days_with_open,
    PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM duration) / 86400) AS p90_days_with_open,
    COUNT(*) FILTER(WHERE EXTRACT(EPOCH FROM duration) / 86400 > 30) AS slow_requests_with_open,
    COUNT(*) FILTER(WHERE EXTRACT(EPOCH FROM duration) / 86400 > 30 AND status = 'Closed') AS slow_requests_without_open,
    COUNT(*) FILTER(WHERE EXTRACT(EPOCH FROM duration) / 86400 > 100) AS very_slow_requests_with_open,
    COUNT(*) FILTER(WHERE EXTRACT(EPOCH FROM duration) / 86400 > 100 AND status = 'Closed') AS very_slow_requests_without_open
FROM closed_date_no_nulls 