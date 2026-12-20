/* Blank/null/distinct counts per column, categorical value lists, status vs closed_date check, message counts by status, message length query, duplicate-key check */ 

/* status vs closed_date check */
SELECT status,
   CASE WHEN closed_date = '' THEN 'blank' ELSE 'has date' END AS closed_date_state,
   COUNT(*) AS num_rows
FROM raw_data
GROUP BY status, closed_date_state
ORDER BY status, closed_date_state;

/* message length query - log's numbers come from complaints_clean, so the numbers here may differ */
SELECT LENGTH(resolution_description) AS complaint_len, COUNT(*) AS total_rows
FROM raw_data
WHERE resolution_description IS NOT NULL
GROUP BY LENGTH(resolution_description)
ORDER BY LENGTH(resolution_description) DESC;

/* message counts by status */
SELECT resolution_description, status, COUNT(*) AS total_rows
FROM raw_data
GROUP BY resolution_description, status
ORDER BY resolution_description, status;

SELECT
  COUNT(*)                                   AS total_rows,
  COUNT(*) FILTER (WHERE unique_key IS NULL)       AS unique_key_nulls,
  COUNT(*) FILTER (WHERE unique_key = '')          AS unique_key_blanks,
  COUNT(DISTINCT unique_key)                       AS unique_key_distinct,
  COUNT(*) - COUNT(DISTINCT unique_key) AS dup_key_check, /* duplicate-key check */
  COUNT(*) FILTER (WHERE created_date IS NULL)       AS created_date_nulls,
  COUNT(*) FILTER (WHERE created_date = '')          AS created_date_blanks,
  COUNT(DISTINCT created_date)                       AS created_date_distinct,
  COUNT(*) FILTER (WHERE closed_date IS NULL)       AS closed_date_nulls,
  COUNT(*) FILTER (WHERE closed_date = '')          AS closed_date_blanks,
  COUNT(DISTINCT closed_date)                       AS closed_date_distinct,
  COUNT(*) FILTER (WHERE status IS NULL)       AS status_nulls,
  COUNT(*) FILTER (WHERE status = '')          AS status_blanks,
  COUNT(DISTINCT status)                       AS status_distinct,
  COUNT(*) FILTER (WHERE agency IS NULL)       AS agency_nulls,
  COUNT(*) FILTER (WHERE agency = '')          AS agency_blanks,
  COUNT(DISTINCT agency)                       AS agency_distinct,
  COUNT(*) FILTER (WHERE complaint_type IS NULL)       AS complaint_type_nulls,
  COUNT(*) FILTER (WHERE complaint_type = '')          AS complaint_type_blanks,
  COUNT(DISTINCT complaint_type)                       AS complaint_type_distinct,
  COUNT(*) FILTER (WHERE descriptor IS NULL)       AS descriptor_nulls,
  COUNT(*) FILTER (WHERE descriptor = '')          AS descriptor_blanks,
  COUNT(DISTINCT descriptor)                       AS descriptor_distinct,
  COUNT(*) FILTER (WHERE borough IS NULL)       AS borough_nulls,
  COUNT(*) FILTER (WHERE borough = '')          AS borough_blanks,
  COUNT(DISTINCT borough)                       AS borough_distinct,
  COUNT(*) FILTER (WHERE open_data_channel_type IS NULL)       AS open_data_channel_type_nulls,
  COUNT(*) FILTER (WHERE open_data_channel_type = '')          AS open_data_channel_type_blanks,
  COUNT(DISTINCT open_data_channel_type)                       AS open_data_channel_type_distinct,
  COUNT(*) FILTER (WHERE resolution_description IS NULL)       AS resolution_description_nulls,
  COUNT(*) FILTER (WHERE resolution_description = '')          AS resolution_description_blanks,
  COUNT(DISTINCT resolution_description)                       AS resolution_description_distinct,
  COUNT(*) FILTER (WHERE resolution_action_updated_date IS NULL)       AS resolution_action_updated_date_nulls,
  COUNT(*) FILTER (WHERE resolution_action_updated_date = '')          AS resolution_action_updated_date_blanks,
  COUNT(DISTINCT resolution_action_updated_date)                       AS resolution_action_updated_date_distinct
FROM raw_data;

SELECT
  MIN(created_date) FILTER (WHERE created_date <> '' AND created_date IS NOT NULL) AS start_created_date,
  MAX(created_date) FILTER (WHERE created_date <> '' AND created_date IS NOT NULL) AS last_created_date,
  MIN(closed_date) FILTER (WHERE closed_date <> '' AND closed_date IS NOT NULL) AS start_closed_date,
  MAX(closed_date) FILTER (WHERE closed_date <> '' AND closed_date IS NOT NULL) AS last_closed_date,
  MIN(resolution_action_updated_date) FILTER (WHERE resolution_action_updated_date <> '' AND resolution_action_updated_date IS NOT NULL) AS start_resolution_action_updated_date,
  MAX(resolution_action_updated_date) FILTER (WHERE resolution_action_updated_date <> '' AND resolution_action_updated_date IS NOT NULL) AS last_resolution_action_updated_date
FROM raw_data;

/* categorical value lists */
SELECT status, COUNT(*) AS total_rows
FROM raw_data
GROUP BY status;

SELECT complaint_type, COUNT(*) AS total_rows
FROM raw_data
GROUP BY complaint_type;

SELECT descriptor, COUNT(*) AS total_rows
FROM raw_data
GROUP BY descriptor;

SELECT borough, COUNT(*) AS total_rows
FROM raw_data
GROUP BY borough;

SELECT open_data_channel_type, COUNT(*) AS total_rows
FROM raw_data
GROUP BY open_data_channel_type;

/* relationship between closed date and resolution_action_updated_date */
SELECT
COUNT(*) FILTER(WHERE resolution_action_updated_date = closed_date) AS equal_res_and_closed_date,
COUNT(*) FILTER(WHERE resolution_action_updated_date < closed_date) AS res_earlier_than_closed_date,
COUNT(*) FILTER(WHERE resolution_action_updated_date > closed_date) AS res_after_closed_date
FROM raw_data
WHERE resolution_action_updated_date IS NOT NULL AND resolution_action_updated_date <> '' AND closed_date <> '' AND closed_date IS NOT NULL;

/* descriptors with their complaint_type, counted */
SELECT DESCRIPTOR, complaint_type, COUNT(*) AS total_rows
FROM raw_data
GROUP BY DESCRIPTOR, complaint_type
ORDER BY COUNT(*) DESC;