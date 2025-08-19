USE AAD 

GO 
/**** DROP CONSTRAINTS AND INDEXES ****/ 
/**** DROP CONSTRAINTS             ****/
-- Default for start_tran_date
ALTER TABLE [dbo].[t_tran_log] DROP CONSTRAINT [DF__t_tran_lo__start__6B44E613]
GO

-- Default for start_tran_time 
ALTER TABLE [dbo].[t_tran_log] DROP CONSTRAINT [DF__t_tran_lo__start__6C390A4C]
GO

-- Default for end_tran_date
ALTER TABLE [dbo].[t_tran_log] DROP CONSTRAINT [DF__t_tran_lo__end_t__6D2D2E85]
GO

-- Default for end_tran_date
ALTER TABLE [dbo].[t_tran_log] DROP CONSTRAINT [DF__t_tran_lo__end_t__6E2152BE]
GO


/**** DROP INDEXES ****/
-- Uses start_tran_date
DROP INDEX [i_tran_log_lot] ON [dbo].[t_tran_log]
GO

-- Uses start_tran_date and end_tran_date
DROP INDEX [i_tran_log_location_employee] ON [dbo].[t_tran_log]
GO

-- Dependent on end_tran_date
DROP INDEX IF EXISTS [i_tran_log_enddate_type] ON [dbo].[t_tran_log]
GO

-- Dependent on end_tran_date
DROP INDEX IF EXISTS [i_tran_log_control] ON [dbo].[t_tran_log]
GO

-- Dependent on end_tran_date
DROP INDEX IF EXISTS [i_tran_log_end_dt_wh] ON [dbo].[t_tran_log]
GO


-- ALTERING TABLE FROM DATETIME TO DATE AND TIME COLUMNS 

ALTER TABLE [dbo].[t_tran_log]
ALTER COLUMN [start_tran_date] DATE NOT NULL
GO 

ALTER TABLE [dbo].[t_tran_log]
ALTER COLUMN [end_tran_date] DATE NULL 
GO 

ALTER TABLE [dbo].[t_tran_log]
ALTER COLUMN [start_tran_time] TIME NOT NULL
GO 

ALTER TABLE [dbo].[t_tran_log]
ALTER COLUMN [end_tran_time] TIME NULL
GO

/**** RECREATE THE CONSTRAINTS ****/
-- Recreate default for end_start_time
ALTER TABLE [dbo].[t_tran_log] ADD  DEFAULT (N'01/01/1900') FOR [start_tran_date]
GO

-- Recreate default for end_start_time
ALTER TABLE [dbo].[t_tran_log] ADD  DEFAULT (N'00:00:00.000') FOR [start_tran_time]
GO

-- Recreate default for end_tran_date
ALTER TABLE [dbo].[t_tran_log] ADD  DEFAULT (N'01/01/1900') FOR [end_tran_date]
GO

-- Recreate default for end_tran_time
ALTER TABLE [dbo].[t_tran_log] ADD  DEFAULT (N'00:00:00.000') FOR [end_tran_time]
GO

-- Recreates index i_tran_log_lot
CREATE NONCLUSTERED INDEX [i_tran_log_lot] ON [dbo].[t_tran_log]
(
	[tran_type] ASC,
	[wh_id] ASC,
	[item_number] ASC,
	[lot_number] ASC
)
INCLUDE([tran_qty],[start_tran_date]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

-- recreates index i_tran_log_location_employee
CREATE NONCLUSTERED INDEX [i_tran_log_location_employee] ON [dbo].[t_tran_log]
(
	[source_location_id] ASC,
	[employee_id] ASC,
	[tran_type] ASC,
	[start_tran_date] ASC,
	[end_tran_date] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

-- Recreates index with end_tran_date
CREATE NONCLUSTERED INDEX [i_tran_log_enddate_type] ON [dbo].[t_tran_log]
(
	[end_tran_date] ASC,
	[tran_type] ASC,
	[wh_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

-- Recreates index with end_tran_date
CREATE NONCLUSTERED INDEX [i_tran_log_control] ON [dbo].[t_tran_log]
(
	[wh_id] ASC,
	[control_number] ASC,
	[tran_type] ASC,
	[end_tran_date] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

-- Recreates index with end_tran_date
CREATE NONCLUSTERED INDEX [i_tran_log_end_dt_wh] ON [dbo].[t_tran_log]
(
	[end_tran_date] ASC,
	[wh_id] ASC
)
INCLUDE([destination_hu_id],[destination_location_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

-- Recreates index with end_tran_date
CREATE NONCLUSTERED INDEX [i_tran_log_end_dt_wh] ON [dbo].[t_tran_log]
(
	[end_tran_date] ASC,
	[wh_id] ASC
)
INCLUDE([destination_hu_id],[destination_location_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

-- Recreates index with end_tran_date
CREATE NONCLUSTERED INDEX [i_tran_log_end_dt_wh] ON [dbo].[t_tran_log]
(
	[end_tran_date] ASC,
	[wh_id] ASC
)
INCLUDE([destination_hu_id],[destination_location_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

SELECT TOP 100 * FROM dbo.t_tran_log WITH (NOLOCK)