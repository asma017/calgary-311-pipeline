/****** Object:  StoredProcedure [etl].[usp_Load311]    Script Date: 2026-12-28 9:18:40 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [etl].[usp_Load311]
    @RunId NVARCHAR(100),
    @FileName NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @RowsStaged INT, @RowsRejected INT;
    DECLARE @LoadedAt DATETIME2(0) = SYSUTCDATETIME();
    DECLARE @Actions TABLE (action_name NVARCHAR(10) NOT NULL);

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1 FROM etl.LoadLog WITH (UPDLOCK, HOLDLOCK)
            WHERE pipeline_run = @RunId AND file_name = @FileName
        )
            THROW 51002, 'Call etl.usp_LogStart with this run ID and file name first.', 1;

        IF EXISTS (
            SELECT 1 FROM etl.LoadLog
            WHERE pipeline_run = @RunId AND status = N'Succeeded'
        )
        BEGIN
            COMMIT TRANSACTION;
            RETURN;
        END;

        SELECT @RowsStaged = COUNT(*) FROM stg.ServiceRequests WITH (TABLOCK, HOLDLOCK);
        IF @RowsStaged = 0
            THROW 51003, 'The staging table has no rows to load.', 1;

        ;WITH ValidRows AS (
            SELECT typed.*
            FROM stg.ServiceRequests AS s
            CROSS APPLY (SELECT
                NULLIF(TRIM(s.[service_request_id]), N'') AS [service_request_id],
                NULLIF(TRIM(s.[requested_date]), N'') AS [requested_date],
                NULLIF(TRIM(s.[updated_date]), N'') AS [updated_date],
                NULLIF(TRIM(s.[closed_date]), N'') AS [closed_date],
                NULLIF(TRIM(s.[status_description]), N'') AS [status_description],
                NULLIF(TRIM(s.[service_name]), N'') AS [service_name],
                NULLIF(TRIM(s.[agency_responsible]), N'') AS [agency_responsible],
                NULLIF(TRIM(s.[comm_code]), N'') AS [comm_code],
                NULLIF(TRIM(s.[comm_name]), N'') AS [comm_name],
                NULLIF(TRIM(s.[location_type]), N'') AS [location_type],
                NULLIF(TRIM(s.[longitude]), N'') AS [longitude],
                NULLIF(TRIM(s.[latitude]), N'') AS [latitude],
                NULLIF(TRIM(s.[resolution_days]), N'') AS [resolution_days],
                NULLIF(TRIM(s.[backlog_age_days]), N'') AS [backlog_age_days],
                NULLIF(TRIM(s.[SLA_compliant]), N'') AS [SLA_compliant],
                NULLIF(TRIM(s.[Community_Status]), N'') AS [Community_Status],
                NULLIF(TRIM(s.[Request_Year]), N'') AS [Request_Year],
                NULLIF(TRIM(s.[Request_Month]), N'') AS [Request_Month],
                NULLIF(TRIM(s.[Request_Quarter]), N'') AS [Request_Quarter],
                NULLIF(TRIM(s.[Request_Week]), N'') AS [Request_Week],
                NULLIF(TRIM(s.[Service_Category]), N'') AS [Service_Category],
                NULLIF(TRIM(s.[Community_and_ServiceCategory]), N'') AS [Community_and_ServiceCategory],
                NULLIF(TRIM(s.[Service_Provider]), N'') AS [Service_Provider]
            ) AS raw
            CROSS APPLY (SELECT
                raw.[service_request_id],
                TRY_CONVERT(DATE, raw.[requested_date], 23) AS [requested_date],
                TRY_CONVERT(DATE, raw.[updated_date], 23) AS [updated_date],
                TRY_CONVERT(DATE, raw.[closed_date], 23) AS [closed_date],
                raw.[status_description],
                raw.[service_name],
                raw.[agency_responsible],
                raw.[comm_code],
                raw.[comm_name],
                raw.[location_type],
                TRY_CONVERT(DECIMAL(9,6), raw.[longitude]) AS [longitude],
                TRY_CONVERT(DECIMAL(9,6), raw.[latitude]) AS [latitude],
                TRY_CONVERT(INT, raw.[resolution_days]) AS [resolution_days],
                TRY_CONVERT(INT, raw.[backlog_age_days]) AS [backlog_age_days],
                raw.[SLA_compliant],
                raw.[Community_Status],
                TRY_CONVERT(SMALLINT, raw.[Request_Year]) AS [Request_Year],
                TRY_CONVERT(TINYINT, raw.[Request_Month]) AS [Request_Month],
                TRY_CONVERT(TINYINT, raw.[Request_Quarter]) AS [Request_Quarter],
                TRY_CONVERT(TINYINT, raw.[Request_Week]) AS [Request_Week],
                raw.[Service_Category],
                raw.[Community_and_ServiceCategory],
                raw.[Service_Provider]
            ) AS typed
            WHERE typed.service_request_id IS NOT NULL
              AND raw.requested_date = CONVERT(CHAR(10), typed.requested_date, 23)
              AND (raw.[updated_date] IS NULL OR typed.[updated_date] IS NOT NULL)
              AND (raw.[closed_date] IS NULL OR typed.[closed_date] IS NOT NULL)
              AND (raw.[longitude] IS NULL OR typed.[longitude] IS NOT NULL)
              AND (raw.[latitude] IS NULL OR typed.[latitude] IS NOT NULL)
              AND (raw.[resolution_days] IS NULL OR typed.[resolution_days] IS NOT NULL)
              AND (raw.[backlog_age_days] IS NULL OR typed.[backlog_age_days] IS NOT NULL)
              AND (raw.[Request_Year] IS NULL OR typed.[Request_Year] IS NOT NULL)
              AND (raw.[Request_Month] IS NULL OR typed.[Request_Month] IS NOT NULL)
              AND (raw.[Request_Quarter] IS NULL OR typed.[Request_Quarter] IS NOT NULL)
              AND (raw.[Request_Week] IS NULL OR typed.[Request_Week] IS NOT NULL)
              AND (DATALENGTH(raw.[service_request_id]) <= 100 OR raw.[service_request_id] IS NULL)
              AND (DATALENGTH(raw.[status_description]) <= 200 OR raw.[status_description] IS NULL)
              AND (DATALENGTH(raw.[service_name]) <= 510 OR raw.[service_name] IS NULL)
              AND (DATALENGTH(raw.[agency_responsible]) <= 510 OR raw.[agency_responsible] IS NULL)
              AND (DATALENGTH(raw.[comm_code]) <= 80 OR raw.[comm_code] IS NULL)
              AND (DATALENGTH(raw.[comm_name]) <= 300 OR raw.[comm_name] IS NULL)
              AND (DATALENGTH(raw.[location_type]) <= 200 OR raw.[location_type] IS NULL)
              AND (DATALENGTH(raw.[SLA_compliant]) <= 40 OR raw.[SLA_compliant] IS NULL)
              AND (DATALENGTH(raw.[Community_Status]) <= 60 OR raw.[Community_Status] IS NULL)
              AND (DATALENGTH(raw.[Service_Category]) <= 400 OR raw.[Service_Category] IS NULL)
              AND (DATALENGTH(raw.[Community_and_ServiceCategory]) <= 1000 OR raw.[Community_and_ServiceCategory] IS NULL)
              AND (DATALENGTH(raw.[Service_Provider]) <= 200 OR raw.[Service_Provider] IS NULL)
        ),
        CountedRows AS (
            SELECT *, COUNT(*) OVER (PARTITION BY service_request_id) AS id_count
            FROM ValidRows
        )
        SELECT
            [service_request_id],
            [requested_date],
            [updated_date],
            [closed_date],
            [status_description],
            [service_name],
            [agency_responsible],
            [comm_code],
            [comm_name],
            [location_type],
            [longitude],
            [latitude],
            [resolution_days],
            [backlog_age_days],
            [SLA_compliant],
            [Community_Status],
            [Request_Year],
            [Request_Month],
            [Request_Quarter],
            [Request_Week],
            [Service_Category],
            [Community_and_ServiceCategory],
            [Service_Provider]
        INTO #RequestsToLoad
        FROM CountedRows
        WHERE id_count = 1;

        SET @RowsRejected = @RowsStaged - @@ROWCOUNT;
        IF @RowsRejected = @RowsStaged
            THROW 51004, 'No staged rows passed SQL validation.', 1;

        MERGE dbo.ServiceRequests_Clean WITH (HOLDLOCK) AS t
        USING #RequestsToLoad AS s
        ON t.service_request_id = s.service_request_id
        WHEN MATCHED THEN
            UPDATE SET
                t.[requested_date] = s.[requested_date],
                t.[updated_date] = s.[updated_date],
                t.[closed_date] = s.[closed_date],
                t.[status_description] = s.[status_description],
                t.[service_name] = s.[service_name],
                t.[agency_responsible] = s.[agency_responsible],
                t.[comm_code] = s.[comm_code],
                t.[comm_name] = s.[comm_name],
                t.[location_type] = s.[location_type],
                t.[longitude] = s.[longitude],
                t.[latitude] = s.[latitude],
                t.[resolution_days] = s.[resolution_days],
                t.[backlog_age_days] = s.[backlog_age_days],
                t.[SLA_compliant] = s.[SLA_compliant],
                t.[Community_Status] = s.[Community_Status],
                t.[Request_Year] = s.[Request_Year],
                t.[Request_Month] = s.[Request_Month],
                t.[Request_Quarter] = s.[Request_Quarter],
                t.[Request_Week] = s.[Request_Week],
                t.[Service_Category] = s.[Service_Category],
                t.[Community_and_ServiceCategory] = s.[Community_and_ServiceCategory],
                t.[Service_Provider] = s.[Service_Provider],
                t.loaded_at = @LoadedAt,
                t.source_file = @FileName
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (
                [service_request_id],
                [requested_date],
                [updated_date],
                [closed_date],
                [status_description],
                [service_name],
                [agency_responsible],
                [comm_code],
                [comm_name],
                [location_type],
                [longitude],
                [latitude],
                [resolution_days],
                [backlog_age_days],
                [SLA_compliant],
                [Community_Status],
                [Request_Year],
                [Request_Month],
                [Request_Quarter],
                [Request_Week],
                [Service_Category],
                [Community_and_ServiceCategory],
                [Service_Provider],
                loaded_at,
                source_file
            )
            VALUES (
                s.[service_request_id],
                s.[requested_date],
                s.[updated_date],
                s.[closed_date],
                s.[status_description],
                s.[service_name],
                s.[agency_responsible],
                s.[comm_code],
                s.[comm_name],
                s.[location_type],
                s.[longitude],
                s.[latitude],
                s.[resolution_days],
                s.[backlog_age_days],
                s.[SLA_compliant],
                s.[Community_Status],
                s.[Request_Year],
                s.[Request_Month],
                s.[Request_Quarter],
                s.[Request_Week],
                s.[Service_Category],
                s.[Community_and_ServiceCategory],
                s.[Service_Provider],
                @LoadedAt,
                @FileName
            )
        OUTPUT $action INTO @Actions (action_name);

        UPDATE etl.LoadLog
        SET finished_at = SYSUTCDATETIME(),
            rows_staged = @RowsStaged,
            rows_inserted = (SELECT COUNT(*) FROM @Actions WHERE action_name = N'INSERT'),
            rows_updated = (SELECT COUNT(*) FROM @Actions WHERE action_name = N'UPDATE'),
            rows_rejected = @RowsRejected,
            status = N'Succeeded',
            error_message = NULL
        WHERE pipeline_run = @RunId;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        DECLARE @Message NVARCHAR(4000) = ERROR_MESSAGE();
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;

        UPDATE etl.LoadLog
        SET finished_at = SYSUTCDATETIME(), status = N'Failed', error_message = @Message,
            rows_staged = @RowsStaged, rows_rejected = @RowsRejected
        WHERE pipeline_run = @RunId AND file_name = @FileName AND status <> N'Succeeded';

        THROW;
    END CATCH;
END;

GO
