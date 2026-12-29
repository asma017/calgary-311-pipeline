-- 311 Load (Step 4) - validation queries
-- Database: db311 on <your-server>.database.windows.net
-- Run in Azure portal > db311 > Query editor. All queries are read-only.

-- 1. Latest pipeline run from Nathalia's log
SELECT TOP 1 pipeline_run, status, rows_staged, rows_inserted, rows_updated, rows_rejected, started_at, finished_at
FROM etl.LoadLog
ORDER BY log_id DESC;

-- 2. Full-load check (expected results from the Nov 25 plan)
--    total_rows 500000 | first_request 2020-01-20 | last_request 2026-11-24
--    no_closed_date 737 | no_location 9009 | bad_1900 0
SELECT COUNT(*) AS total_rows,
       MIN(requested_date) AS first_request,
       MAX(requested_date) AS last_request,
       SUM(CASE WHEN closed_date IS NULL THEN 1 ELSE 0 END) AS no_closed_date,
       SUM(CASE WHEN longitude IS NULL THEN 1 ELSE 0 END) AS no_location,
       SUM(CASE WHEN requested_date = '1900-01-01' THEN 1 ELSE 0 END) AS bad_1900
FROM dbo.ServiceRequests_Clean;

-- 3. Sample of loaded rows
SELECT TOP 10 * FROM dbo.ServiceRequests_Clean;

-- 4. Objects used by the pipeline
SELECT TABLE_SCHEMA, TABLE_NAME FROM INFORMATION_SCHEMA.TABLES ORDER BY 1, 2;
SELECT SCHEMA_NAME(schema_id) AS schema_name, name FROM sys.procedures ORDER BY 1, 2;
