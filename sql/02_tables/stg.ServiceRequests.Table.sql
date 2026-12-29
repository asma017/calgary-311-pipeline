/****** Object:  Table [stg].[ServiceRequests]    Script Date: 2026-12-28 9:18:40 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [stg].[ServiceRequests](
	[service_request_id] [nvarchar](500) NULL,
	[requested_date] [nvarchar](500) NULL,
	[updated_date] [nvarchar](500) NULL,
	[closed_date] [nvarchar](500) NULL,
	[status_description] [nvarchar](500) NULL,
	[service_name] [nvarchar](500) NULL,
	[agency_responsible] [nvarchar](500) NULL,
	[comm_code] [nvarchar](500) NULL,
	[comm_name] [nvarchar](500) NULL,
	[location_type] [nvarchar](500) NULL,
	[longitude] [nvarchar](500) NULL,
	[latitude] [nvarchar](500) NULL,
	[resolution_days] [nvarchar](500) NULL,
	[backlog_age_days] [nvarchar](500) NULL,
	[SLA_compliant] [nvarchar](500) NULL,
	[Community_Status] [nvarchar](500) NULL,
	[Request_Year] [nvarchar](500) NULL,
	[Request_Month] [nvarchar](500) NULL,
	[Request_Quarter] [nvarchar](500) NULL,
	[Request_Week] [nvarchar](500) NULL,
	[Service_Category] [nvarchar](500) NULL,
	[Community_and_ServiceCategory] [nvarchar](500) NULL,
	[Service_Provider] [nvarchar](500) NULL
) ON [PRIMARY]
GO
