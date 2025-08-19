/***********************************************************************************************************************        
-- Name:  t_pick_detail New index Plan        
-- Database: AAD
-- Tables: t_pick_detail
-- Programmer: Bill Varner 
-- Description: The non-clustered main index (IX_t_pick_detail_main) covers most high-usage join/filter patterns (wh_id, work_type, status).
-- The selected non-clustered indexes each cover a distinct logical access pattern and consolidate coverage for multiple existing indexes.
-- This plan removes at least 13 redundant indexes and balances read performance with maintenance overhead.     
-- 
************************************************************************************************************************        
-- Example Code: How to Run it and parameters passed in
-- 	EXEC usp_my_stored_proc
-- 		@wh_id = 'RW',
-- 		@from_server = '[AZVIHJMSQLWU01].AAD.dbo.',
-- 		@dev_mode = 0,		-- Notes if needed
-- 		@in_debug = 1
-- 
************************************************************************************************************************        
-- Changelog (User / Date / Comments):      
-- 	BMV		7/24/2025	Initial Creation  
************************************************************************************************************************/  
-- DROP CURRENT INDEXES Leaving current index and constraint

DROP INDEX IF EXISTS [IX_t_pick_detail_container_id_wh_id_status] ON [dbo].[t_pick_detail];
GO 
DROP INDEX IF EXISTS [IX_t_pick_detail_item_number_wh_id] ON [dbo].[t_pick_detail];
GO 
DROP INDEX IF EXISTS [IX_t_pick_detail_order_number_wh_id] ON [dbo].[t_pick_detail];
GO 
DROP INDEX IF EXISTS [IX_t_pick_detail_status_user_assigned_wh_id] ON [dbo].[t_pick_detail];
GO 
DROP INDEX IF EXISTS [IX_t_pick_detail_status_wh_id] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [IX_t_pick_detail_uom_work_type_item_number_wh_id_replen_put_loc] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [IX_t_pick_detail_wave_id] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [IX_t_pick_detail_wh_id_pallet_batch_id] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [IX_t_pick_detail_work_type_wh_id] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [IX_t_pick_detail_work_type_wh_id_pick_location_status_pallet_batch_id] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [i_pick_detail_cartonization_container_id_wh_id] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [i_pick_detail_informatica] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [i_pick_detail_order_number_wh_id_status] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [i_pick_detail_pallet_batch_id_wh_id] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [i_pick_detail_pb_id_work_type_status_wh_id] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [i_pick_detail_pick_location_work_type_status] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [i_pick_detail_user_wh_type] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [i_t_pick_detail_wh_wrktyp_sts] ON [dbo].[t_pick_detail];
GO
-- Below here DEV ONLY 
DROP INDEX IF EXISTS [IX_t_pick_detail_status]  ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [IX_t_pick_detail_wh_id_prev_pick_id]   ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [IX_t_pick_detail_wh_id_prev_pick_id] ON [dbo].[t_pick_detail];
GO
DROP INDEX IF EXISTS [IX_t_pick_detail_pick_location_status] ON [dbo].[t_pick_detail];

-- CREATE NEW INDEXES
CREATE NONCLUSTERED INDEX IX_t_pick_detail_main 
ON [dbo].[t_pick_detail] ([pick_id])
INCLUDE ([wh_id], [work_type], [status]);
GO
CREATE NONCLUSTERED INDEX IX_t_pick_detail_order_status 
ON [dbo].[t_pick_detail] ([order_number], [wh_id], [status]) 
INCLUDE ([wave_id], [pallet_batch_id], [container_id], [load_sequence], [cartonization_container_id]);
GO
CREATE NONCLUSTERED INDEX IX_t_pick_detail_location_allocation 
ON [dbo].[t_pick_detail] ([pick_location], [work_type], [status]) 
INCLUDE ([pick_id], [order_number], [item_number], [planned_quantity], [picked_quantity], [user_assigned], [priority]);
GO
CREATE NONCLUSTERED INDEX IX_t_pick_detail_pallet_batch 
ON [dbo].[t_pick_detail] ([pallet_batch_id], [wh_id]) 
INCLUDE ([order_number], [item_number], [container_id], [pick_location], [planned_quantity], [picked_quantity]);
GO
CREATE NONCLUSTERED INDEX IX_t_pick_detail_wave 
ON [dbo].[t_pick_detail] ([wave_id]) 
INCLUDE ([pick_area], [planned_quantity], [picked_quantity], [item_number], [pick_location]);
GO

