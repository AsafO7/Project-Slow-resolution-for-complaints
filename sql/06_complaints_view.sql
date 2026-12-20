DROP VIEW IF EXISTS complaints_view;
CREATE VIEW complaints_view AS
SELECT * FROM complaints_clean
WHERE status = 'Closed' AND resolution_duration_valid = 'Has resolution duration';