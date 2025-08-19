USE [AAD]
GO

ALTER TABLE [dbo].[t_pick_detail] ADD  CONSTRAINT [PK_Pick_Detail] PRIMARY KEY CLUSTERED 
(
	[pick_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_t_pick_detail_container_id_wh_id_status] ON [dbo].[t_pick_detail]
(
	[container_id] ASC,
	[wh_id] ASC,
	[status] ASC
)
INCLUDE([planned_quantity],[picked_quantity]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

GO

CREATE NONCLUSTERED INDEX [IX_t_pick_detail_item_number_wh_id] ON [dbo].[t_pick_detail]
(
	[item_number] ASC,
	[wh_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

GO

CREATE NONCLUSTERED INDEX [IX_t_pick_detail_order_number_wh_id] ON [dbo].[t_pick_detail]
(
	[order_number] ASC,
	[wh_id] ASC
)
INCLUDE([status],[load_sequence],[cartonization_container_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

GO

CREATE NONCLUSTERED INDEX [IX_t_pick_detail_status_user_assigned_wh_id] ON [dbo].[t_pick_detail]
(
	[status] ASC,
	[user_assigned] ASC,
	[wh_id] ASC
)
INCLUDE([pick_id],[type],[work_type],[item_number],[planned_quantity],[pick_location],[replen_put_loc],[priority]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

GO

CREATE NONCLUSTERED INDEX [IX_t_pick_detail_status_wh_id] ON [dbo].[t_pick_detail]
(
	[status] ASC,
	[wh_id] ASC
)
INCLUDE([pick_id],[order_number],[wave_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

GO

CREATE NONCLUSTERED INDEX [IX_t_pick_detail_uom_work_type_item_number_wh_id_replen_put_loc] ON [dbo].[t_pick_detail]
(
	[uom] ASC,
	[work_type] ASC,
	[item_number] ASC,
	[wh_id] ASC,
	[replen_put_loc] ASC
)
INCLUDE([status]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO



CREATE NONCLUSTERED INDEX [IX_t_pick_detail_wave_id] ON [dbo].[t_pick_detail]
(
	[wave_id] ASC
)
INCLUDE([pick_area]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO


CREATE NONCLUSTERED INDEX [IX_t_pick_detail_wh_id_pallet_batch_id] ON [dbo].[t_pick_detail]
(
	[wh_id] ASC,
	[pallet_batch_id] ASC
)
INCLUDE([order_number],[container_id],[uom],[item_number],[planned_quantity],[picked_quantity]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_t_pick_detail_work_type_wh_id] ON [dbo].[t_pick_detail]
(
	[work_type] ASC,
	[wh_id] ASC
)
INCLUDE([wave_id],[load_sequence],[container_id],[pick_location],[priority],[cartonization_container_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_t_pick_detail_work_type_wh_id_pick_location_status_pallet_batch_id] ON [dbo].[t_pick_detail]
(
	[work_type] ASC,
	[wh_id] ASC,
	[pick_location] ASC,
	[status] ASC,
	[pallet_batch_id] ASC
)
INCLUDE([container_id],[cartonization_container_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [i_pick_detail_cartonization_container_id_wh_id] ON [dbo].[t_pick_detail]
(
	[cartonization_container_id] ASC,
	[wh_id] ASC
)
INCLUDE([work_type],[status],[pick_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [i_pick_detail_informatica] ON [dbo].[t_pick_detail]
(
	[picked_date] ASC
)
INCLUDE([wh_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [i_pick_detail_order_number_wh_id_status] ON [dbo].[t_pick_detail]
(
	[order_number] ASC,
	[wh_id] ASC,
	[status] ASC
)
INCLUDE([pallet_batch_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ATE NONCLUSTERED INDEX [i_pick_detail_pallet_batch_id_wh_id] ON [dbo].[t_pick_detail]
(
	[pallet_batch_id] ASC,
	[wh_id] ASC
)
INCLUDE([order_number],[line_number],[item_number],[picked_quantity],[container_id],[pick_location]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [i_pick_detail_pb_id_work_type_status_wh_id] ON [dbo].[t_pick_detail]
(
	[pallet_batch_id] ASC,
	[work_type] ASC,
	[status] ASC,
	[wh_id] ASC
)
INCLUDE([order_number]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [i_pick_detail_pick_location_work_type_status] ON [dbo].[t_pick_detail]
(
	[pick_location] ASC,
	[work_type] ASC,
	[status] ASC
)
INCLUDE([pick_id],[order_number],[item_number],[uom],[planned_quantity],[picked_quantity],[user_assigned],[pick_area],[wh_id],[allocation_last_ran],[create_date],[priority],[pallet_batch_id],[totenization_container_id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [i_pick_detail_user_wh_type] ON [dbo].[t_pick_detail]
(
	[user_assigned] ASC,
	[wh_id] ASC,
	[type] ASC
)
INCLUDE([work_type]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [i_t_pick_detail_wh_wrktyp_sts] ON [dbo].[t_pick_detail]
(
	[wh_id] ASC,
	[work_type] ASC,
	[status] ASC
)
INCLUDE([order_number],[line_number],[item_number],[planned_quantity]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO