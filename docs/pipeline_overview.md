# Pipeline overview

This page explains how the Azure load pipeline works and how the results were checked.

## Steps

The Data Factory pipeline is called `pl_load_311`. Each step runs only if the one before it succeeds.

| Step | Activity | What it does |
|---|---|---|
| 1 | `sp_log_start` | Runs `etl.usp_LogStart` to open a log entry for the run |
| 2 | `cp_csv_to_stg` | Empties the staging table, then copies the cleaned CSV from the data lake into `stg.ServiceRequests` |
| 3 | `sp_load_final` | Runs `etl.usp_Load311` to merge the staging rows into `dbo.ServiceRequests_Clean` |
| 4 | `lk_row_count` | Reads `etl.LoadLog` to report rows staged, inserted, updated and rejected |

## Design choices

- **Staging table:** raw rows land in a separate table before they reach the final one.
- **Safe to re-run:** the load updates rows that already exist, so running it again does not create duplicates.
- **Bad rows:** rows that cannot be copied are skipped and written to a log folder, so one bad row does not stop the load.
- **Storage access:** Data Factory connects to the data lake with a managed identity, so no storage key is saved.

## Schedule

The pipeline runs every Monday at 6:00 AM Mountain Time. An email alert is sent if a run fails.

## Results of the full load (December 2026)

| Check | Result |
|---|---|
| Rows read from the CSV | 500,000 |
| Rows written to staging | 500,000 |
| Rows in the final table | 500,000 |
| Rows rejected | 0 |
| First request date | 2020-01-20 |
| Last request date | 2026-11-24 |
| Requests with no closed date | 737 |
| Requests with no location | 9,009 |

The queries used for these checks are in `sql/05_validation`.
