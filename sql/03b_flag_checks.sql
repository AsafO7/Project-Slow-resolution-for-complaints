   	   	
SELECT COUNT(is_close_status_valid) AS invalid_status FROM complaints_clean WHERE is_close_status_valid = 'Invalid status';

SELECT COUNT(resolution_duration_valid) AS invalid_res_duration FROM complaints_clean 
WHERE resolution_duration_valid = 'No resolution duration' OR resolution_duration_valid = 'Zero duration resolution';

SELECT COUNT(open_case_closed_status) AS flagged_status FROM complaints_clean WHERE open_case_closed_status = 'Flagged';

SELECT COUNT(open_case_closed_status_dupe) AS flagged_dupe FROM complaints_clean WHERE open_case_closed_status_dupe = 'Flagged dupe';

SELECT COUNT(open_case_no_closed_date) AS open_cases FROM complaints_clean WHERE open_case_no_closed_date = 'Yes';

SELECT COUNT(edited_descriptions) AS edited_desc FROM complaints_clean WHERE edited_descriptions = 'Cleaned description';

SELECT COUNT(description_type) AS cut_off_desc FROM complaints_clean WHERE description_type = 'Cut-off description';

SELECT COUNT(borough_type) AS borough_type FROM complaints_clean WHERE borough_type = 'No borough';