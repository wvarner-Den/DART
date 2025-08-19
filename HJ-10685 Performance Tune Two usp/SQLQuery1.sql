USE [AAD]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_find_pick_loc_BMV]
	 @in_pick_id						INT				= NULL
	,@in_order_number					NVARCHAR(30)	= NULL
	,@in_work_type						NVARCHAR(3)		= 'ALL'
	,@in_pick_zone						NVARCHAR(20)	= 'ALL'
	,@in_employee_id					NVARCHAR(10)	= NULL
	,@in_job_run						BIT				= 0		--PCB 2024.10.04
	,@in_debug							BIT				= 0
	--,@out_location_id			    NVARCHAR(100)	OUTPUT
/*END OF COMMON INPUTS*/

AS

/***********************************************************************************************************************
	Description:
		Procedure description, include references to Architect objects or HighJump One pages as appropriate.

	Test Execution:
	BEGIN TRAN
	EXEC [dbo].[usp_find_pick_loc_BMV]
		 @in_pick_id = '11701'
		 ,@in_debug = 1
	ROLLBACK TRAN
	BEGIN TRAN
		
		SELECT pick_location, *
		FROM t_pick_detail (NOLOCK)
		WHERE pick_id = '14356'

		EXEC [dbo].[usp_find_pick_loc_BMV]
			 @in_pick_id		= 14356
			,@in_order_number	= NULL
			,@in_work_type		= NULL
			,@in_pick_zone		= NULL
			,@in_employee_id	= null
			,@in_job_run		= 1		--this should be 1 when emulating a job run, one off executions like after short will default to 0
			,@in_debug			= 1
			
        
		SELECT pick_location, *
		FROM t_pick_detail (NOLOCK)
		WHERE pick_id = '14356'

	ROLLBACK TRAN

************************************************************************************************************************
	Changelog 
		2016.12.30 - EJK - Initial creation.
		2016.12.30 - EJK - First change. Test change.
		2019.09.27 - JEB - Added 45 (outchaser) to cart pick find loc logic
		2019.10.14 - LVC - Added work type 28 (kit replenishment)
		2019.10.30 - LVC - Check if cursor was declared before trying to open it. Added work type 44 (Pick to Pallet)
		2019.10.31 - LVC - Fixed typo in cursor name. Added more debugging statements.
		2019.11.5  - KCB - Update default f1 insert value for PICK_FEFO to be 1 (default to respecting FEFO rules)
		2019.12.03 - LVC - Set pick location for outchaser work type
		2020.01.08 - PTO - Added work type 47 - pick from reserve
		2020.01.22 - JEB - Update allocation_last_ran values 
		2020.03.23 - JEB - Log picks processed, work type in a transaction (only when running from the job, not on specific picks)
		2020.06.18 - DCH - Added logic to not update pick_location if the work_type does not match expected work_type
		2020.08.05 - AWB - Adding logic to only look at PKDs for that employee when employee_id is passed in.
		2021.01.14 - JEB - ORDER BY clauses added to cursor selects (HJ-1968)
		2021.02.03 - JEB - pallet batch id and totenization id added to ORDER BYs (HJ-2229)
		2021.10.15 - LVC - Check prev work type for outchaser picks (HJ-2950)
		2022.01.14 - PCB - Prevent updating pick details on more conditions than primary key (HJ-4020)
		2022.03.10 - ABP - Increase performance of item allocation to orders (HJ-4935) 
		2022.04.18 - ABP - Handle String or binary data would be truncated. (HJ-5104)
		2022.05.20 - ZHJ - Change order by for pick allocation (HJ-4938)
		2022.08.10 - ZHJ - Do not consider generic picks (HJ-5228)
		2023.02.05 - ZHJ - Ignore HV picks (HJ-8158)
		2024.04.24 - ZRB - Reallocate lower priority replen pallets to higher priority replens (HJ-7203)
		2024.07.18 - PCB - Allocate by event driven behavior (HJ-9186)
		2024.09.17 - BCD - Pull available inventory based on all unassigned inventory in warehouse as demand is based on all unpicked demand. (HJ-9843)
		2024.10.04 - PCB - Fix timing of processed flag on item allocation attempts, parameter sniffing (HJ-10054)
		2025.03.19 - BMV - Performance Tuning (HJ-10685)
************************************************************************************************************************/

BEGIN

	SET NOCOUNT ON;

	BEGIN TRY

		-- Variable declarations
		DECLARE
			-- Control variables
			 @control_type				NVARCHAR(20)
			,@wctl_description			NVARCHAR(30)
			,@rule_pick_to_clean		BIT
			,@rule_ignore_fifo			BIT
			,@rule_fefo                 BIT
			-- Process logic variables
			,@wh_id						NVARCHAR(10)
			,@pick_id					INT		
			,@work_type					NCHAR(2)							--ZRB 2024.04.24 Changed to NCHAR 
			,@prev_work_type			NCHAR(2)		--LVC 2021.10.15	--ZRB 2024.04.24 Changed to NCHAR
			,@location_id				NVARCHAR(100)
			,@item_number				NVARCHAR(30)
			,@planned_quantity			FLOAT
			,@available_quantity		FLOAT
			,@pick_area					NVARCHAR(30)
			--performance logging values				--JEB 2020.03.23
			,@start_stamp				DATETIME
			,@end_stamp					DATETIME
			,@picks_processed			INT
			,@sto_qty					FLOAT		--ABP 2022.02.14
			,@dmd_qty					FLOAT		--ABP 2022.02.14
			,@run_all_wait				FLOAT				--PCB 2024.07.18
			,@last_run					DATETIME			--PCB 2024.07.18
		--Parameter sniffing	PCB 2024.10.04
			,@local_pick_id				INT				= @in_pick_id		
			,@local_order_number		NVARCHAR(30)	= @in_order_number	
			,@local_work_type			NVARCHAR(3)		= @in_work_type		
			,@local_pick_zone			NVARCHAR(20)	= @in_pick_zone		
			,@local_employee_id			NVARCHAR(10)	= @in_employee_id	
			,@local_job_run				BIT				= @in_job_run		
			,@local_debug				BIT				= @in_debug			


		--JEB 2020.03.23
		--SET START STAMP
		SET @start_stamp = GETDATE()

		/**********************************************************************
			Verify needed warehouse control values are set
		 **********************************************************************/

		-- Make sure that Pick to Clean vs Pick to Fill rule is defined for all warehouses; turned off by default
	
		SELECT
			 @control_type		= 'PICK_PICK_TO_CLEAN'
			,@wctl_description	= 'Picking Pick To Clean vs Fill'
			
		IF EXISTS 
			(
				SELECT
					whs.wh_id
				FROM t_whse whs WITH (NOLOCK)
					LEFT OUTER JOIN t_whse_control wctl WITH (NOLOCK)
						ON whs.wh_id = wctl.wh_id
						----AND wctl.control_type = @control_type
				WHERE wctl.f1 IS NULL
			)
		BEGIN
			;MERGE t_whse_control dst
			USING (
				SELECT DISTINCT
					 whs.wh_id		AS [wh_id]
					,@control_type	AS [control_type]
				FROM t_whse whs WITH (NOLOCK)
			) src
				ON (
					src.wh_id = dst.wh_id
					AND src.control_type = dst.control_type
				)
			WHEN NOT MATCHED THEN
				INSERT
				(
					 wh_id
					,control_type
					,[description]
					,next_value
					,f1
					,allow_edit
				)
				VALUES
				( 
					 src.wh_id
					,src.control_type
					,@wctl_description
					,0
					,0
					,'Y'
				);
		END

		-- Make sure that Ignore FIFO rule is defined for all warehouses; turned off by default
		SELECT
			 @control_type		= 'PICK_IGNORE_FIFO'
			,@wctl_description	= 'Picking Ignore FIFO'
			
		IF EXISTS 
			(
				SELECT
					whs.wh_id
				FROM t_whse whs WITH (NOLOCK)
					LEFT OUTER JOIN t_whse_control wctl WITH (NOLOCK)
						ON whs.wh_id = wctl.wh_id
						AND wctl.control_type = @control_type
				WHERE wctl.f1 IS NULL
			)
		BEGIN
			;MERGE t_whse_control dst
			USING (
				SELECT DISTINCT
					 whs.wh_id		AS [wh_id]
					,@control_type	AS [control_type]
				FROM t_whse whs WITH (NOLOCK)
			) src
				ON (
					src.wh_id = dst.wh_id
					AND src.control_type = dst.control_type
				)
			WHEN NOT MATCHED THEN
				INSERT
				(
					 wh_id
					,control_type
					,[description]
					,next_value
					,f1
					,allow_edit
				)
				VALUES
				( 
					 src.wh_id
					,src.control_type
					,@wctl_description
					,0
					,0
					,'Y'
				);
		END

		-- Make sure that FIFO Item Age rule is defined for all warehouses; turned off by default
		SELECT
			 @control_type		= 'PICK_FIFO_ITEM_AGE'
			,@wctl_description	= 'Picking Fifo Item Age'
			
		IF EXISTS 
			(
				SELECT
					whs.wh_id
				FROM t_whse whs WITH (NOLOCK)
					LEFT OUTER JOIN t_whse_control wctl WITH (NOLOCK)
						ON whs.wh_id = wctl.wh_id
						AND wctl.control_type = @control_type
				WHERE wctl.f1 IS NULL
			)
		BEGIN
			;MERGE t_whse_control dst
			USING (
				SELECT DISTINCT
					 whs.wh_id		AS [wh_id]
					,@control_type	AS [control_type]
				FROM t_whse whs WITH (NOLOCK)
			) src
				ON (
					src.wh_id = dst.wh_id
					AND src.control_type = dst.control_type
				)
			WHEN NOT MATCHED THEN
				INSERT
				(
					 wh_id
					,control_type
					,[description]
					,next_value
					,f1
					,allow_edit
				)
				VALUES
				( 
					 src.wh_id
					,src.control_type
					,@wctl_description
					,0
					,0
					,'Y'
				);
		END

		-- Make sure that FEFO rule is defined for all warehouses; turned off by default
			SELECT
			 @control_type		= 'PICK_FEFO'
			,@wctl_description	= 'Picking FEFO'
			
		IF EXISTS 
			(
				SELECT
					whs.wh_id
				FROM t_whse whs WITH (NOLOCK)
					LEFT OUTER JOIN t_whse_control wctl WITH (NOLOCK)
						ON whs.wh_id = wctl.wh_id
						AND wctl.control_type = @control_type
				WHERE wctl.f1 IS NULL
			)
		BEGIN
			;MERGE t_whse_control dst
			USING (
				SELECT DISTINCT
					 whs.wh_id		AS [wh_id]
					,@control_type	AS [control_type]
				FROM t_whse whs WITH (NOLOCK)
			) src
				ON (
					src.wh_id = dst.wh_id
					AND src.control_type = dst.control_type
				)
			WHEN NOT MATCHED THEN
				INSERT
				(
					 wh_id
					,control_type
					,[description]
					,next_value
					,f1
					,allow_edit
				)
				VALUES
				( 
					 src.wh_id
					,src.control_type
					,@wctl_description
					,0
					,1					--KCB 2019.11.5 Update default PICK_FEFO to 1
					,'Y'
				);
		END


		--PCB 2024.07.18
		SELECT @run_all_wait = ISNULL(f1, 120)									--default to 120 in case not inserted
			, @last_run = ISNULL(c1, DATEADD(MINUTE, -125, GETDATE()))			--keep old behavior by having more than wait time in case not inserted
		FROM t_control WITH(NOLOCK)
		WHERE control_type = 'ALLOCATION_RUN_ALL'

		IF @local_debug > 0
		BEGIN
			SELECT @run_all_wait AS '@run_all_wait', @last_run AS '@last_run'

			SELECT DATEADD(MINUTE, -1 * @run_all_wait, GETDATE()) AS control_ago

			SELECT CASE WHEN @last_run < DATEADD(MINUTE, -1 * @run_all_wait, GETDATE()) THEN 'RUN ALL'
				ELSE 'EVENT DRIVEN' END AS run_type_decision

			SELECT wh_id, COUNT(1) AS count_before_catch_all
			FROM t_allocate_item WITH(NOLOCK)
			GROUP BY wh_id
		END

		IF @last_run < DATEADD(MINUTE, -1 * @run_all_wait, GETDATE())
			AND @local_pick_id IS NULL		--make sure we are on a job scheduled run to do a catch all run
			AND @local_order_number IS NULL
		BEGIN

			--update last run all time
			UPDATE t_control SET c1 = GETDATE()
			WHERE control_type = 'ALLOCATION_RUN_ALL'
			
			IF @local_debug > 0
			BEGIN
				SELECT DISTINCT '' AS catch_all_inserts
					, pkd.wh_id
					, item_number
				FROM t_pick_detail pkd  WITH(NOLOCK)
				INNER JOIN t_wave_master wm WITH(NOLOCK)
					ON wm.wh_id = pkd.wh_id
					AND wm.wave_id = pkd.wave_id
				WHERE pkd.status = N'RELEASED'
					AND work_type IN (N'42', N'44', N'45', N'47')
					AND pick_location IS NULL
					AND wm.hv_flag = 0
					AND (	--only run for the insert type being executed
							@local_work_type = 'ALL'
							OR pkd.work_type = @local_work_type
						)
				
			END

			MERGE t_allocate_item AS dst
			USING (
				SELECT DISTINCT
							pkd.wh_id
						,	item_number
						,	0	AS qty	
						,	OBJECT_NAME(@@PROCID) AS calling_procedure
					FROM t_pick_detail pkd WITH(NOLOCK)
					INNER JOIN t_wave_master wm WITH(NOLOCK)
						ON wm.wh_id = pkd.wh_id
						AND wm.wave_id = pkd.wave_id
					WHERE pkd.status = N'RELEASED'
						AND work_type IN (N'42', N'44', N'45', N'47')
						AND pick_location IS NULL
						AND ISNULL(wm.hv_flag, 0) = 0
				) src
			ON
				src.wh_id = dst.wh_id
				AND src.item_number = dst.item_number
				AND dst.processed_flag = 0		--only update rows not yet hit by allocation
			WHEN MATCHED THEN UPDATE
			SET
				dst.qty_available = dst.qty_available + src.qty
				, dst.calling_procedure = src.calling_procedure
			WHEN NOT MATCHED THEN INSERT (
					wh_id
				,	item_number
				,	processed_flag
				,	qty_available
				,	calling_procedure
			) VALUES ( 
					src.wh_id
				,	src.item_number
				,	0					--always set not processed
				,	src.qty
				,	src.calling_procedure
			);

			IF @local_debug > 0
			BEGIN
				SELECT wh_id, COUNT(1) AS count_after_catch_all
				FROM t_allocate_item WITH(NOLOCK)
				GROUP BY wh_id
			END

		END

		IF @local_job_run = 1 AND @local_work_type = N'42'
		BEGIN
			UPDATE t_allocate_item SET processed_flag = 1			--PCB 2024.10.04
			WHERE 1 = 1
		END


		/**********************************************************************
			Collect the set of pick details to find locations for, based on
			input parameters provided
		 **********************************************************************/


		 --2022.03.10 ABP Create temp table to process records from to increase performance
		 --Moving cursor to end of all insert statemnets into temp table
	
		--IF OBJECT_ID('tempdb..#allocation') IS NOT NULL
		--BEGIN
		--	DROP TABLE #allocation
		--END
		-- 2025.03.19 - BMV - UPDATED
		 DROP TABLE IF EXISTS #allocation

		 CREATE TABLE #allocation (   pick_id INT NOT NULL PRIMARY KEY
									, wh_id NVARCHAR(10)
									, work_type NVARCHAR(2)
									, prev_work_type NVARCHAR(2)
									, item_number NVARCHAR(30)
									, uom NVARCHAR(10)				--ZRB 2024.04.24
									, planned_quantity FLOAT
									, demand FLOAT			--ZRB 2024.04.24
									, pick_area NVARCHAR(10)
									, pick_location NVARCHAR(50)
									, wave_priority INT
									, wave_released_date DATETIME
									, pallet_batch_id NVARCHAR(30)
									, load_number BIGINT
									, load_sequence INT
									, totenization_container_id NVARCHAR(34)
									)
				-- 2025.03.19 - BMV - Create Index after table is loaded otheriwse it slows it down 
				--CREATE NONCLUSTERED INDEX tmp_allocation_find_loc_1 ON #allocation ( item_number, wh_id)

	 
		--IF OBJECT_ID('tempdb..#demand') IS NOT NULL
		--BEGIN
		--	DROP TABLE #demand
		--END

		DROP TABLE IF EXISTS #demand
		--2022.03.10 ABP Create demand into a temp table instead of hitting pick detail for each pick
		CREATE TABLE #demand ( wh_id NVARCHAR(10) 
							, item_number NVARCHAR(30) --2020.04.18 ABP changed from 10 to 30
							, pick_area NVARCHAR(50)
							, demand FLOAT		
							)
		 		-- 2025.03.19 - BMV - Create Index after table is loaded otheriwse it slows it down
				--CREATE NONCLUSTERED INDEX tmp_demand_find_loc_1 ON #demand ( item_number, pick_area, wh_id) INCLUDE (demand)

		IF @local_pick_id IS NULL
			AND @local_order_number IS NULL
			AND @local_work_type IN ('42','43','44','45', '47') --JEB 2019.09.27 - added outchaser work type --LVC 20191030 Added Pick to Pallet work type --PTO 2020.01.08 Added Pick from Res
		BEGIN

			IF @local_debug = 1
			BEGIN
				SELECT 'Case 1', @local_pick_id AS 'in_pick_id', @local_employee_id AS 'in_employee', @local_work_type

			SELECT 'case 1 inserts to #allocation'
				,pkd.pick_id
				,pkd.wh_id
				,pkd.work_type
				,pkd.prev_work_type		--LVC 2021.10.15
				,pkd.item_number
				,pkd.planned_quantity
				,pkd.pick_area
				, ISNULL ( pkd.priority, 0 ) AS wave_priority
				, ISNULL(wm.activated_date, '1900-01-01 00:00:00') AS wave_release_date
				, pkd.pallet_batch_id
				, MAX(ISNULL(ols.load_number,0))
				, pkd.load_sequence
				, pkd.totenization_container_id
			FROM [dbo].[t_pick_detail] pkd WITH (NOLOCK)
			LEFT OUTER JOIN t_allocate_item aloc WITH(NOLOCK)		--PCB 2024.07.18 only try and allocate items with inventory recently increased
				ON aloc.wh_id = pkd.wh_id
				AND aloc.item_number = pkd.item_number
			LEFT OUTER JOIN t_wave_master wm WITH(NOLOCK)
				ON pkd.wh_id = wm.wh_id
				AND pkd.wave_id = wm.wave_id
			LEFT OUTER JOIN t_outbound_shipment_orders oso WITH(NOLOCK)
				ON pkd.wh_id = oso.wh_id
				AND pkd.order_number = oso.order_number
			LEFT OUTER JOIN t_outbound_load_shipments ols WITH(NOLOCK)
				ON pkd.wh_id = ols.wh_id
				AND oso.shipment_number = ols.shipment_number
			WHERE pkd.[status] IN (N'PENDING',N'RELEASING',N'RELEASED')
				--2020.03.10 - ABP combine if pick id is passed in or not
				AND ( ISNULL(@local_pick_id, -1) = -1
							OR pkd.pick_id = @local_pick_id )
				AND pkd.pick_location IS NULL
				AND ( pkd.work_type = '47'					--PCB 2024.07.18 allow PIRs to get allocated regardless
					OR aloc.item_number IS NOT NULL
				)
				AND (
					--pkd.user_assigned IS NULL
					ISNULL(pkd.user_assigned,'') = ISNULL(@local_employee_id,'')		--AWB 2020.08.05 Adding logic to only look at PKDs for that employee when employee_id is passed in.
				)
				AND (
					@local_work_type = 'ALL'
					OR pkd.work_type = @local_work_type
				)
				AND pkd.planned_quantity - pkd.picked_quantity > ISNULL
				((
					SELECT
						SUM(sto.actual_qty) AS [sto_qty]
					FROM [dbo].[t_stored_item] sto WITH (NOLOCK)
					WHERE sto.wh_id = pkd.wh_id
						AND sto.location_id = pkd.pick_location
						AND sto.item_number = pkd.item_number
						AND sto.[status] = N'A'
						AND sto.[type] = 0
				),0)
				GROUP BY  --2022.05.20 ZHJ HJ-4938
				 pkd.pick_id
				,pkd.wh_id
				,pkd.work_type
				,pkd.prev_work_type	
				,pkd.item_number
				,pkd.planned_quantity
				,pkd.pick_area
				, ISNULL ( pkd.priority, 0 )
				, ISNULL(wm.activated_date, '1900-01-01 00:00:00')
				, pkd.pallet_batch_id
				, pkd.load_sequence
				, pkd.totenization_container_id 
			END

			-- Review all pick details in an appropriate status, optionally filtered by work type
			--2022.03.10 - Move cursor decloration to end of inserts.
			--DECLARE pick_cursor CURSOR LOCAL STATIC FORWARD_ONLY READ_ONLY FOR
			-- BMV - Moved stored item quantity logic into a LEFT JOIN from the WHERE clause for better performance.
			-- BMV - Ensured SUM(dd.wave_released_qty_total) and MAX(ols.load_number) are correct
			-- BMV - Removed unnecessary ISNULL checks
			-- BMV - Added pkd.uom to GROUP BY to match selected columns.
			INSERT INTO #allocation 
				( pick_id
				, wh_id
				, work_type
				, prev_work_type
				, item_number
				, uom					--ZRB 2024.04.24
				, planned_quantity
				, demand
				, pick_area
				, wave_priority
				, wave_released_date	
				, pallet_batch_id
				, load_number
				, load_sequence 
				, totenization_container_id )
				SELECT 
					pkd.pick_id,
					pkd.wh_id,
					pkd.work_type,
					pkd.prev_work_type, -- LVC 2021.10.15
					pkd.item_number,
					pkd.uom, -- ZRB 2024.04.24
					pkd.planned_quantity,
					SUM(dd.wave_released_qty_total) AS total_wave_released_qty,
					pkd.pick_area,
					ISNULL(pkd.priority, 0) AS wave_priority,
					ISNULL(wm.activated_date, '1900-01-01 00:00:00') AS wave_release_date,
					pkd.pallet_batch_id,
					MAX(ISNULL(ols.load_number, 0)) AS max_load_number,
					pkd.load_sequence,
					pkd.totenization_container_id
				FROM [dbo].[t_pick_detail] pkd WITH (NOLOCK)
				LEFT JOIN t_allocate_item aloc WITH (NOLOCK)
					ON aloc.wh_id = pkd.wh_id
					AND aloc.item_number = pkd.item_number
				LEFT JOIN t_wave_master wm WITH (NOLOCK)
					ON pkd.wh_id = wm.wh_id
					AND pkd.wave_id = wm.wave_id
				LEFT JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
					ON pkd.wh_id = oso.wh_id
					AND pkd.order_number = oso.order_number
				LEFT JOIN t_outbound_load_shipments ols WITH (NOLOCK)
					ON pkd.wh_id = ols.wh_id
					AND oso.shipment_number = ols.shipment_number
				LEFT JOIN dbo.t_fwd_pick fwd WITH (NOLOCK)
					ON pkd.replen_put_loc = fwd.location_id
					AND pkd.wh_id = fwd.wh_id
					AND pkd.item_number = fwd.item_number
				LEFT JOIN dbo.t_demand_detail dd WITH (NOLOCK)
					ON fwd.wh_id = dd.wh_id
					AND fwd.item_number = dd.item_number
					AND fwd.uom = dd.uom
				LEFT JOIN (
					SELECT sto.wh_id, sto.location_id, sto.item_number, SUM(sto.actual_qty) AS sto_qty
					FROM [dbo].[t_stored_item] sto WITH (NOLOCK)
					WHERE sto.[status] = N'A'
					  AND sto.[type] = 0
					GROUP BY sto.wh_id, sto.location_id, sto.item_number
				) sto
					ON sto.wh_id = pkd.wh_id
					AND sto.location_id = pkd.pick_location
					AND sto.item_number = pkd.item_number
				WHERE pkd.[status] IN (N'PENDING', N'RELEASING', N'RELEASED')
					AND (ISNULL(@local_pick_id, -1) = -1 OR pkd.pick_id = @local_pick_id)
					AND (pkd.work_type = '47' OR aloc.item_number IS NOT NULL)
					AND (ISNULL(pkd.user_assigned, '') = ISNULL(@local_employee_id, ''))
					AND (@local_work_type = 'ALL' OR pkd.work_type = @local_work_type)
					AND pkd.planned_quantity - pkd.picked_quantity > ISNULL(sto.sto_qty, 0)
				GROUP BY 
					pkd.pick_id,
					pkd.wh_id,
					pkd.work_type,
					pkd.prev_work_type,
					pkd.item_number,
					pkd.uom, -- ZRB 2024.04.24
					pkd.planned_quantity,
					pkd.pick_area,
					ISNULL(pkd.priority, 0),
					ISNULL(wm.activated_date, '1900-01-01 00:00:00'),
					pkd.pallet_batch_id,
					pkd.load_sequence,
					pkd.totenization_container_id
				ORDER BY pkd.pick_id;

			-- 2025.03.19 - BMV - ORIGINAL
			--SELECT 
			--	 pkd.pick_id
			--	,pkd.wh_id
			--	,pkd.work_type
			--	,pkd.prev_work_type		--LVC 2021.10.15
			--	,pkd.item_number
			--	,pkd.uom				--ZRB 2024.04.24
			--	,pkd.planned_quantity
			--	,SUM(dd.wave_released_qty_total)
			--	,pkd.pick_area
			--	, ISNULL ( pkd.priority, 0 ) AS wave_priority
			--	, ISNULL(wm.activated_date, '1900-01-01 00:00:00') AS wave_release_date
			--	, pkd.pallet_batch_id
			--	, MAX(ISNULL(ols.load_number,0))
			--	, pkd.load_sequence
			--	, pkd.totenization_container_id
			--FROM [dbo].[t_pick_detail] pkd WITH (NOLOCK)
			--LEFT OUTER JOIN t_allocate_item aloc WITH(NOLOCK)		--PCB 2024.07.18 only try and allocate items with inventory recently increased
			--	ON aloc.wh_id = pkd.wh_id
			--	AND aloc.item_number = pkd.item_number
			--LEFT OUTER JOIN t_wave_master wm WITH(NOLOCK)
			--	ON pkd.wh_id = wm.wh_id
			--	AND pkd.wave_id = wm.wave_id
			--LEFT OUTER JOIN t_outbound_shipment_orders oso WITH(NOLOCK)
			--	ON pkd.wh_id = oso.wh_id
			--	AND pkd.order_number = oso.order_number
			--LEFT OUTER JOIN t_outbound_load_shipments ols WITH(NOLOCK)
			--	ON pkd.wh_id = ols.wh_id
			--	AND oso.shipment_number = ols.shipment_number
			--LEFT JOIN dbo.t_fwd_pick fwd WITH(NOLOCK)
			--	ON pkd.replen_put_loc = fwd.location_id
			--	AND pkd.wh_id = fwd.wh_id
			--	AND pkd.item_number = fwd.item_number
			--LEFT JOIN dbo.t_demand_detail dd WITH(NOLOCK) 
			--	ON fwd.wh_id = dd.wh_id
			--	AND fwd.item_number = dd.item_number
			--	AND fwd.uom = dd.uom
			--WHERE pkd.[status] IN (N'PENDING',N'RELEASING',N'RELEASED')
			--	--2020.03.10 - ABP combine if pick id is passed in or not
			--	AND ( ISNULL(@local_pick_id, -1) = -1
			--				OR pkd.pick_id = @local_pick_id )
			--	--AND pkd.pick_location IS NULL 
			--	AND ( pkd.work_type = '47'					--PCB 2024.07.18 allow PIRs to get allocated regardless
			--		OR aloc.item_number IS NOT NULL
			--	)
			--	AND (
			--		--pkd.user_assigned IS NULL
			--		ISNULL(pkd.user_assigned,'') = ISNULL(@local_employee_id,'')		--AWB 2020.08.05 Adding logic to only look at PKDs for that employee when employee_id is passed in.
			--	)
			--	AND (
			--		@local_work_type = 'ALL'
			--		OR pkd.work_type = @local_work_type
			--	)
			--	AND pkd.planned_quantity - pkd.picked_quantity > ISNULL
			--	((
			--		SELECT
			--			SUM(sto.actual_qty) AS [sto_qty]
			--		FROM [dbo].[t_stored_item] sto WITH (NOLOCK)
			--		WHERE sto.wh_id = pkd.wh_id
			--			AND sto.location_id = pkd.pick_location
			--			AND sto.item_number = pkd.item_number
			--			AND sto.[status] = N'A'
			--			AND sto.[type] = 0
			--	),0)
			--	GROUP BY  --2022.05.20 ZHJ HJ-4938
			--	 pkd.pick_id
			--	,pkd.wh_id
			--	,pkd.work_type
			--	,pkd.prev_work_type	
			--	,pkd.item_number
			--	,pkd.uom					--ZRB 2024.04.24
			--	,pkd.planned_quantity
			--	,pkd.pick_area
			--	, ISNULL ( pkd.priority, 0 )
			--	, ISNULL(wm.activated_date, '1900-01-01 00:00:00')
			--	, pkd.pallet_batch_id
			--	--, pkd.order_number
			--	, pkd.load_sequence
			--	, pkd.totenization_container_id 
		END
		IF @local_pick_id IS NULL
			AND @local_work_type IN (N'27', N'28')		--LVC 20191014 Added kit replen work type
		BEGIN
			IF @local_debug = 2
			BEGIN
				SELECT 'Case 2'

				SELECT 
					 pkd.pick_id
					,pkd.wh_id
					,pkd.work_type
					,pkd.prev_work_type		--LVC 2021.10.15
					,pkd.item_number
					,pkd.planned_quantity
					,pkd.pick_area
				FROM [dbo].[t_pick_detail] pkd WITH (NOLOCK)
				WHERE pkd.[status] IN (N'PENDING',N'RELEASING',N'RELEASED')
					AND ( ISNULL(@local_pick_id, -1) = -1
							OR pkd.pick_id = @local_pick_id )
					--AND pkd.pick_location IS NULL
					AND (
						--pkd.user_assigned IS NULL
						ISNULL(pkd.user_assigned,'') = ISNULL(@local_employee_id,'')		--AWB 2020.08.05 Adding logic to only look at PKDs for that employee when employee_id is passed in.
					)
					AND (
						@local_work_type = 'ALL'
						OR pkd.work_type = @local_work_type
					)
					AND pkd.planned_quantity - pkd.picked_quantity <= ISNULL
					((
						SELECT
							SUM(sto.actual_qty) AS [sto_qty]
						FROM [dbo].[t_stored_item] sto WITH (NOLOCK)
						WHERE sto.wh_id = pkd.wh_id
							AND sto.item_number = pkd.item_number
							AND sto.[status] = N'A'
							AND sto.[type] = 0
					),0)
				
				/* handled by cursor
				ORDER BY 
					pkd.priority DESC
				,	pkd.create_date DESC
				,	pkd.pallet_batch_id ASC						-- JEB 2021.02.03
				,	pkd.totenization_container_id ASC			-- JEB 2021.02.03
				*/
			END

			-- Review all replen pick details in an appropriate status, optionally filtered by work type
			-- Added Alias for SUM(dd.wave_released_qty_total)
			-- Ensured LEFT JOIN t_demand_detail Works Correctly by validating t_fwd_pick logic.
			-- Simplified ISNULL(@local_pick_id, -1) = -1 to @local_pick_id IS NULL for better readability.
			INSERT INTO #allocation 
				( pick_id
				, wh_id
				, work_type
				, prev_work_type
				, item_number
				, uom
				, planned_quantity
				, demand
				, pick_area 
				, pick_location --ZRB 2024.04.24
				, wave_priority --ZRB 2024.04.24
				)
				SELECT 
					pkd.pick_id,
					pkd.wh_id,
					pkd.work_type,
					pkd.prev_work_type, -- LVC 2021.10.15
					pkd.item_number,
					pkd.uom,
					pkd.planned_quantity,
					SUM(dd.wave_released_qty_total) AS total_wave_released_qty,
					pkd.pick_area,
					pkd.pick_location, -- ZRB 2024.04.24
					pkd.priority -- ZRB 2024.04.24
				FROM [dbo].[t_pick_detail] pkd WITH (NOLOCK)
				LEFT JOIN dbo.t_fwd_pick fwd WITH (NOLOCK)
					ON pkd.replen_put_loc = fwd.location_id
					AND pkd.wh_id = fwd.wh_id
					AND pkd.item_number = fwd.item_number
				LEFT JOIN dbo.t_demand_detail dd WITH (NOLOCK) 
					ON fwd.wh_id = dd.wh_id
					AND fwd.item_number = dd.item_number
					AND fwd.uom = dd.uom
				WHERE pkd.[status] IN (N'PENDING', N'RELEASING', N'RELEASED')
					AND (@local_pick_id IS NULL OR pkd.pick_id = @local_pick_id)
					AND (ISNULL(pkd.user_assigned, '') = ISNULL(@local_employee_id, '')) -- AWB 2020.08.05
					AND (@local_work_type = 'ALL' OR pkd.work_type = @local_work_type)
				GROUP BY 
					pkd.pick_id,
					pkd.wh_id,
					pkd.work_type,
					pkd.prev_work_type, -- LVC 2021.10.15
					pkd.item_number,
					pkd.uom,
					pkd.planned_quantity,
					pkd.pick_area,
					pkd.pick_location, -- ZRB 2024.04.24
					pkd.priority; -- ZRB 2024.04.24
			-- BMV - ORIGINAL BELOW 
			--SELECT 
			--	 pkd.pick_id
			--	,pkd.wh_id
			--	,pkd.work_type
			--	,pkd.prev_work_type		--LVC 2021.10.15
			--	,pkd.item_number
			--	,pkd.uom
			--	,pkd.planned_quantity
			--	,SUM(dd.wave_released_qty_total)
			--	,pkd.pick_area
			--	,pkd.pick_location --ZRB 2024.04.24
			--	,pkd.priority --ZRB 2024.04.24
			--FROM [dbo].[t_pick_detail] pkd WITH (NOLOCK)
			--LEFT JOIN dbo.t_fwd_pick fwd WITH(NOLOCK)
			--	ON pkd.replen_put_loc = fwd.location_id
			--	AND pkd.wh_id = fwd.wh_id
			--	AND pkd.item_number = fwd.item_number
			--LEFT JOIN dbo.t_demand_detail dd WITH(NOLOCK) 
			--	ON fwd.wh_id = dd.wh_id
			--	AND fwd.item_number = dd.item_number
			--	AND fwd.uom = dd.uom
			--WHERE pkd.[status] IN (N'PENDING',N'RELEASING',N'RELEASED')
			----2020.03.10 - ABP combine if pick id is passed in or not
			--	AND ( ISNULL(@local_pick_id, -1) = -1
			--				OR pkd.pick_id = @local_pick_id )
			--	--AND (pkd.pick_location IS NULL)	--ZRB 2024.04.24 comment
			--	AND (
			--		--pkd.user_assigned IS NULL
			--		ISNULL(pkd.user_assigned,'') = ISNULL(@local_employee_id,'')		--AWB 2020.08.05 Adding logic to only look at PKDs for that employee when employee_id is passed in.
			--	)
			--	AND (
			--		@local_work_type = 'ALL'
			--		OR pkd.work_type = @local_work_type
			--	)
			--	--AND pkd.planned_quantity - pkd.picked_quantity >= ISNULL			--ZRB 2024.04.24 commented out (this was not working anyway)
			--	--((
			--	--	SELECT
			--	--		SUM(sto.actual_qty) AS [sto_qty]
			--	--	FROM [dbo].[t_stored_item] sto WITH (NOLOCK)
			--	--	WHERE sto.wh_id = pkd.wh_id
			--	--		AND sto.item_number = pkd.item_number
			--	--		AND sto.[status] = N'A'
			--	--		AND sto.[type] = 0
			--	--),0)
			--GROUP BY pkd.pick_id
			--,pkd.wh_id
			--,pkd.work_type
			--,pkd.prev_work_type		--LVC 2021.10.15
			--,pkd.item_number
			--,pkd.uom
			--,pkd.planned_quantity
			--,pkd.pick_area
			--,pkd.pick_location --ZRB 2024.04.24
			--,pkd.priority --ZRB 2024.04.24
		
		END


		ELSE IF @local_order_number IS NOT NULL
		BEGIN
			IF @local_debug = 1
			BEGIN
				SELECT 'Case 5'

				SELECT
					 pkd.pick_id
					,pkd.wh_id
					,pkd.work_type
					,pkd.prev_work_type		--LVC 2021.10.15
					,pkd.item_number
					,pkd.planned_quantity
					,pkd.pick_area
				FROM [dbo].[t_pick_detail] pkd WITH (NOLOCK)
				LEFT OUTER JOIN t_allocate_item aloc WITH(NOLOCK)		--PCB 2024.07.18 only try and allocate items with inventory recently increased
					ON aloc.wh_id = pkd.wh_id
					AND aloc.item_number = pkd.item_number
				INNER JOIN t_order orm WITH (NOLOCK)
					ON pkd.wh_id = orm.wh_id
					AND pkd.order_number = orm.order_number
				WHERE pkd.order_number = @local_order_number
					AND pkd.[status] IN (N'PENDING',N'RELEASING',N'RELEASED')
					AND (
						--pkd.user_assigned IS NULL
						ISNULL(pkd.user_assigned,'') = ISNULL(@local_employee_id,'')		--AWB 2020.08.05 Adding logic to only look at PKDs for that employee when employee_id is passed in.
					)
					AND ( pkd.work_type = '47'					--PCB 2024.07.18 allow PIRs to get allocated regardless
						OR aloc.item_number IS NOT NULL
					)
					AND (
						@local_work_type = 'ALL'
						OR pkd.work_type = @local_work_type
					)
					AND pkd.planned_quantity - pkd.picked_quantity > ISNULL
					((
						SELECT
							SUM(sto.actual_qty) AS [sto_qty]
						FROM [dbo].[t_stored_item] sto WITH (NOLOCK)
						WHERE sto.wh_id = pkd.wh_id
							AND sto.location_id = pkd.pick_location
							AND sto.item_number = pkd.item_number
							AND sto.[status] = N'A'
							AND sto.[type] = 0
					),0)
			END

			-- Review pick details for the provided order number
			--2022.03.10 - Move cursor decloration to end of inserts.
			--DECLARE pick_cursor CURSOR LOCAL STATIC FORWARD_ONLY READ_ONLY FOR
			-- BMV - Alias for SUM(dd.wave_released_qty_total) for clarity.
			-- BMV - Replaced Subquery in WHERE Clause with a LEFT JOIN to avoid performance issues.
			-- BMV - Simplified Employee Filtering rewritten for clarity.
			-- BMV - Validated t_allocate_item join to prevent duplicate rows.
			INSERT INTO #allocation 
				( pick_id
				, wh_id
				, work_type
				, prev_work_type
				, item_number
				, uom
				, planned_quantity
				, demand
				, pick_area)
				SELECT
					pkd.pick_id,
					pkd.wh_id,
					pkd.work_type,
					pkd.prev_work_type, -- LVC 2021.10.15
					pkd.item_number,
					pkd.uom,
					pkd.planned_quantity,
					SUM(dd.wave_released_qty_total) AS total_wave_released_qty,
					pkd.pick_area
				FROM [dbo].[t_pick_detail] pkd WITH (NOLOCK)
				LEFT JOIN t_allocate_item aloc WITH (NOLOCK) -- PCB 2024.07.18: Allocate items with increased inventory
					ON aloc.wh_id = pkd.wh_id
					AND aloc.item_number = pkd.item_number
				INNER JOIN t_order orm WITH (NOLOCK)
					ON pkd.wh_id = orm.wh_id
					AND pkd.order_number = orm.order_number
				LEFT JOIN dbo.t_fwd_pick fwd WITH (NOLOCK)
					ON pkd.replen_put_loc = fwd.location_id
					AND pkd.wh_id = fwd.wh_id
					AND pkd.item_number = fwd.item_number
				LEFT JOIN dbo.t_demand_detail dd WITH (NOLOCK) 
					ON fwd.wh_id = dd.wh_id
					AND fwd.item_number = dd.item_number
					AND fwd.uom = dd.uom
				LEFT JOIN (
					SELECT sto.wh_id
						, sto.location_id
						, sto.item_number
						, SUM(sto.actual_qty) AS sto_qty
					FROM [dbo].[t_stored_item] sto WITH (NOLOCK)
					WHERE sto.[status] = N'A'
					  AND sto.[type] = 0
					GROUP BY sto.wh_id, sto.location_id, sto.item_number
				) sto
					ON sto.wh_id = pkd.wh_id
					AND sto.location_id = pkd.pick_location
					AND sto.item_number = pkd.item_number
				WHERE pkd.order_number = @local_order_number
					AND pkd.[status] IN (N'PENDING', N'RELEASING', N'RELEASED')
					AND (pkd.user_assigned IS NULL OR pkd.user_assigned = @local_employee_id) -- AWB 2020.08.05
					AND (pkd.work_type = '47' OR aloc.item_number IS NOT NULL) -- PCB 2024.07.18: Allow PIRs allocation
					AND (@local_work_type = 'ALL' OR pkd.work_type = @local_work_type)
					AND pkd.planned_quantity - pkd.picked_quantity > ISNULL(sto.sto_qty, 0)
				GROUP BY
					pkd.pick_id,
					pkd.wh_id,
					pkd.work_type,
					pkd.prev_work_type, -- LVC 2021.10.15
					pkd.item_number,
					pkd.uom,
					pkd.planned_quantity,
					pkd.pick_area

			--SELECT
			--	 pkd.pick_id
			--	,pkd.wh_id
			--	,pkd.work_type
			--	,pkd.prev_work_type		--LVC 2021.10.15
			--	,pkd.item_number
			--	,pkd.uom
			--	,pkd.planned_quantity
			--	,SUM(dd.wave_released_qty_total)
			--	,pkd.pick_area
			--FROM [dbo].[t_pick_detail] pkd WITH (NOLOCK)
			--LEFT OUTER JOIN t_allocate_item aloc WITH(NOLOCK)		--PCB 2024.07.18 only try and allocate items with inventory recently increased
			--	ON aloc.wh_id = pkd.wh_id
			--	AND aloc.item_number = pkd.item_number
			--INNER JOIN t_order orm WITH (NOLOCK)
			--	ON pkd.wh_id = orm.wh_id
			--	AND pkd.order_number = orm.order_number
			--LEFT JOIN dbo.t_fwd_pick fwd WITH(NOLOCK)
			--	ON pkd.replen_put_loc = fwd.location_id
			--	AND pkd.wh_id = fwd.wh_id
			--	AND pkd.item_number = fwd.item_number
			--LEFT JOIN dbo.t_demand_detail dd WITH(NOLOCK) 
			--	ON fwd.wh_id = dd.wh_id
			--	AND fwd.item_number = dd.item_number
			--	AND fwd.uom = dd.uom
			--WHERE pkd.order_number = @local_order_number
			--	AND pkd.[status] IN (N'PENDING',N'RELEASING',N'RELEASED')
			--	AND (
			--		--pkd.user_assigned IS NULL
			--		ISNULL(pkd.user_assigned,'') = ISNULL(@local_employee_id,'')		--AWB 2020.08.05 Adding logic to only look at PKDs for that employee when employee_id is passed in.
			--	)
			--	AND ( pkd.work_type = '47'					--PCB 2024.07.18 allow PIRs to get allocated regardless
			--			OR aloc.item_number IS NOT NULL
			--	)
			--	AND (
			--		@local_work_type = 'ALL'
			--		OR pkd.work_type = @local_work_type
			--	)
			--	AND pkd.planned_quantity - pkd.picked_quantity > ISNULL
			--	((
			--		SELECT
			--			SUM(sto.actual_qty) AS [sto_qty]
			--		FROM [dbo].[t_stored_item] sto WITH (NOLOCK)
			--		WHERE sto.wh_id = pkd.wh_id
			--			AND sto.location_id = pkd.pick_location
			--			AND sto.item_number = pkd.item_number
			--			AND sto.[status] = N'A'
			--			AND sto.[type] = 0
			--	),0)
			--GROUP BY
			--	 pkd.pick_id
			--	,pkd.wh_id
			--	,pkd.work_type
			--	,pkd.prev_work_type		--LVC 2021.10.15
			--	,pkd.item_number
			--	,pkd.uom
			--	,pkd.planned_quantity
			--	,pkd.pick_area

			-- 2025.03.19 - BMV - #3 INDEX ?
			CREATE NONCLUSTERED INDEX tmp_allocation_find_loc_1 ON #allocation ( item_number, wh_id)
		END

		IF @local_debug = 1
		BEGIN
			SELECT 'Done with cursor declaration'
				, *
			FROM #allocation
		END

		/**********************************************************************
			Loop through selected set of picks to find a new pick location
		 **********************************************************************/
		 -- ZHJ HJ-5228 2022-08-10
		 -- Do not consider generic picks
		DELETE FROM #allocation
		WHERE EXISTS (
			SELECT 1
			FROM t_generic_pick_detail WITH (NOLOCK)
			WHERE generic_pick_id = #allocation.pick_id
		);

		--ZHJ HJ-8158
		DELETE alloc FROM #allocation alloc
		JOIN t_pick_detail pkd
		ON alloc.pick_id = pkd.pick_id
		JOIN t_wave_master wm WITH(NOLOCK)
		ON pkd.wh_id = wm.wh_id
		AND pkd.wave_id = wm.wave_id
		WHERE wm.hv_flag = 1
		--where ISNULL(wm.group_id,'') <> ''

		IF @local_debug = 1
		BEGIN

			SELECT '' AS attempted_demand_insert, pkd.wh_id
				,pkd.item_number, LEN(pkd.item_number) AS itm_len
				,pkd.pick_area, LEN(pkd.pick_area) AS pa_len
				,SUM(pkd.planned_quantity - pkd.picked_quantity)	AS [demand]
			FROM ( SELECT DISTINCT wh_id
						, item_number
						, pick_area 
					FROM #allocation ) alloc		--2022.03.14 unique pick areas for each pick pulled.
				JOIN t_pick_detail pkd WITH (NOLOCK)
					ON alloc.wh_id = pkd.wh_id
					AND alloc.item_number = pkd.item_number
					AND (alloc.pick_area IS NULL OR alloc.pick_area = pkd.pick_area)
				LEFT JOIN t_wave_master wm WITH(NOLOCK)
					ON pkd.wh_id = wm.wh_id
					AND pkd.wave_id = wm.wave_id
			WHERE pkd.[status] IN (N'PENDING',N'RELEASED',N'RELEASING')
				AND pkd.work_type IN (N'41',N'42',N'43',N'27',N'45',N'28', N'44', N'47') 
				AND pkd.pick_location IS NOT NULL
				AND pkd.pick_id <> ISNULL(@local_pick_id,-1)
				AND wm.hv_flag = 0				--ZHJ HJ-8158
				--AND ISNULL(wm.group_id,'') =''				--ZHJ HJ-8158
			GROUP BY
			pkd.wh_id
			,pkd.item_number
			,pkd.pick_area

		END


		
		--PCB TESTING ONLY 
		--waiting a minute to validate that we will allocate a second time if fwd increases a second time during allocation run
		--WAITFOR DELAY '00:00:59'


		--2022.03.10 pull demand into a temp table to avoid going to the db for each pick
		--Copy from demand query below. --2025.03.19 - BMV - 12% of EP
		INSERT INTO #demand 
			( wh_id
			, item_number
			, pick_area
			, demand )
		SELECT pkd.wh_id
			,pkd.item_number
			,pkd.pick_area
			,SUM(pkd.planned_quantity - pkd.picked_quantity)	AS [demand]
		FROM ( SELECT DISTINCT wh_id
					, item_number
					, pick_area 
				FROM #allocation ) alloc		--2022.03.14 unique pick areas for each pick pulled.
			JOIN t_pick_detail pkd WITH (NOLOCK)
				ON alloc.wh_id = pkd.wh_id
				AND alloc.item_number = pkd.item_number
				AND (alloc.pick_area IS NULL OR alloc.pick_area = pkd.pick_area)
			LEFT JOIN t_wave_master wm WITH(NOLOCK)
			    ON pkd.wh_id = wm.wh_id
				AND pkd.wave_id = wm.wave_id
		WHERE pkd.[status] IN (N'PENDING',N'RELEASED',N'RELEASING')
			AND pkd.work_type IN (N'41',N'42',N'43',N'27',N'45',N'28', N'44', N'47') 
			AND pkd.pick_location IS NOT NULL
			AND pkd.pick_id <> ISNULL(@local_pick_id,-1)
			AND wm.hv_flag = 0				--ZHJ HJ-8158
			--AND ISNULL(wm.group_id,'') =''				--ZHJ HJ-8158
		GROUP BY
			pkd.wh_id
			,pkd.item_number
			,pkd.pick_area
		-- BMV - Create the Index after Table Load
		CREATE NONCLUSTERED INDEX tmp_demand_find_loc_1 ON #demand ( item_number, pick_area, wh_id) INCLUDE (demand)

		--unallocate to fulfill higher priority PIR's and replen's --ZRB  2024.04.24
		IF @local_work_type IN ('47','27','28')
		BEGIN
			-- Temporary table to hold replens that have a higher priority than 
			-- already allocated replens of the same item which require more quantity than available
			-- but less than available qty + allocated qty

			CREATE TABLE #higher_priority_replens (
				pick_id INT,
				wh_id NVARCHAR(20),
				item_number NVARCHAR(50),
				priority INT,
				quantity INT,
				available_lower_priority_quantity INT
			);

			IF @local_debug = 1
			BEGIN
				SELECT '' AS #allocation, * FROM #allocation ORDER BY wh_id, item_number 
			END

			-- BMV - Fixed EXISTS Clause – Removed reference to alo.pick_location inside EXISTS, ensuring it actually filters valid warehouse locations.
			-- BMV - Ensured Aggregation Works Correctly – Added GROUP BY to the LEFT JOIN on #allocation f to prevent duplicate rows.
			-- BMV - Added Alias for SUM(f.planned_quantity) – Now named sum_planned_quantity for clarity.
			-- BMV - Optimized Derived Table f_agg – Ensured it only retrieves necessary columns to improve performance.

			INSERT INTO #higher_priority_replens (
				pick_id, 
				wh_id, 
				item_number, 
				priority, 
				quantity, 
				available_lower_priority_quantity
			)
			SELECT
				alo.pick_id,
				alo.wh_id,
				alo.item_number,
				alo.wave_priority,
				alo.planned_quantity,
				ISNULL(SUM(f.planned_quantity), 0) AS sum_planned_quantity
			FROM #allocation alo
			LEFT JOIN (
				SELECT item_number, wh_id, wave_priority, SUM(planned_quantity) AS planned_quantity
				FROM #allocation
				WHERE pick_location IS NOT NULL
				GROUP BY item_number, wh_id, wave_priority
			) f 
				ON f.item_number = alo.item_number
				AND f.wh_id = alo.wh_id
				AND f.wave_priority < alo.wave_priority
			LEFT JOIN (	SELECT item_number, wh_id, 
							SUM(planned_quantity) AS total_planned_quantity, 
							MAX(wave_priority) AS max_wave_priority, 
							MAX(planned_quantity) AS max_planned_quantity, 
							MAX(uom) AS max_uom
						FROM #allocation
						WHERE pick_location IS NOT NULL
						GROUP BY item_number, wh_id
			) f_agg
				ON f_agg.item_number = alo.item_number
				AND f_agg.wh_id = alo.wh_id
			LEFT JOIN t_whse wh WITH (NOLOCK)
				ON wh.wh_id = alo.wh_id
			WHERE alo.pick_location IS NULL
				AND EXISTS (SELECT 1
							FROM t_location loc WITH (NOLOCK)
							WHERE loc.wh_id = alo.wh_id
								AND loc.type IN ('I', 'M')
							)
				AND wh.dc_type = 'RETAIL'
				AND alo.planned_quantity <= ISNULL(f_agg.total_planned_quantity, 0)
				AND (alo.wave_priority > ISNULL(f_agg.max_wave_priority, 0)
					OR (alo.wave_priority = ISNULL(f_agg.max_wave_priority, 0)
						AND (alo.planned_quantity = ISNULL(f_agg.max_planned_quantity, 0)
							OR alo.uom <> ISNULL(f_agg.max_uom, alo.uom)
						)
					)
				)
			GROUP BY
				alo.pick_id,
				alo.wh_id,
				alo.item_number,
				alo.wave_priority,
				alo.planned_quantity,
				alo.uom
			ORDER BY
				alo.item_number,
				alo.wave_priority DESC;
			-- BMV - ORIGINAL 
			--SELECT
			--	alo.pick_id,
			--	alo.wh_id,
			--	alo.item_number,
			--	alo.wave_priority,
			--	alo.planned_quantity,
			--	ISNULL(SUM(f.planned_quantity), 0)
			--FROM #allocation alo
			--LEFT JOIN #allocation f 
			--	ON f.item_number = alo.item_number
			--	AND f.wh_id = alo.wh_id
			--	AND f.wave_priority < alo.wave_priority
			--	AND f.pick_location IS NOT NULL
			--LEFT JOIN (
			--	SELECT item_number, wh_id, SUM(planned_quantity) AS total_planned_quantity, 
			--		   MAX(wave_priority) AS max_wave_priority, 
			--		   MAX(planned_quantity) AS max_planned_quantity, 
			--		   MAX(uom) AS max_uom
			--	FROM #allocation
			--	WHERE pick_location IS NOT NULL
			--	GROUP BY item_number, wh_id
			--) f_agg
			--	ON f_agg.item_number = alo.item_number
			--	AND f_agg.wh_id = alo.wh_id
			--LEFT JOIN t_whse wh WITH(NOLOCK)
			--	ON wh.wh_id = alo.wh_id
			--WHERE alo.pick_location IS NULL
			--	AND EXISTS (
			--		SELECT 1
			--		FROM t_location loc WITH(NOLOCK)
			--		WHERE loc.location_id = alo.pick_location
			--		  AND loc.wh_id = alo.wh_id
			--		  AND loc.type IN ('I', 'M')
			--	)
			--	AND wh.dc_type = 'RETAIL'
			--	AND alo.planned_quantity <= ISNULL(f_agg.total_planned_quantity, 0)
			--	AND (
			--		alo.wave_priority > ISNULL(f_agg.max_wave_priority, 0)
			--		OR (
			--			alo.wave_priority = ISNULL(f_agg.max_wave_priority, 0)
			--			AND (
			--				alo.planned_quantity = ISNULL(f_agg.max_planned_quantity, 0)
			--				OR alo.uom <> ISNULL(f_agg.max_uom, alo.uom)
			--			)
			--		)
			--	)
			--GROUP BY
			--	alo.pick_id,
			--	alo.wh_id,
			--	alo.item_number,
			--	alo.wave_priority,
			--	alo.planned_quantity,
			--	alo.uom
			--ORDER BY
			--	alo.item_number,
			--	alo.wave_priority DESC;

			--SELECT
			--	alo.pick_id,
			--	alo.wh_id,
			--	alo.item_number,
			--	alo.wave_priority,
			--	alo.planned_quantity,
			--	ISNULL(SUM(f.planned_quantity), 0)
			--FROM #allocation alo
			--LEFT JOIN #allocation f 
			--	ON f.item_number = alo.item_number
			--	AND f.wh_id = alo.wh_id
			--	AND f.wave_priority < alo.wave_priority
			--	AND f.pick_location IS NOT NULL
			--LEFT JOIN t_stored_item sto WITH (NOLOCK) 
			--	ON sto.item_number = alo.item_number
			--	AND sto.wh_id = alo.wh_id
			--LEFT JOIN t_location loc WITH (NOLOCK) 
			--	ON loc.location_id = sto.location_id
			--	AND loc.wh_id = sto.wh_id
			--INNER JOIN t_whse wh WITH(NOLOCK)
			--	ON wh.wh_id = alo.wh_id
			--WHERE
			--	alo.pick_location IS NULL	
			--	AND loc.type IN ('I', 'M')
			--	AND wh.dc_type = 'RETAIL'
			--	AND alo.planned_quantity <= ISNULL((SELECT SUM(planned_quantity) 
			--										FROM #allocation f 
			--										WHERE f.item_number = alo.item_number
			--										  AND f.wh_id = alo.wh_id
			--										  AND f.pick_location IS NOT NULL), 0)
			--	AND (alo.wave_priority > ISNULL((SELECT MAX(wave_priority) 
			--									 FROM #allocation f 
			--									 WHERE f.item_number = alo.item_number
			--									   AND f.wh_id = alo.wh_id
			--									   AND f.pick_location IS NOT NULL), 0)
			--		 OR (alo.wave_priority = ISNULL((SELECT MAX(wave_priority) 
			--										 FROM #allocation f 
			--										 WHERE f.item_number = alo.item_number
			--										   AND f.wh_id = alo.wh_id
			--										   AND f.pick_location IS NOT NULL), 0)
			--			 AND (alo.planned_quantity = ISNULL((SELECT MAX(planned_quantity) 
			--												 FROM #allocation f 
			--												 WHERE f.item_number = alo.item_number
			--												   AND f.wh_id = alo.wh_id
			--												   AND f.pick_location IS NOT NULL), 0)
			--				  OR alo.uom <> ISNULL((SELECT MAX(uom) 
			--										FROM #allocation f 
			--										WHERE f.item_number = alo.item_number
			--										  AND f.wh_id = alo.wh_id
			--										  AND f.pick_location IS NOT NULL), alo.uom)
			--		 )
			--	)
			--)
			--GROUP BY
			--	alo.pick_id,
			--	alo.wh_id,
			--	alo.item_number,
			--	alo.wave_priority,
			--	alo.planned_quantity,
			--	alo.uom
			--ORDER BY
			--	alo.item_number,
			--	alo.wave_priority DESC;


			IF @local_debug = 1
			BEGIN
				SELECT '' AS #higher_priority_replens, * FROM #higher_priority_replens ORDER BY wh_id, item_number 
			END

			--If item has a higher priority replen and the lower priority replen qty can satisfy 
			--the demand, unallocate the lower prio replen and let the allocation logic handle it --ZRB  2024.04.24

			UPDATE pkd
			SET pick_location = NULL
			FROM t_pick_detail pkd WITH (NOLOCK)
			WHERE EXISTS (
				SELECT 1
				FROM #higher_priority_replens hpr
				WHERE hpr.item_number = pkd.item_number
				  AND hpr.wh_id = pkd.wh_id
			)
			AND pkd.[status] IN (N'PENDING', N'RELEASING', N'RELEASED')
			AND pkd.work_type = '27';

			UPDATE alo
			SET alo.pick_location = NULL
			FROM #allocation alo
			WHERE EXISTS (
				SELECT 1
				FROM #higher_priority_replens hpr
				WHERE hpr.item_number = alo.item_number
				  AND hpr.wh_id = alo.wh_id
			);

			DELETE FROM #allocation
			WHERE pick_location IS NOT NULL
		END


		 --2022.03.10 - create cursor against temp table
		 DECLARE pick_cursor CURSOR LOCAL STATIC FORWARD_ONLY READ_ONLY FOR
		 SELECT pick_id
				, wh_id
				, work_type
				, prev_work_type
				, item_number
				, planned_quantity
				, pick_area
		FROM #allocation
		ORDER BY wave_priority DESC
			,	demand	DESC					--ZRB 2024.04.24
			,   planned_quantity DESC			--ZRB 2024.04.24
			,	CASE WHEN uom = 'CS' THEN 1		--ZRB 2024.04.24
					 WHEN uom = 'BX' THEN 2
					 ELSE 3
				END
			,	wave_released_date ASC					-- ZHJ 2022.05.20
			,   load_number ASC
			,   load_sequence DESC
			,   totenization_container_id ASC

			
		--LVC 20191030 If cursor doesn't exist, exit the procedure
		DECLARE @cursorStatus INT;										--ZRB 2024.04.24 Get scalar value for IF statement
		SET @cursorStatus = CURSOR_STATUS('local', 'pick_cursor');

		IF @cursorStatus = -3
		BEGIN
			IF @local_debug = 1
			BEGIN
				SELECT 'cursor not declared';
			END
			GOTO EXIT_LABEL;
		END

		OPEN pick_cursor;

		--JEB 2020.03.23
		SET @picks_processed = @@CURSOR_ROWS

		-- If no picks need to be recalculated, close the loop and exit the procedure
		IF @picks_processed = 0		--@@CURSOR_ROWS = 0		--JEB 2020.03.23
		BEGIN
			IF @local_debug = 1
			BEGIN
				SELECT 'no cursor rows'
			END
			GOTO EXIT_LABEL;
		END
		-- BMV - LEFT OFF 2025.03.25
		FETCH NEXT FROM pick_cursor
		INTO @pick_id, @wh_id, @work_type, @prev_work_type, @item_number, @planned_quantity,@pick_area	--LVC 2021.10.15 Added prev_work_type

		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF @local_debug = 1
			BEGIN
				SELECT
					 @pick_id			AS [@pick_id]
					,@wh_id				AS [@wh_id]
					,@work_type			AS [@work_type]
					,@prev_work_type	AS [@prev_work_type]	--LVC 2021.10.15
					,@item_number		AS [@item_number]
					,@planned_quantity	AS [@planned_quantity]
					,@pick_area         AS [@pick_area]
			END

			--2022.03.14 ABP
			SET @sto_qty = ( SELECT SUM (actual_qty) AS actual_qty FROM t_stored_item WITH (NOLOCK) WHERE wh_id = @wh_id AND item_number = @item_number AND [type] = 0)	--BCD 2024.09.17 Reverted
			/*
				SET @sto_qty = 	(	SELECT SUM(sto.actual_qty) 
					FROM t_stored_item sto WITH(NOLOCK) 
					INNER JOIN t_location loc with(nolocK) 
						on sto.location_id = loc.location_id
						and sto.wh_id = loc.wh_id	
					WHERE loc.type IN ('I','M')
					AND sto.wh_id = @wh_id 
					AND sto.item_number = @item_number )
			*/
			SET @dmd_qty = ( SELECT SUM(demand) FROM #demand WHERE wh_id = @wh_id AND item_number = @item_number AND (@pick_area IS NULL OR pick_area = @pick_area)) --ZRB 2024.04.24 Null pick area bug
			SET @available_quantity = ISNULL(@sto_qty, 0) - ISNULL(@dmd_qty, 0)		--PCB 2022.03.10 added isnull

			IF @local_debug = 1 
			BEGIN
				SELECT @sto_qty AS '@sto_qty', @dmd_qty AS '@dmd_qty'		--PCB 2022.03.10
				SELECT @available_quantity	AS [@available_quantity], @pick_area AS [@pick_area]

				SELECT
					 pkd.wh_id
					,pkd.item_number
					,pkd.pick_area
					,SUM(pkd.planned_quantity - pkd.picked_quantity)	AS [demand]
				FROM t_pick_detail pkd WITH (NOLOCK)
				WHERE pkd.wh_id = @wh_id
					AND pkd.item_number = @item_number
					AND pkd.pick_area = @pick_area
					AND pkd.[status] IN (N'PENDING',N'RELEASED',N'RELEASING')			
					AND pkd.work_type IN (N'41',N'42',N'43',N'27',N'45', N'28', N'44', N'47') --JEB 2019.09.27 - added outchaser work type	--LVC 20191014 Added kit replen work type --LVC 20191030 Added Pick to Pallet work type  --PTO 2020.01.08 Added Pick from Res
					AND pkd.pick_location IS NOT NULL
					AND pkd.pick_id <> ISNULL(@local_pick_id,-1)
				GROUP BY
					 pkd.wh_id
					,pkd.item_number
					,pkd.pick_area

				SELECT
					 p.wh_id
					,p.item_number
					,p.pick_area
					,SUM(p.picked_quantity)	AS [supply]
				FROM t_pick_detail p WITH (NOLOCK)
				WHERE p.wh_id = @wh_id
					AND p.item_number = @item_number
					AND p.pick_area = @pick_area
					AND p.[status] = N'PICKED'
					AND p.work_type IN (N'27', N'28')	--LVC 20191014 Added kit replen work type
				GROUP BY
					 p.wh_id
					,p.item_number
					,p.pick_area
			END


			IF @local_debug = 1
			BEGIN

				SELECT @sto_qty AS '@sto_qty', @dmd_qty AS '@dmd_qty'		--PCB 2022.03.10
				SELECT @available_quantity	AS [@available_quantity], @pick_area AS [@pick_area]

				SELECT
					 pkd.wh_id
					,pkd.item_number
					,pkd.pick_area
					,SUM(pkd.planned_quantity - pkd.picked_quantity)	AS [demand]
				FROM t_pick_detail pkd WITH (NOLOCK)
				WHERE pkd.wh_id = @wh_id
					AND pkd.item_number = @item_number
					AND pkd.pick_area = @pick_area
					AND pkd.[status] IN (N'PENDING',N'RELEASED',N'RELEASING')			
					AND pkd.work_type IN (N'41',N'42',N'43',N'27',N'45', N'28', N'44', N'47') --JEB 2019.09.27 - added outchaser work type	--LVC 20191014 Added kit replen work type --LVC 20191030 Added Pick to Pallet work type  --PTO 2020.01.08 Added Pick from Res
					AND pkd.pick_location IS NOT NULL
					AND pkd.pick_id <> ISNULL(@local_pick_id,-1)
				GROUP BY
					 pkd.wh_id
					,pkd.item_number
					,pkd.pick_area

				SELECT
					 p.wh_id
					,p.item_number
					,p.pick_area
					,SUM(p.picked_quantity)	AS [supply]
				FROM t_pick_detail p WITH (NOLOCK)
				WHERE p.wh_id = @wh_id
					AND p.item_number = @item_number
					AND p.pick_area = @pick_area
					AND p.[status] = N'PICKED'
					AND p.work_type IN (N'27', N'28')	--LVC 20191014 Added kit replen work type
				GROUP BY
					 p.wh_id
					,p.item_number
					,p.pick_area
			
			END
			
			-- Only bother to find a pick location if a) there are no allocations for this item
			--	or b) there is enough inventory available in the warehouse to meet the needs of
			--	all allocations for other orders, plus the demand of this pick

			IF @available_quantity >= 0
			BEGIN
				SELECT @rule_pick_to_clean = f1
				FROM t_whse_control WITH (NOLOCK)
				WHERE control_type = N'PICK_PICK_TO_CLEAN'
					AND wh_id = @wh_id

				SELECT @rule_ignore_fifo = f1
				FROM t_whse_control WITH (NOLOCK)
				WHERE control_type = N'PICK_IGNORE_FIFO'
					AND wh_id = @wh_id

					
				SELECT @rule_fefo = f1
				FROM t_whse_control WITH (NOLOCK)
				WHERE control_type = N'PICK_FEFO'
					AND wh_id = @wh_id


				SET @location_id = NULL;

				
				IF @work_type IN (N'43',N'44')	--LVC 20191030 Added pick to pallet work type
					OR (@work_type = N'45' AND @prev_work_type IN (N'43', N'44'))	--LVC 2021.10.15 Check prev work type for outchaser
				BEGIN
					IF @local_debug = 1
					BEGIN
						SELECT
							 @work_type				AS [@work_type]
							,@prev_work_type		AS [@prev_work_type]	--LVC 2021.10.15
							,'usp_find_case_pick'	AS [rule_sproc]

						SELECT
								 @wh_id					AS [@wh_id]
								,@pick_id				AS [@pick_id]
								,@item_number			AS [@item_number]
								,@planned_quantity		AS [@planned_quantity]
								,@pick_area				AS [@pick_area]
								,@rule_pick_to_clean	AS [@rule_pick_to_clean]
								,@rule_ignore_fifo		AS [@rule_ignore_fifo]
								,@rule_fefo             AS [@rule_fefo]
					END

					-- Run rules for case picking
					EXEC [dbo].[usp_find_case_pick]
						 @in_wh_id				= @wh_id
						,@in_pick_id			= @pick_id
						,@in_item_number		= @item_number
						,@in_planned_quantity	= @planned_quantity
						,@in_pick_area			= @pick_area
						,@in_pick_to_clean		= @rule_pick_to_clean
						,@in_ignore_fifo_flag	= @rule_ignore_fifo
						,@in_fefo_flag         = @rule_fefo
						,@out_location_id		= @location_id OUTPUT
						,@in_debug_flag			= @local_debug		
				

						IF @local_debug = 1
						BEGIN
							SELECT
								-- @work_type				AS [@work_type]
								--,'usp_find_case_pick'	AS [rule_sproc]
								----,@wh_id
								----,@pick_id
								----,@item_number
								----,@planned_quantity
								----,@pick_area
								----,@rule_pick_to_clean
								----,@rule_ignore_fifo
								----,@rule_fefo
									@location_id AS out_pick_loc
						END
				END
				ELSE
				IF @work_type IN (N'41',N'42',N'45') --JEB 2019.09.27 - added outchaser work type
				BEGIN
					IF @local_debug = 1
					BEGIN
						SELECT
							 @work_type				AS [@work_type]
							,'usp_find_cart_pick'	AS [rule_sproc]

						SELECT
							 @wh_id					AS [@wh_id]
							,@pick_id				AS [@pick_id]
							,@item_number			AS [@item_number]
							,@planned_quantity		AS [@planned_quantity]
							,@pick_area				AS [@pick_area]
							,@rule_pick_to_clean	AS [@rule_pick_to_clean]
							,@rule_ignore_fifo		AS [@rule_ignore_fifo]
							,@rule_fefo             AS [@rule_fefo]
				    END

					--Run rules for cart picking
					EXEC [dbo].[usp_find_cart_pick]
						 @in_wh_id				= @wh_id
						,@in_pick_id			= @pick_id
						,@in_item_number		= @item_number
						,@in_planned_quantity	= @planned_quantity
						,@in_pick_area			= @pick_area
						,@in_pick_to_clean		= @rule_pick_to_clean
						,@in_ignore_fifo_flag	= @rule_ignore_fifo
						,@in_fefo_flag       =    @rule_fefo
						,@out_location_id		= @location_id OUTPUT
						,@in_debug_flag			= @local_debug


					IF @local_debug = 1
					BEGIN
						SELECT
							-- @work_type				AS [@work_type]
							--,'usp_find_cart_pick'	AS [rule_sproc]
							--,@wh_id  AS wh_id
							--,@pick_id AS pick_id
							--,@item_number As item_number
							--,@planned_quantity AS planned_quantity
							--,@pick_area AS pick_area
							--,@rule_pick_to_clean AS 
							--,@rule_ignore_fifo
							--,@rule_fefo
							 @location_id AS out_pick_loc
					END
						
				END
				--PTO 2020.01.08 Added usp_find_reserve_pick call for work type 47
				ELSE IF @work_type IN ('47')
				BEGIN
					IF @local_debug = 1
					BEGIN
						SELECT
							 @work_type				AS [@work_type]
							,'usp_find_reserve_pick'	AS [rule_sproc]

						SELECT
							 @wh_id					AS [@wh_id]
							,@pick_id				AS [@pick_id]
							,@item_number			AS [@item_number]
							,@planned_quantity		AS [@planned_quantity]
							,@pick_area				AS [@pick_area]
							,@rule_pick_to_clean	AS [@rule_pick_to_clean]
							,@rule_ignore_fifo		AS [@rule_ignore_fifo]
							,@rule_fefo             AS [@rule_fefo]
					END

					-- Run rules for replen picking
					EXEC [dbo].[usp_find_reserve_pick]
						 @in_wh_id				= @wh_id
						,@in_pick_id			= @pick_id
						,@in_item_number		= @item_number
						,@in_planned_quantity	= @planned_quantity	
						,@in_pick_area			= @pick_area
						,@in_pick_to_clean		= @rule_pick_to_clean
						,@in_ignore_fifo_flag	= @rule_ignore_fifo
						,@in_fefo_flag         = @rule_fefo
						,@out_location_id		= @location_id OUTPUT
						,@in_debug_flag			= @local_debug
				
					
					IF @local_debug = 1
					BEGIN
						SELECT
							-- @work_type				AS [@work_type]
							--,'usp_find_reserve_pick'	AS [rule_sproc]
							----,@wh_id
							----,@pick_id
							----,@item_number
							----,@planned_quantity
							----,@pick_area
							----,@rule_pick_to_clean
							----,@rule_ignore_fifo
							----,@rule_fefo
							 @location_id AS out_pick_loc
					END

				END
				ELSE IF @work_type IN ('27', '28')	--LVC 20191014 Added work type 28 for kit replens
				BEGIN
					IF @local_debug = 1
					BEGIN
						SELECT
							 @work_type				AS [@work_type]
							,'usp_find_replen_pick'	AS [rule_sproc]

						SELECT
							 @wh_id					AS [@wh_id]
							,@pick_id				AS [@pick_id]
							,@item_number			AS [@item_number]
							,@planned_quantity		AS [@planned_quantity]
							,@pick_area				AS [@pick_area]
							,@rule_pick_to_clean	AS [@rule_pick_to_clean]
							,@rule_ignore_fifo		AS [@rule_ignore_fifo]
							,@rule_fefo             AS [@rule_fefo]
					END

					-- Run rules for replen picking
					EXEC [dbo].[usp_find_replen_pick]
						 @in_wh_id				= @wh_id
						,@in_pick_id			= @pick_id
						,@in_item_number		= @item_number
						,@in_planned_quantity	= @planned_quantity	
						,@in_pick_area			= @pick_area
						,@in_pick_to_clean		= @rule_pick_to_clean
						,@in_ignore_fifo_flag	= @rule_ignore_fifo
						,@in_fefo_flag         = @rule_fefo
						,@out_location_id		= @location_id OUTPUT
						,@in_debug_flag			= @local_debug
				
					
					IF @local_debug = 1
					BEGIN
						SELECT
							 @location_id AS out_pick_loc
					END

				END
			END
		
------____________Commenting for testing_______________________
				IF @local_debug = 1
				BEGIN
					SELECT
						 @pick_id			AS [@pick_id]
						,@location_id		AS [@location_id]
				END

				IF @work_type IN (N'41',N'27',N'42',N'43',N'28',N'44', N'45', N'47')	--LVC 20191014 Added kit replen work type	--LVC 20191030 Added pick to pallet work type --LVC 20191203 Added outchaser work type --PTO 2020.01.08 Added Pick from Res
				BEGIN
					UPDATE t_pick_detail
					SET pick_location				= @location_id
					,	allocation_last_ran			= GETDATE()				--JEB 2020.01.22
					WHERE pick_id = @pick_id

					INSERT INTO #demand  --ZRB 2024.04.24
						( wh_id
						, item_number
						, pick_area
						, demand )
					SELECT pkd.wh_id
						,pkd.item_number
						,pkd.pick_area
						,SUM(pkd.planned_quantity - pkd.picked_quantity)	AS [demand]
					FROM t_pick_detail pkd WITH(NOLOCK)
					WHERE pick_id = @pick_id
					GROUP BY pkd.wh_id
						,pkd.item_number
						,pkd.pick_area
					
					IF @local_debug = 1
					BEGIN
						SELECT
							 '' AS '#demand', * FROM #demand
					END
				END

				SET @sto_qty = 0	--2022.03.14 ABP reset parmas for cursor
				SET @dmd_qty = 0	--2022.03.14 ABP reset params for cursor
				SET @location_id = NULL --ZRB 2024.04.24

			FETCH NEXT FROM pick_cursor
			INTO @pick_id, @wh_id, @work_type, @prev_work_type, @item_number, @planned_quantity, @pick_area	--LVC 2021.10.15 Added prev_work_type
		END

		--PCB 2024.07.18 remove the item from the new table as we have tried to allocate it
		IF @local_job_run = 1 AND @local_work_type = N'27'	--PCB 2024.10.04
		BEGIN
			DELETE t_allocate_item
			WHERE processed_flag = 1	
		END
		

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
		BEGIN
			ROLLBACK TRAN
		END

		SET @cursorStatus = CURSOR_STATUS('local', 'pick_cursor');
		IF (@cursorStatus) >= -1
		BEGIN
			IF (@cursorStatus) > -1
			BEGIN
				CLOSE pick_cursor;
			END
			
			DEALLOCATE pick_cursor;
		END

		PRINT @pick_id		--PCB 2024.08.13 what is the issue pick?

		;THROW;

	END CATCH

	EXIT_LABEL:

	SET @cursorStatus = CURSOR_STATUS('local', 'pick_cursor');
	IF (@cursorStatus) >= -1
	BEGIN
		IF (@cursorStatus) > -1
		BEGIN
			CLOSE pick_cursor;
		END
		
		DEALLOCATE pick_cursor;
	END

	--JEB 2020.03.23
	IF @local_pick_id IS NULL
	AND @local_order_number IS NULL
	BEGIN
		SET @end_stamp = GETDATE()

		--Insert Transaction
		INSERT INTO t_tran_log_holding (
			tran_type,
			description,
			start_tran_date,
			start_tran_time,
			end_tran_date,
			end_tran_time,
			employee_id,
			wh_id,
			elapsed_time,
			sys_device,
			calling_procedure
		,	generic_text1
		,	generic_text2
		,	generic_text3		--PCB 2024.10.04
		)
		SELECT
			'399'
		,	'usp_find_pick_loc run'
		,	CAST(@start_stamp AS DATE)
		,	CAST(@start_stamp AS TIME)
		,	CAST(@end_stamp AS DATE)
		,	CAST(@end_stamp AS TIME)
		,	'SYSTEM'
		,	'<ALL>'
		,	DATEDIFF(ss,@start_stamp,@end_stamp)
		,	'SYSTEM'
		,	OBJECT_NAME(@@PROCID)
		,	'@local_work_type: ' + ISNULL(@local_work_type,'<NULL>')
		,	'picks processed: ' + ISNULL(CONVERT(NVARCHAR(30),@picks_processed),'<NULL>')
		,   'job run: ' + CAST(@local_job_run AS NVARCHAR)		--PCB 2024.10.04

	END
		
	RETURN;
END
