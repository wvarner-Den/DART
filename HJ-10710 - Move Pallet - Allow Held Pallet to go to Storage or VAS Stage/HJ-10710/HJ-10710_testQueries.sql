USE [AAD]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
  
DROP PROCEDURE IF EXISTS dbo.usp_mvp_validate_location_BMV
GO
CREATE OR ALTER PROCEDURE [dbo].[usp_mvp_validate_location_BMV]   
--Standard Parameters  
	@out_sysshort				NVARCHAR(20)				OUTPUT,  
	@out_deadlock_flag			INT							OUTPUT,  
	@in_employee_id				NVARCHAR(30),  
	@in_device_id				NVARCHAR(30),  
	@in_wh_id					NVARCHAR(30),  
	@in_fork_id					NVARCHAR(50),  
	@in_tran_type				NVARCHAR(3) = '204',  
     
--Specific Parameters     
    @in_pallet_id				NVARCHAR(22),     
    @in_putaway_location		NVARCHAR(50),
	@in_location                NVARCHAR(50),	--dialog field
	@out_location               NVARCHAR(50)				OUTPUT,    
	@out_partial_loc			INT							OUTPUT,				--TAT 2019.12.13 Added         
	@out_short_loc				NVARCHAR(50)				OUTPUT,           
	@in_debug					INT = 0
         
AS   
  
/****************************************************************************************** 
-- Author:          Casey Bell  
-- Create date:     May 28, 2019  
-- Description:     Directed Move - Validate Location 
 
*******************************************************************************************
DECLARE @out_sysshort			NVARCHAR(20)
	,@out_deadlock_flag			INT			
	,@out_location              NVARCHAR(50)
	,@out_partial_loc			INT			
	,@out_short_loc				NVARCHAR(50)

EXEC [dbo].[usp_mvp_validate_location]   
--Standard Parameters  
	@out_sysshort			= @out_sysshort						OUTPUT  
	,@out_deadlock_flag		= @out_deadlock_flag				OUTPUT  
	,@in_employee_id		= 'BILLV'	
	,@in_device_id			= ''	
	,@in_wh_id				= 'DE'	
	,@in_fork_id			= 'RT01'	
	,@in_tran_type			= '204'	
--Specific Parameters     
	,@in_pallet_id			= 'OVG100620001'	
	,@in_putaway_location	= 'DB04A1'	
	,@in_location           = 'DB04A1'	
	,@out_location          = @out_location		OUTPUT    
	,@out_partial_loc		= @out_partial_loc	OUTPUT		       
	,@out_short_loc			= @out_short_loc	OUTPUT           
	,@in_debug				= 1

SELECT @out_sysshort
	,@out_deadlock_flag	
	,@out_location      
	,@out_partial_loc	
	,@out_short_loc	
*******************************************************************************************
Changelog (User / Date / Comments):
TAT	- 2019.07.16 - Changed sto update to join on t_hu_master and fixed tran log to log itm/qty/lot
TAT - 2019.12.13 - Add logic for partial/short location.
TAT - 2019.12.18 - Update short loc logic
JEB - 2019.12.31 - Validation changed for short location wildcard checks, added out short location for level validation
LVC - 2020.01.15 - Use dialog input for @out_short_loc so that the level validation will get the same results with the LIKE statement
JEB - 2020.02.11 - APT HOOK
JEB - 2020.03.09 - Additional APT Hook (based on pick and put as separate log entries)
JEB - 2020.09.28 - Allow move pallet to type I locations (HJ-1264)
JEB - 2020.10.05 - Allow puts to P locations and dissolve Pallet (if applicable) (HJ-1009)
BCD - 2020.10.19 - Allow puts to K locations (HJ-1420)
LVC - 2020.10.28 - Remove from pallet if item controlled, not just for type P locations. Delete STO in destination location if actual_qty = 0 (HJ-1513)
LVC - 2020.10.29 - Verify LPN is type IV and has no picks for all item controlled locations (HJ-1513)
JEB - 2021.01.05 - Prevent moves of VAS to anywhere other than staging (HJ-35)
PCB	- 2024.07.30 - Attempt to allocate item if moving inventory to fwd, parameter sniffing (HJ-9186)
BMV - 2025.04.04 - Move Pallet - Allow Held Pallet to go to Storage or VAS Stage (HJ-10710)
--NOTE: any changes in this sproc must be mirrored in [usp_mvp_validate_location_lvl]
*******************************************************************************************/  
  
BEGIN    
       SET NOCOUNT ON  
  
       DECLARE   
        @error_num			INT,  
        @error_msg			NVARCHAR(MAX),  
        @temp_location		NVARCHAR(50),
		@loc_count			INT
	,	@temp_loc			NVARCHAR(50)
	,	@short_loc_id		NVARCHAR(50)
	--location validation values			--JEB 2020.10.05
	,	@loc_type			NVARCHAR(1)
	,	@dynamic_loc		INT
	,	@item_hu_indicator	NVARCHAR(1)		--LVC 20201028
	--PCB 2024.07.30 parameter sniffing
	,	@local_employee_id				NVARCHAR(30)	= @in_employee_id		
	,	@local_device_id				NVARCHAR(30)	= @in_device_id		
	,	@local_wh_id					NVARCHAR(30)	= @in_wh_id			
	,	@local_fork_id					NVARCHAR(50)	= @in_fork_id			
	,	@local_tran_type				NVARCHAR(3)     = @in_tran_type		 
    ,	@local_pallet_id				NVARCHAR(22)    = @in_pallet_id		 
    ,	@local_putaway_location			NVARCHAR(50)	= @in_putaway_location
	,	@local_location					NVARCHAR(50)	= @in_location        
         
BEGIN TRY  
	SET @out_sysshort = null  
	SET @out_deadlock_flag = 0  
	SET @out_partial_loc = 0

	CREATE TABLE #temp ( 
        hu_id NVARCHAR(22),  
        parent_hu_id NVARCHAR(22),  
		actual_qty FLOAT,
		item_number NVARCHAR(30),  
        lot_number NVARCHAR(30),
		expiration_date DATETIME --MJM 20191114
        )
  
		--JEB 2019.12.31
		--CHECK FOR A WILDCARD LOCATION MATCH
		SELECT TOP 1
			@temp_loc = location_id
		,	@short_loc_id = short_location_id
		FROM t_location loc WITH (NOLOCK)
		WHERE @local_location LIKE short_location_id
			AND wh_id = @local_wh_id
		ORDER BY
			CASE WHEN CHARINDEX('%',short_location_id) > 0 THEN 0 ELSE 1 END ASC	--CHECK IF THERE ARE ANY MATCHES THAT HAVE THE WILDCARD FIRST

		--JEB 2019.12.31 
		--If any location has a wildcard short_location_id match, then prompt for level
		IF ISNULL(@temp_loc,'') <> ''
		AND CHARINDEX('%',@short_loc_id) > 0
		BEGIN
			SET @out_partial_loc = 1
			SET @out_location = @local_putaway_location
			SET @out_short_loc = @local_location--@short_loc_id		--JEB 2019.12.31 - PASS OUT THE SHORT LOC AS THE LOC FOR LEVEL VALIDATION	--LVC 20200115 Use dialog input for @out_short_loc
			GOTO EXITLABEL
		END
  
     -------checking if putaway location equals scanned location------  
  
	IF @local_putaway_location = @local_location  
	BEGIN  
		IF EXISTS(				--JEB 2019.12.31 - validate location is valid
			SELECT 1
			FROM t_location WITH (NOLOCK)
			WHERE wh_id = @local_wh_id
				AND location_id = @local_location
		)
		BEGIN
			SET @out_location = @local_location
		END
		ELSE
		BEGIN
			SET @out_sysshort = 'INVALID LOC'
			SET @out_location = @local_putaway_location
			GOTO EXITLABEL

		END

		--SET @out_location = @local_putaway_location  
	END   
  
     ------Else checking for other conditions--------  
	ELSE   
	BEGIN   
		    
		SELECT @temp_location = tl.location_id   
		FROM t_location tl WITH (NOLOCK)	--TAT 2019.12.13 add nolock
		WHERE tl.type IN ('S', 'M', 'I', 'P', 'K')		--JEB 2020.10.05 - P added		--BCD 2020.10.19 - K added 
		  --AND tl.item_hu_indicator IN ('P','H')		--JEB 2020.10.05 - Pick locations allowed  
		  AND tl.wh_id = @local_wh_id   
		  AND tl.type <> 'F'  
		  AND tl.location_id = @local_location   

		SELECT @temp_location = tl.location_id   
		FROM t_location tl WITH (NOLOCK)	--TAT 2019.12.13 add nolock
		WHERE tl.type IN ('S', 'M', 'I', 'P', 'K')		--JEB 2020.10.05 - P added		--BCD 2020.10.19 - K added 
		  AND tl.item_hu_indicator IN ('H')		--JEB 2020.10.05 - Pick locations allowed  
		  AND tl.wh_id = @local_wh_id   
		  AND t1.subtype = 'V'
		  AND tl.location_id = @local_location   



		IF ISNULL(@temp_location ,'') = ''  
		BEGIN  
			SELECT @out_sysshort = 'INVALID LOCATION 1'  
			SET @out_location = @local_putaway_location  
			GOTO EXITLABEL  
		END  
		ELSE  
			SET @out_location = @temp_location  
	 END  

	--JEB 2020.10.05
	--GET LOCATION TYPE, VALIDATE PUT (AND DISSOLVE, IF APPLICABLE) IS OKAY
	SELECT 
		@loc_type = type
	,	@dynamic_loc = dynamic_pick_loc
	,	@item_hu_indicator	= item_hu_indicator	--LVC 20201028
	FROM t_location WITH (NOLOCK)
	WHERE wh_id = @local_wh_id
	  AND location_id = @out_location

	IF @item_hu_indicator = 'I'--@loc_type = 'P'	--LVC 20201029 Verify LPN is type IV and has no picks for all item controlled locations
	BEGIN
		--VERIFY PALLET IS IV/NO PICKS
		IF EXISTS(
			SELECT 1
			FROM t_hu_master hum WITH (NOLOCK)
			INNER JOIN t_stored_item sto WITH (NOLOCK)	
				ON  sto.wh_id = hum.wh_id
				AND sto.hu_id = hum.hu_id
			WHERE hum.wh_id = @local_wh_id
			  AND hum.parent_hu_id = @local_pallet_id
			  AND (	hum.[type] <> N'IV'
					OR sto.[type] > 0
				)
		)
		BEGIN  
			SELECT @out_sysshort = 'INVALID LOCATION 2'  
			SET @out_location = @local_putaway_location  
			GOTO EXITLABEL  
		END
	END

	IF @loc_type = 'P'
	BEGIN
		--VERIFY LOCATION IS DYNAMIC OR PALLET MATCHES t_fwd_pick FOR LOCATION
		IF ISNULL(@dynamic_loc,0) <> 1
		AND EXISTS(
			SELECT 1
			FROM t_hu_master hum WITH (NOLOCK)
			INNER JOIN t_stored_item sto WITH (NOLOCK)	
				ON  sto.wh_id = hum.wh_id
				AND sto.hu_id = hum.hu_id
			LEFT OUTER JOIN t_fwd_pick fwd WITH (NOLOCK)
				ON  fwd.wh_id = sto.wh_id
				AND fwd.item_number = sto.item_number
				AND fwd.location_id = @out_location
			WHERE hum.wh_id = @local_wh_id
			  AND hum.parent_hu_id = @local_pallet_id
			  AND fwd.item_number IS NULL
		)
		BEGIN
			SELECT @out_sysshort = 'INVALID LOCATION 3'  
			SET @out_location = @local_putaway_location  
			GOTO EXITLABEL  
		END
	END

	--VERIFY NOT MIXING ITEMS IN I/P LOCATION
	IF @loc_type IN ('I','P')
	BEGIN
		IF (
			SELECT COUNT(DISTINCT sto.item_number)
			FROM t_hu_master hum WITH (NOLOCK)
			INNER JOIN t_stored_item sto WITH (NOLOCK)	
				ON  sto.wh_id = hum.wh_id
				AND sto.hu_id = hum.hu_id
			WHERE hum.wh_id = @local_wh_id
			  AND hum.parent_hu_id = @local_pallet_id
		) > 1
		BEGIN
			SELECT @out_sysshort = 'INVALID LOCATION 4'  
			SET @out_location = @local_putaway_location  
			GOTO EXITLABEL  
		END
	END

	IF @loc_type = 'S' 
	AND EXISTS(	SELECT 1
		FROM t_hu_master WITH (NOLOCK)
		JOIN t_
		WHERE wh_id = 'DE' --@local_wh_id
		  AND hu_id = '24091702' --@local_pallet_id
		  AND subtype = 'V'
		  --AND 
		  AND (	ISNULL(disposition,'') = 'VAS'
				OR ISNULL(vas_pending_flag,0) = 1
			)
		)



	--JEB 2021.01.05
	--VERIFY NOT MOVING VAS TO NON-STAGING LOC
	IF @loc_type NOT IN ('S') -- H
	AND EXISTS(
		SELECT 1
		FROM t_hu_master WITH (NOLOCK)
		WHERE wh_id = 'DE' --@local_wh_id
		  AND hu_id = '24091702' --@local_pallet_id
		  AND (	ISNULL(disposition,'') = 'VAS'
				OR ISNULL(vas_pending_flag,0) = 1
			)
	)
	BEGIN
		SELECT @out_sysshort = 'INVALID LOC-VAS'  
		SET @out_location = @local_putaway_location  

		GOTO EXITLABEL  
	END
	
	 INSERT INTO #temp (hu_id, parent_hu_id, actual_qty, item_number, lot_number, expiration_date ) --MJM 20191114 expiration
		SELECT h.hu_id, 
			   h.parent_hu_id,
			   s.actual_qty, 
			   s.item_number, 
			   s.lot_number,
			   s.expiration_date
			FROM t_hu_master h WITH (NOLOCK)
				INNER JOIN t_stored_item s WITH (NOLOCK)
				ON h.hu_id = s.hu_id
				and h.wh_id = s.wh_id
		WHERE h.parent_hu_id = @local_pallet_id--@out_location
		  AND h.wh_id = @local_wh_id
		GROUP BY h.hu_id, parent_hu_id, actual_qty, item_number,lot_number, expiration_date
	
		IF (@in_debug > 0)
		BEGIN 
			SELECT *
			FROM #temp
		END
	
	--JEB 2020.10.05
	--DISSOLVE TO LOCATION LOGIC FOR TYPE P LOCATIONS
	IF @item_hu_indicator = 'I'--@loc_type = 'P'	--LVC 20201028 Remove from pallet if item controlled
	BEGIN

		--PCB 2024.07.30 run allocation if we moved inventory into a fwd
		IF ((SELECT type FROM t_location WITH(NOLOCK)
				WHERE wh_id = @local_wh_id
					AND location_id = @out_location
		) = N'P')
		BEGIN
			MERGE t_allocate_item AS dst
			USING (
				SELECT TOP 1
						wh_id AS wh_id
					,	item_number AS item_number
					,	0	AS qty					--can be enhanced later
					,	OBJECT_NAME(@@PROCID) AS calling_procedure
				FROM t_stored_item WITH(NOLOCK)
				WHERE wh_id = @local_wh_id
					AND location_id = @local_fork_id
					AND hu_id = @local_pallet_id
					AND [type] = 0		--only care if moving posted inventory as we will only allocate that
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
				,	0							--always set not processed
				,	src.qty
				,	src.calling_procedure
			);
		END

		--MERGE ITEMS TO THE DEST LOCATION
		IF EXISTS(
			SELECT 1
			FROM t_stored_item src WITH (NOLOCK)
			INNER JOIN t_hu_master hum WITH (NOLOCK)
				ON  hum.wh_id = src.wh_id
				AND hum.hu_id = src.hu_id
			INNER JOIN t_stored_item dst WITH (NOLOCK)
				ON  dst.wh_id = src.wh_id
				AND dst.item_number = src.item_number
				AND dst.location_id = @out_location
				AND ISNULL(src.lot_number,'') = ISNULL(dst.lot_number,'')
				AND dst.hu_id IS NULL
				AND src.[type] = dst.[type]
			WHERE hum.wh_id = @local_wh_id
			  AND hum.parent_hu_id = @local_pallet_id
		)
		BEGIN
			UPDATE dst
			SET dst.actual_qty = dst.actual_qty + src.actual_qty
			FROM (
				SELECT
					sto.wh_id
				,	sto.item_number
				,	SUM(sto.actual_qty)		AS actual_qty
				,	@out_location			AS location_id
				,	sto.lot_number
				,	sto.type				AS type
				,	NULL					AS hu_id
				FROM t_stored_item sto WITH (NOLOCK)
				INNER JOIN t_hu_master hum WITH (NOLOCK)
					ON  hum.wh_id = sto.wh_id
					AND hum.hu_id = sto.hu_id
				WHERE hum.wh_id = @local_wh_id
				  AND hum.parent_hu_id = @local_pallet_id
				GROUP BY
					sto.wh_id
				,	sto.item_number
				,	sto.lot_number
				,	sto.type
			) AS src
			INNER JOIN t_stored_item dst WITH (NOLOCK)
				ON  dst.wh_id = src.wh_id
				AND dst.item_number = src.item_number
				AND dst.location_id = src.location_id
				AND ISNULL(src.lot_number,'') = ISNULL(dst.lot_number,'')
				AND ISNULL(src.hu_id,'') = ISNULL(dst.hu_id,'')
				AND src.[type] = dst.[type]

		END

		IF EXISTS(
			SELECT 1
			FROM t_stored_item src WITH (NOLOCK)
			INNER JOIN t_hu_master hum WITH (NOLOCK)
				ON  hum.wh_id = src.wh_id
				AND hum.hu_id = src.hu_id
			LEFT OUTER JOIN t_stored_item dst WITH (NOLOCK)
				ON  dst.wh_id = src.wh_id
				AND dst.item_number = src.item_number
				AND dst.location_id = @out_location
				AND ISNULL(src.lot_number,'') = ISNULL(dst.lot_number,'')
				AND dst.hu_id IS NULL
				AND src.[type] = dst.[type]
			WHERE hum.wh_id = @local_wh_id
			  AND hum.parent_hu_id = @local_pallet_id
			  AND dst.sto_id IS NULL
		)
		BEGIN
			INSERT INTO t_stored_item (
				wh_id
			,	item_number
			,	actual_qty
			,	status
			,	location_id
			,	lot_number
			,	expiration_date
			,	type
			,	hu_id
			,	receipt_id
			)
			SELECT
				src.wh_id
			,	src.item_number
			,	SUM(src.actual_qty)
			,	MAX(src.status)
			,	@out_location
			,	src.lot_number
			,	MIN(src.expiration_date)
			,	src.type
			,	NULL
			,	MIN(src.receipt_id)
			FROM t_stored_item src WITH (NOLOCK)
			INNER JOIN t_hu_master hum WITH (NOLOCK)
				ON  hum.wh_id = src.wh_id
				AND hum.hu_id = src.hu_id
			LEFT OUTER JOIN t_stored_item dst WITH (NOLOCK)
				ON  dst.wh_id = src.wh_id
				AND dst.item_number = src.item_number
				AND dst.location_id = @out_location
				AND ISNULL(src.lot_number,'') = ISNULL(dst.lot_number,'')
				AND dst.hu_id IS NULL
				AND src.[type] = dst.[type]
			WHERE hum.wh_id = @local_wh_id
			  AND hum.parent_hu_id = @local_pallet_id
			  AND dst.sto_id IS NULL
			GROUP BY 
				src.wh_id
			,	src.item_number
			,	src.lot_number
			,	src.type
		END

		--LVC 20201028 Delete STO in destination location if actual_qty = 0
		DELETE FROM t_stored_item
		WHERE wh_id = @local_wh_id
			AND location_id = @out_location
			AND actual_qty = 0

		--DELETE THE SOURCE ITEMS
		DELETE sto
		FROM t_hu_master hum WITH (NOLOCK)
		INNER JOIN t_stored_item sto WITH (NOLOCK)	
			ON  sto.wh_id = hum.wh_id
			AND sto.hu_id = hum.hu_id
		WHERE hum.wh_id = @local_wh_id
		  AND hum.parent_hu_id = @local_pallet_id

		--DELETE THE HU
		DELETE hum
		FROM t_hu_master hum WITH (NOLOCK)
		WHERE hum.wh_id = @local_wh_id
		  AND hum.parent_hu_id = @local_pallet_id
	END
	ELSE
	BEGIN				--OLD MOVE PALLET LOGIC, STILL USED FOR NON-type P LOCATIONS
	----updating pallet type  
		UPDATE  t_hu_master  
		SET type = 'SO'  
		WHERE parent_hu_id = @local_pallet_id  
		  AND wh_id = @local_wh_id  
		  AND  type = 'LO'   
	 
	-------updating pallet location  
		UPDATE t_hu_master  
		SET location_id = @out_location  
		WHERE parent_hu_id = @local_pallet_id  
		  AND wh_id = @local_wh_id  
	 
		--UPDATE t_stored_item  
		--SET location_id = @out_location  
		--WHERE hu_id = @local_pallet_id  
		--AND wh_id = @local_wh_id  
	
		--TAT 20190716 Changed update to join on t_hu_master
		UPDATE sto
		SET sto.location_id = @out_location
		FROM t_stored_item sto 
		INNER JOIN t_hu_master hum
			ON  hum.hu_id = sto.hu_id
			AND hum.wh_id = sto.wh_id
		WHERE hum.parent_hu_id = @local_pallet_id
		  AND hum.wh_id = @local_wh_id
		  --AND sto.location_id = @local_fork_id

	END

	--KCB 2019.10.23 Update location status when moving in inventory
	EXEC usp_update_location_in_out
	        @in_wh_id             = @local_wh_id
	        ,@out_sys_shortmsg     = @out_sysshort OUTPUT
	        ,@out_deadlock_flag     = @out_deadlock_flag OUTPUT
	        ,@in_source_location = @local_fork_id 
	        ,@in_dest_location     = @out_location

	--JEB 2020.03.09
	--APT LOG EVENT CREATION
	EXEC [dbo].[usp_apt_act_mpt_drop_log]
		/*Standard Variables*/
			@out_sysshort			= @out_sysshort			OUTPUT	
		,	@out_deadlock_flag		= @out_deadlock_flag	OUTPUT
		,	@in_employee_id			= @local_employee_id	
		,	@in_device_id			= @local_device_id	
		,	@in_wh_id				= @local_wh_id		
		,	@in_fork_id				= @local_fork_id		
		/*Specific Variables*/	
		,	@in_location_id			= @out_location

	--APT LOG
	EXEC [dbo].[usp_apt_act_mpt_drop_kvi]
		/*Standard Variables*/
			@out_sysshort			= @out_sysshort			OUTPUT	
		,	@out_deadlock_flag		= @out_deadlock_flag	OUTPUT
		,	@in_employee_id			= @local_employee_id	
		,	@in_device_id			= @local_device_id	
		,	@in_wh_id				= @local_wh_id		
		,	@in_fork_id				= @local_fork_id		
		/*Specific Variables*/	
		,	@in_location_id			= @out_location
	          
	--Get Transaction times  
	DECLARE  
	 @out_elapsed         INTEGER,  
	 @out_start_datetime     DATETIME,  
	 @out_end_datetime     DATETIME,  
	 @out_vchCode               uddt_output_code,  
	 @out_vchMsg                uddt_output_msg  
	     
	EXEC [usp_trn_calculate_time]  
	 @in_vchEmpID = @local_employee_id,  
	 @in_vchWhID = @local_wh_id,  
	 @out_nElapsedTime = @out_elapsed     OUTPUT,  
	 @out_dtTranStartDatetime = @out_start_datetime      OUTPUT,  
	 @out_dtTranEndDatetime = @out_end_datetime          OUTPUT,  
	 @out_vchCode = @out_vchCode       OUTPUT,  
	 @out_vchMsg = @out_vchMsg       OUTPUT  
	  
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
	        source_location_id,  
	        destination_location_id,  
	        source_hu_id,  
			destination_hu_id,		--JEB 2020.10.05
	        num_items,
			item_number,
			lot_number, 
			expiration_date,	--MJM 20191114 
	        tran_qty,  
	        source_parent_hu_id,  
	        elapsed_time,  
	        sys_device,  
	        calling_procedure,  
	        menu_process)  
	 SELECT   
	        @local_tran_type,  
	        CASE WHEN @loc_type = 'P' THEN 'Move Pallet Pick Loc(Put)' ELSE 'Move Pallet (Put)' END,  
	        CAST(@out_start_datetime AS DATE),  
	        CAST(@out_start_datetime AS TIME),  
	        CAST(@out_end_datetime AS DATE),  
	        CAST(@out_end_datetime AS TIME),  
	        @local_employee_id,  
	        @local_wh_id,  
	        @local_fork_id,  
	        @out_location,  
	        t.hu_id,  
			CASE WHEN @loc_type = 'P' THEN NULL ELSE t.hu_id END,	--JEB 2020.10.05
	        1,
			item_number,
			lot_number,  
			expiration_date,	--MJM 20191114
	        actual_qty,  --sto qty
			parent_hu_id,  
	        @out_elapsed,  
	        @local_device_id,  
	        OBJECT_NAME(@@PROCID),  
	        'Planned Move'
			FROM #temp t 

	--JEB 2020.10.05
	--LOG EXCEPTION AS APPLICABLE
	IF @loc_type = 'P'
	BEGIN
		INSERT INTO t_exception_log	(
			tran_type
		,	description
		,	exception_date
		,	exception_time
		,	employee_id
		,	wh_id
		,	location_id
		,	control_number
		)
		SELECT
			@local_tran_type
		,	'Move Pallet Pick Loc(Put)'
		,	CAST(GETDATE() AS DATE)
		,	CAST(GETDATE() AS TIME)
		,	@local_employee_id
		,	@local_wh_id
		,	@out_location
		,	NULL
	END
	  
	        
	       GOTO EXITLABEL  
END TRY  

BEGIN CATCH  
       PRINT 'ERROR'  
       SET @error_num = ERROR_NUMBER()  
       SET @error_msg = CONVERT(NVARCHAR, ERROR_NUMBER()) + ' ' + ERROR_MESSAGE()  

       IF @@TRANCOUNT > 0  
              ROLLBACK TRAN  
         
       IF @error_num = 1205  
       BEGIN  
              SET @out_deadlock_flag = 1  
              RETURN  
       END  
       ELSE  
       BEGIN  
              RAISERROR(@error_msg,18,1)  
              RETURN  
       END  
END CATCH  
  
EXITLABEL:    
       RETURN  
END  
  
--GRANT EXECUTE ON [dbo].[usp_mvp_validate_location] TO [AAD_USER] AS [dbo]  
--GO  
  
--GRANT EXECUTE ON [dbo].[usp_mvp_validate_location] TO [WA_USER] AS [dbo]  
--GO  
  