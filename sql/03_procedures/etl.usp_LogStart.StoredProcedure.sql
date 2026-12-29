/****** Object:  StoredProcedure [etl].[usp_LogStart]    Script Date: 2026-12-28 9:18:40 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [etl].[usp_LogStart]
    @RunId NVARCHAR(100),
    @FileName NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    IF DB_NAME() <> N'db311'
        THROW 51000, 'Connect to db311 before running this procedure.', 1;

    INSERT INTO etl.LoadLog (pipeline_run, file_name, status)
    SELECT @RunId, @FileName, N'Running'
    WHERE NOT EXISTS (
        SELECT 1 FROM etl.LoadLog WITH (UPDLOCK, HOLDLOCK)
        WHERE pipeline_run = @RunId
    );
END;

GO
