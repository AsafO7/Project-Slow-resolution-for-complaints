WITH grouping_query AS (
	SELECT 
	COUNT(*) AS group_rows,
	CASE
		WHEN status = 'Open' AND (closed_date IS NULL OR closed_date = '') THEN 'Open, no close date'
		WHEN status = 'Open' AND (closed_date IS NOT NULL AND closed_date <> '') THEN 'Open, with a close date'
		WHEN status = 'Closed' AND closed_date = created_date THEN 'Closed, zero duration'
		WHEN status = 'Closed' AND closed_date > created_date THEN 'Used in analysis'
		ELSE 'Belongs to no group'
	END AS groups
	FROM raw_data
	GROUP BY groups
)

SELECT *, SUM(group_rows) OVER() AS total_rows FROM grouping_query;

SELECT COUNT(*) FROM complaints_clean;