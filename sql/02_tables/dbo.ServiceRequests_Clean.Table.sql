/****** Object:  Table [dbo].[ServiceRequests_Clean]    Script Date: 2026-12-28 9:18:40 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ServiceRequests_Clean](
	[service_request_id] [nvarchar](50) NOT NULL,
	[requested_date] [date] NOT NULL,
	[updated_date] [date] NULL,
	[closed_date] [date] NULL,
	[status_description] [nvarchar](100) NULL,
	[service_name] [nvarchar](255) NULL,
	[agency_responsible] [nvarchar](255) NULL,
	[comm_code] [nvarchar](40) NULL,
	[comm_name] [nvarchar](150) NULL,
	[location_type] [nvarchar](100) NULL,
	[longitude] [decimal](9, 6) NULL,
	[latitude] [decimal](9, 6) NULL,
	[resolution_days] [int] NULL,
	[backlog_age_days] [int] NULL,
	[SLA_compliant] [nvarchar](20) NULL,
	[Community_Status] [nvarchar](30) NULL,
	[Request_Year] [smallint] NULL,
	[Request_Month] [tinyint] NULL,
	[Request_Quarter] [tinyint] NULL,
	[Request_Week] [tinyint] NULL,
	[Service_Category] [nvarchar](200) NULL,
	[Community_and_ServiceCategory] [nvarchar](500) NULL,
	[Service_Provider] [nvarchar](100) NULL,
	[loaded_at] [datetime2](0) NOT NULL,
	[source_file] [nvarchar](200) NULL,
 CONSTRAINT [PK_ServiceRequests_Clean] PRIMARY KEY CLUSTERED 
(
	[service_request_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[ServiceRequests_Clean] ADD  CONSTRAINT [DF_ServiceRequests_Clean_loaded_at]  DEFAULT (sysutcdatetime()) FOR [loaded_at]
GO
