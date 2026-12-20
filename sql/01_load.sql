/*
01_load.sql
Purpose : create the raw table and load the downloaded CSV into it.
          raw_data is never modified or dropped after loading.
Run on  : an empty schema (re-running on a filled table would duplicate rows).
			the load needs a decoder that tolerates invalid bytes

Source  : NYC Open Data, "311 Service Requests from 2020 to Present"
          dataset ID erm2-nwe9
Slice   : agency = HPD, created_date in 2025
Download: 2026-11-07
Method  : https://data.cityofnewyork.us/resource/erm2-nwe9.csv?$select=unique_key,created_date,closed_date,status,agency,complaint_type,descriptor,borough,open_data_channel_type,resolution_description,resolution_action_updated_date&$where=agency='HPD' AND created_date >= '2025-01-01T00:00:00' AND created_date < '2026-01-01T00:00:00'&$order=unique_key&$limit=800000
File    : raw_data.csv

Import  : DBeaver data import wizard (CSV -> existing table raw_data)
          Delimiter                 : ,
          Header row                : yes
          Set empty strings to NULL : off
          Encoding                  : UTF-8
          Quote character           : "
          Everything else           : wizard defaults
          Columns are matched by name; every column is loaded as text.

Expected row count after import: 774,535
Type conversion happens later, in 03_create_complaints_clean.sql.
*/

CREATE TABLE raw_data (
    unique_key                      text,
    created_date                    text,
    closed_date                     text,
    status                          text,
    agency                          text,
    complaint_type                  text,
    descriptor                      text,
    borough                         text,
    open_data_channel_type          text,
    resolution_description          text,
    resolution_action_updated_date  text
);

-- [Run the CSV import into raw_data here, then run the check below.]

-- Check: must return 774535
SELECT COUNT(*) AS raw_row_count FROM raw_data;