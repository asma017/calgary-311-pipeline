/****** Object:  StoredProcedure [etl].[usp_LogFail]    Script Date: 2026-12-28 9:18:40 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [etl].[usp_LogFail]
    @RunId NVARCHAR(100),
    @Err NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE etl.LoadLog
    SET finished_at = SYSUTCDATETIME(), status = N'Failed', error_message = @Err
    WHERE pipeline_run = @RunId AND status <> N'Succeeded';
END;

GO
