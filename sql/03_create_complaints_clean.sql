DROP TABLE IF EXISTS complaints_clean CASCADE;
CREATE TABLE complaints_clean AS
SELECT unique_key,
       created_date::timestamp AS created_date,
       NULLIF(closed_date, '')::timestamp AS closed_date,
       status,
       agency,
       complaint_type,
       descriptor,
       borough,
       open_data_channel_type,
	   NULLIF(TRIM(REGEXP_REPLACE(rd.resolution_description , '[^[:ascii:]].*$', '')), '') AS resolution_description,
       resolution_action_updated_date::timestamp AS resolution_action_updated_date,
       EXTRACT(epoch FROM NULLIF(closed_date, '')::timestamp - created_date::timestamp)/86400 AS days_to_close,
       CASE
       	WHEN (closed_date = '') THEN 'No resolution duration'
       	WHEN (closed_date = created_date) THEN 'Zero duration resolution'
       	ELSE 'Has resolution duration' 
       END AS resolution_duration_valid, /* 856 rows with 0 resolution duration */
       CASE
       	WHEN status = 'Open' AND closed_date <> '' THEN 'Invalid status' ELSE 'Valid status' END AS is_close_status_valid, /* 6 rows with closed date and open status */
       CASE
       	WHEN resolution_description ILIKE '%the following complaint conditions are still open%' AND status = 'Closed'
       		THEN 'Flagged' ELSE 'Not flagged' END AS open_case_closed_status, /* 3,159 rows, open complaint closed status */
   	   CASE
       	WHEN resolution_description ILIKE '%original complaint is still open%' AND status = 'Closed'
       		THEN 'Flagged dupe' ELSE 'Not flagged dupe' END AS open_case_closed_status_dupe, /* 90,361 rows, dupe of an open complaint */
	   CASE
	   	WHEN status = 'Open' AND closed_date = '' THEN 'Yes' ELSE 'No' END AS open_case_no_closed_date, /* 3,087 real open cases */
       CASE 
       	WHEN LENGTH(TRIM(resolution_description)) > LENGTH(NULLIF(TRIM(REGEXP_REPLACE(rd.resolution_description , '[^[:ascii:]].*$', '')), ''))
       		THEN 'Cleaned description' ELSE 'Raw description' END AS edited_descriptions, /* 3,954 descriptions with unidentified characters */
   	   CASE
   	   	WHEN LENGTH(TRIM(resolution_description)) > 498 THEN 'Cut-off description' ELSE 'Full description' END AS description_type, /* 206,712 cut-off descriptions */
   	   CASE
   	   	WHEN borough = 'Unspecified' THEN 'No borough' ELSE 'Valid borough' END AS borough_type /* 2 rows with an unspecified borough */
FROM raw_data rd;