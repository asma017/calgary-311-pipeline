/****** Object:  Table [etl].[LoadLog]    Script Date: 2026-12-28 9:18:40 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [etl].[LoadLog](
	[log_id] [int] IDENTITY(1,1) NOT NULL,
	[pipeline_run] [nvarchar](100) NOT NULL,
	[file_name] [nvarchar](200) NOT NULL,
	[started_at] [datetime2](0) NOT NULL,
	[finished_at] [datetime2](0) NULL,
	[rows_staged] [int] NULL,
	[rows_inserted] [int] NULL,
	[rows_updated] [int] NULL,
	[rows_rejected] [int] NULL,
	[status] [nvarchar](20) NOT NULL,
	[error_message] [nvarchar](max) NULL,
 CONSTRAINT [PK_LoadLog] PRIMARY KEY CLUSTERED 
(
	[log_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_LoadLog_pipeline_run] UNIQUE NONCLUSTERED 
(
	[pipeline_run] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [etl].[LoadLog] ADD  CONSTRAINT [DF_LoadLog_started_at]  DEFAULT (sysutcdatetime()) FOR [started_at]
GO
