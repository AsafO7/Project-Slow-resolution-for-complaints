/* Q7. Impossible durations: how many, how results change, how large is the very slow band */

/* Count of impossible durations among Closed requests + reconciliation */
SELECT
	COUNT(*) AS closed_total,
	COUNT(*) FILTER (WHERE days_to_close < 0) AS negative_duration,
	COUNT(*) FILTER (WHERE days_to_close = 0) AS zero_duration,
	COUNT(*) FILTER (WHERE closed_date IS NULL) AS missing_duration,
	COUNT(*) FILTER (WHERE days_to_close > 0) AS valid_cases,   -- should equal 770,586
	ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close <= 0 OR closed_date IS NULL) / COUNT(*), 3) AS impossible_share_pct
FROM complaints_clean
WHERE status = 'Closed';


/* Q1 + Q6 + very slow band, with vs without impossible durations */
SELECT
	'with impossible' AS version,
	COUNT(*) AS requests,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS median_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS p90_days,
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close)
		- PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close) AS p90_minus_median,
	COUNT(*) FILTER (WHERE days_to_close > 30) AS slow_requests,
	ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30) / COUNT(*), 3) AS slow_rate_pct,
	COUNT(*) FILTER (WHERE days_to_close > 100) AS very_slow_requests,
	ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 100) / COUNT(*), 3) AS very_slow_rate_pct
FROM complaints_clean
WHERE status = 'Closed'

UNION ALL

SELECT
	'without impossible',
	COUNT(*),
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close),
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close),
	PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close)
		- PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_close),
	COUNT(*) FILTER (WHERE days_to_close > 30),
	ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30) / COUNT(*), 3),
	COUNT(*) FILTER (WHERE days_to_close > 100),
	ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 100) / COUNT(*), 3)
FROM complaints_view;


/* Q2: top 3 by volume and top 3 by P90 (types with 20,000+ requests), with vs without */
WITH base AS (
	SELECT 'with impossible' AS version, complaint_type, days_to_close
	FROM complaints_clean
	WHERE status = 'Closed'
	UNION ALL
	SELECT 'without impossible', complaint_type, days_to_close
	FROM complaints_view
), per_type AS (
	SELECT version, complaint_type,
		COUNT(*) AS requests,
		PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY days_to_close) AS p90_days
	FROM base
	GROUP BY version, complaint_type
	HAVING COUNT(*) >= 20000
), ranked AS (
	SELECT *,
		RANK() OVER (PARTITION BY version ORDER BY requests DESC) AS volume_rank,
		RANK() OVER (PARTITION BY version ORDER BY p90_days DESC) AS p90_rank
	FROM per_type
)
SELECT version, complaint_type, requests, ROUND(p90_days::numeric, 2) AS p90_days, volume_rank, p90_rank
FROM ranked
WHERE volume_rank <= 3 OR p90_rank <= 3
ORDER BY version, volume_rank;