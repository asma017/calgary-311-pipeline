# Calgary 311 Data Pipeline

My capstone project at SAIT: cleaning 500,000 City of Calgary 311 waste and recycling requests, loading them into Azure SQL with an automated pipeline, and reporting on them in Power BI.

![Dashboard overview](powerbi/page1_overview.png)

## Data flow

**Load pipeline:** Cleaned CSV > data lake > `stg.ServiceRequests` > `etl.usp_Load311` > `dbo.ServiceRequests_Clean` > row count check

![Pipeline run](docs/pipeline_run.png)

![Pipeline run details](docs/pipeline_run2.png)

**Dashboard:** Calgary Open Data > Power Query > Power BI

The dashboard currently reads from Calgary Open Data directly, not from the Azure SQL table.

## Tools

Power Query, Azure Data Lake Storage, Azure Data Factory, Azure SQL Database, T-SQL, Power BI

## Results

- Loaded 500,000 rows with 0 rejected
- Row counts matched after the load
- The load pipeline runs every Monday at 6 AM, with an email alert if a run fails

## Folders

- `sql`: schemas, tables, stored procedures and validation queries
- `adf`: Data Factory export (pipeline `pl_load_311`)
- `powerbi`: dashboard screenshots
- `docs`: [pipeline overview](docs/pipeline_overview.md)
- `data`: sample of 100 rows

Server, storage and login names have been replaced with placeholders.

## Data source

City of Calgary Open Data, [311 Service Requests](https://data.calgary.ca/d/iahh-g8bj). The project uses 500,000 waste and recycling requests from 2020 to 2026.

## What I did

- Cleaned the raw 311 data with Power Query
- Set up the Azure resources: data lake, SQL database, Data Factory and permissions
- Built the Data Factory load pipeline, with a weekly schedule and a failure alert
- Ran the full load and checked the results
- Worked on the Power BI dashboard

This was a group capstone. The SQL tables and stored procedures were written by a teammate.