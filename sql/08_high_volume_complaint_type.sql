/* Q2. Which complaint types have the highest volume, which have the slowest P90, and how much do the two lists overlap?
 * Population: complaints_view (Closed, duration above zero), 770,586 requests.
 * Method: rank types by request count and by P90 of days_to_close; lists = top 3 of each (N = 3).
 *   Types under 20,000 requests are excluded (3 types, 1.98% of requests): a P90 rests on the slowest 10% of a group, and 20,000 rows leaves about 2,000 requests in that tail.
 * Result: by volume HEAT/HOT WATER, UNSANITARY CONDITION, PLUMBING; by P90 GENERAL (88.2 days), APPLIANCE (85.4), DOOR/WINDOW (76.8). Overlap = 0.
 * Sensitivity: at N = 5 the overlap is 2 (DOOR/WINDOW, UNSANITARY CONDITION).
 * Output: full ranked table and overlap counts, below. Meaning and caveat: findings summary, Q2. */

DROP VIEW IF EXISTS rank_cte;
CREATE VIEW rank_cte AS (
	WITH complaint_count AS (
		SELECT complaint_type, COUNT(*) AS complaint_rows
		FROM complaints_view
		GROUP BY complaint_type
	), complaint_p90 AS (
		SELECT complaint_type, PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS p90_days
		FROM complaints_view
		GROUP BY complaint_type
	)
	SELECT cc.complaint_type, cc.complaint_rows, cp.p90_days,
		RANK() OVER(ORDER BY cc.complaint_rows DESC) AS volume_rank, RANK() OVER(ORDER BY cp.p90_days DESC) AS p90_rank
	FROM complaint_count cc
	LEFT JOIN complaint_p90 cp ON cp.complaint_type = cc.complaint_type
	WHERE cc.complaint_rows >= 20000
);

/* Full overlaps table */
SELECT complaint_type, complaint_rows, ROUND(p90_days::numeric, 1) AS p90_days, volume_rank, p90_rank
FROM rank_cte
ORDER BY volume_rank;

/* All types overlap count */
SELECT COUNT(*) AS overlaps FROM rank_cte;

/* Top 3 overlaps table count */
SELECT COUNT(*) AS overlaps FROM rank_cte WHERE volume_rank < 4 AND p90_rank < 4;

/* Top 5 overlaps table count */
SELECT COUNT(*) AS overlaps FROM rank_cte WHERE volume_rank < 6 AND p90_rank < 6;