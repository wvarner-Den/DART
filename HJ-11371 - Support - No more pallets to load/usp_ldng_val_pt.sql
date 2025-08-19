USE [AAD]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO






ALTER PROCEDURE [dbo].[usp_ldng_val_pt]
	@in_tran_type					NVARCHAR(3) = '342',
	@in_wh_id						NVARCHAR(30),
	@in_device_id					NVARCHAR(30),
	@in_employee_id					NVARCHAR(30),
	@in_fork_id						NVARCHAR(50),
	@out_sys_shortmsg				NVARCHAR(20)	OUTPUT,
	@out_deadlock_flag				INT				OUTPUT,
/*END OF COMMON INPUTS*/
	@in_parent_hu_id				NVARCHAR(22),
	@in_load_id						NVARCHAR(30),
	@in_suggested_pt				NVARCHAR(22),
	@in_location_id					NVARCHAR(50),
	@out_parent_hu_id				NVARCHAR(30)	OUTPUT,
	@out_door_location				NVARCHAR(50)	OUTPUT,
	@out_lpn_count					INT				OUTPUT,
	@out_flag_offload_needed		INT				OUTPUT,							--MAMT 2015.09.28
	@out_offload_lpn_count			INT				OUTPUT,							--MAMT 2015.09.30
	@out_offload_customer			NVARCHAR(50)	OUTPUT,							--MAMT 2015.09.30
	@out_flag_rf_initiated_loads	BIT				OUTPUT,
	@out_carrier_code				NVARCHAR(30)	OUTPUT,
	@out_flag_enforce_staging		BIT				OUTPUT,
	@in_debug_flag					BIT				= 'false',
	@out_customer_name				NVARCHAR(30)	OUTPUT,
	@out_pir_lpn_flag				INT				OUTPUT			--JEB 2020.06.11
,	@out_pir_conf_flag				INT				OUTPUT			--JEB 2020.06.23
,	@out_pir_item_count				INT				OUTPUT			--ZRB 2023.12.13
,	@out_pir_lpn					NVARCHAR(22)	OUTPUT
,	@out_pir_item_number			NVARCHAR(30)	OUTPUT
,	@out_pir_quantity_str			NVARCHAR(10)	OUTPUT
,	@out_pir_quantity				INT				OUTPUT
,	@out_apt_location				NVARCHAR(50)	OUTPUT

AS 

/*************************************************************************************************************************
Purpose: This stored procedure verifies that the entered pt is the suggested pallet and in the suggested location.
**************************************************************************************************************************
STATEMENT
(
    DECLARE
         @out_sys_shortmsg NVARCHAR(20)
        ,@out_deadlock_flag INT
        ,@out_parent_hu_id NVARCHAR(30)
        ,@out_door_location NVARCHAR(50)
        ,@out_lpn_count INT
        ,@out_flag_offload_needed INT
        ,@out_offload_lpn_count INT
        ,@out_offload_customer NVARCHAR(50)
        ,@out_flag_rf_initiated_loads INT
        ,@out_carrier_code NVARCHAR(30)
        ,@out_flag_enforce_staging INT
        ,@out_customer_name NVARCHAR(30)
		,@out_pir_lpn_flag				INT
	,	@out_pir_conf_flag				INT				
	,	@out_pir_lpn					NVARCHAR(22)	
	,	@out_pir_item_number			NVARCHAR(30)	
	,	@out_pir_quantity_str			NVARCHAR(10)	
	,	@out_pir_quantity				INT		
	,	@out_apt_location				NVARCHAR(50)		
        
    EXEC usp_ldng_val_pt
         :Transaction Code: /* @in_tran_type */
        ,:Warehouse ID: /* @in_wh_id */
        ,:Device ID: /* @in_device_id */
        ,:User ID: /* @in_employee_id */
        ,:Fork ID: /* @in_fork_id */
        ,@out_sys_shortmsg OUTPUT
        ,@out_deadlock_flag OUTPUT
        ,:Dialog Field: /* @in_parent_hu_id */
        ,:Load ID: /* @in_load_id */
        ,:Parent HU ID: /* @in_suggested_pt */
        ,:Location ID: /* @in_location_id */
        ,@out_parent_hu_id OUTPUT
        ,@out_door_location OUTPUT
        ,@out_lpn_count OUTPUT
        ,@out_flag_offload_needed OUTPUT
        ,@out_offload_lpn_count OUTPUT
        ,@out_offload_customer OUTPUT
        ,@out_flag_rf_initiated_loads OUTPUT
        ,@out_carrier_code OUTPUT
        ,@out_flag_enforce_staging OUTPUT
        ,'false'
        ,@out_customer_name  OUTPUT
		,@out_pir_lpn_flag	OUTPUT
	,	@out_pir_conf_flag		OUTPUT
	,	@out_pir_lpn			OUTPUT
	,	@out_pir_item_number	OUTPUT
	,	@out_pir_quantity_str	OUTPUT
	,	@out_pir_quantity		OUTPUT
	,	@out_apt_location		OUTPUT

    SELECT
         @out_sys_shortmsg
        ,@out_deadlock_flag
        ,@out_parent_hu_id
        ,@out_door_location
        ,@out_lpn_count
        ,@out_flag_offload_needed
        ,@out_offload_lpn_count
        ,@out_offload_customer
        ,@out_flag_rf_initiated_loads
        ,@out_carrier_code
        ,@out_flag_enforce_staging
        ,@out_customer_name
		,@out_pir_lpn_flag
	,	@out_pir_conf_flag		
	,	@out_pir_lpn			
	,	@out_pir_item_number	
	,	@out_pir_quantity_str	
	,	@out_pir_quantity		
	,	@out_apt_location
)
RETURNS
(
     :SYS_SHORTMSG: /* @out_sys_shortmsg */
    ,:Deadlock Flag: /* @out_deadlock_flag */
    ,:Parent HU ID: /* @out_parent_hu_id */
    ,:Door Location: /* @out_door_location */
    ,:LPN Count: /* @out_lpn_count */
    ,:FLAG Offload Needed: /* @out_flag_offload_needed */
    ,:Offload LPN Count: /* @out_offload_lpn_count */
    ,:Offload Customer Name: /* @out_offload_customer */
    ,:FLAG RF Initiated Loads: /* @out_flag_rf_initiated_loads */
    ,:Carrier Code: /* @out_carrier_code */
    ,:FLAG Enforce Staging: /* @out_flag_enforce_staging */
    ,:Customer Name:
	,:FLAG PIR LPN:
	,:FLAG PIR Confirm:
	,:HU ID:
	,:Item Number:
	,:Quantity Str:
	,:Quantity:
	,:APT Location:
)


Version			Date			Modified By					Comments
------------------------------------------------------------------------------------------------------------------------
1.0				2019-09-10		Sandi Bagchi				Initial Creation: Loading
				2019-10-02		Lila Van Court				Modified to not use usp_move_pt to move the pallet to fork.  Added fields to tran logging
				2019-11-04		Lila Van Court				Removed unnecessary join to t_location. Join on sto and pkd to get orders for the LPN, since control number is not used
				2020.02.11		JEB							APT hook
				2020-03-19		Lila Van Court				Added tracking number to tran log
				2020-05-11		TAT							Add stop to customer name. This will dispaly the stop number to the loader.
				2020-05-17		BCD							Added call to print pallet stop label
				2020-05-22		LVC							Removed printing logic since it will happen later in the process
				2020.06.25		JEB							Check if the pallet is a PIR Pallet that skipped Pick to Pallet
				2020.07.16		LVC							Use qty from t_stored_item instead of t_pick_detail for PIR qty
				2020.08.07		JEB							Exclude Retail LTL pallets with 42s built to them, but not started in build pallet/pick to pallet yet.
				2020.09.15		TAT							Update to use flow path on t_ship_via.
				2020.09.17		LVC							Validate that pallet_build_status = 'C' or 'S' (HJ-1158)
				2020.10.02		LVC							Ignore picks in CANCELED status (1 'L') when checking if pallet is PACKED
				2021.02.17		JEB							Prevent pickup of pallets still requiring Outbound VAS (HJ-416)
				2021.03.24		LVC							When logging transaction, only log most relevant load/shipment if order is on multiple loads to prevent duplicate records for the same STO item (HJ-2645)
				2021.04.30		JEB							Account for wh processing type override (HJ-2950)
				2021.05.12		PCB							Rework HJ-2950 to use t_order.wh_processing_type
				2021.07.15		LVC/ZAJ/PCB					Improve performance with DISTINCT to select less rows	(HJ-3785) LVC 20210714
				2021.11.05      SMS							Validate Pallet location type is <> N  HJ-4396
				2021.11.18		BCD							Valdiidate that order ship confirmed prior to loading if on ship via that requires it (HJ-4534)
				2022.04.06		ZRB							Fixed validation that pallets are part of load
				2022.08.01		BCD							Remove JOIN to t_customer.wh_id and added ISNULL for t_order.stop when pulling customer name (HJ-5609)
				2023.07.03		BCD							Default to suggested pallet first not entered value. Parameter sniffing. (HJ-6991)
				2023.12.13		ZRB							Multi PIR flag (HJ-7794)
************************************************************************************************************************/


BEGIN
	SET NOCOUNT ON
		

	BEGIN TRY
		
		DECLARE 
			-- Error handling
			 @error_num							INT
			,@error_msg							NVARCHAR(MAX)
			-- Control values
			,@control_type						NVARCHAR(20)
			,@description						NVARCHAR(30)
			,@f1								FLOAT
			-- Transaction logging
			,@out_start_datetime				DATETIME
			,@out_elapsed						INT
			,@out_end_datetime					DATETIME
			,@tran_desc							NVARCHAR(50)
			-- Process logic
			,@parent_hu_id						NVARCHAR(22)
			,@order_number						NVARCHAR(30)
			,@plt_loc							NVARCHAR(50)
			,@loc_type							NCHAR(1)
			,@loc_subtype						NVARCHAR(10)
			,@door_loc							NVARCHAR(50)
			,@load_number						BIGINT
			,@proc_id							NVARCHAR(128)
			,@vas_task							NVARCHAR(2)
			,@plt_group							NVARCHAR(20)
			,@packhold_order					INT
			,@carrier_group						NVARCHAR(100)
			,@current_loc						NVARCHAR(50)
			,@plt_group_upstream_containers		INT
			,@plt_group_multi_grid_in_grid		INT
			,@plt_group_remaining_in_grid		INT
			,@pallet_batch_id					NVARCHAR(22)		--BCD 2020.05.17
			,@label_printer_id					NVARCHAR(50)		--BCD 2020.05.17
			,@multiple_formats					TINYINT				--BCD 2020.05.17
		,	@wh_type							NVARCHAR(10) --dc_type		--JEB 2020.08.07
		--APT values
		,	@door								NVARCHAR(50)
		--BCD 2023.07.03
		,	@local_tran_type					NVARCHAR(3)
		,	@local_wh_id						NVARCHAR(30)
		,	@local_device_id					NVARCHAR(30)
		,	@local_employee_id					NVARCHAR(30)
		,	@local_fork_id						NVARCHAR(50)
		,	@local_parent_hu_id					NVARCHAR(22)
		,	@local_load_id						NVARCHAR(30)
		,	@local_suggested_pt					NVARCHAR(22)
		,	@local_location_id					NVARCHAR(50)
		,	@local_debug_flag					BIT


		SET @out_flag_offload_needed = 0										--MAMT 2015.09.28
		SET @out_pir_lpn_flag = 0
		SET @out_pir_conf_flag = 0

		SET @local_tran_type	= @in_tran_type	
		SET @local_wh_id		= @in_wh_id		
		SET @local_device_id	= @in_device_id	
		SET @local_employee_id	= @in_employee_id	
		SET @local_fork_id		= @in_fork_id		
		SET @local_parent_hu_id	= @in_parent_hu_id	
		SET @local_load_id		= @in_load_id		
		SET @local_suggested_pt	= @in_suggested_pt	
		SET @local_location_id	= @in_location_id	
		SET @local_debug_flag   = @in_debug_flag



		IF ISNULL(@local_load_id,'') <> ''
		BEGIN
			SET @load_number = CAST(@local_load_id AS BIGINT)
		END

		--JEB 2020.08.07
		--GET WH TYPE
		SELECT @wh_type = ISNULL(dc_type ,'')
		FROM t_whse WITH (NOLOCK)
		WHERE wh_id = @local_wh_id

		--MJM 20200520 - Default to input pallet in case of error
		SELECT @out_parent_hu_id = ISNULL(@local_suggested_pt, @local_parent_hu_id)	--BCD 2023.07.03

		--Get pallet info
		SELECT TOP (1)
			 @parent_hu_id		= parent_hu_id
			,@order_number		= control_number
			,@plt_loc			= loc.location_id
			,@loc_type			= loc.[type]
			,@loc_subtype		= loc.subtype
			,@plt_group			= orm.pallet_group
			,@packhold_order	= 0 --CASE ISNULL(orm.packhold_status,'') WHEN 'ACTIVE' THEN 1 ELSE 0 END
		FROM t_hu_master hum WITH (NOLOCK)
		INNER JOIN t_stored_item sto WITH (NOLOCK)		--LVC 20191104 Join on sto and pkd to get orders for LPN, since control number is not used
				ON hum.wh_id = sto.wh_id
				AND hum.hu_id = sto.hu_id
		INNER JOIN t_pick_detail pkd WITH (NOLOCK)
			ON sto.wh_id = pkd.wh_id
			AND sto.[type] = pkd.pick_id
		INNER JOIN t_order orm (NOLOCK)
			/*ON hum.wh_id = orm.wh_id
			AND hum.control_number = orm.order_number*/
			ON pkd.wh_id = orm.wh_id
			AND pkd.order_number = orm.order_number
		INNER JOIN t_location loc WITH (NOLOCK)
			ON hum.location_id = loc.location_id
			AND hum.wh_id = loc.wh_id
		WHERE hum.parent_hu_id = @local_parent_hu_id
			AND hum.wh_id = @local_wh_id
		
		IF @@ROWCOUNT = 0
		BEGIN
			SET @out_sys_shortmsg = 'INVALID PALLET'
			GOTO EXITLABEL
		END

		--MJM 20200518 - Must scan prompted pallet
		IF @local_parent_hu_id <> ISNULL(@local_suggested_pt,'')
		BEGIN
			SELECT @out_sys_shortmsg = 'WRONG PALLET'
			GOTO EXITLABEL
		END


		--NRS 20170630	Unprocessed comments
		IF EXISTS
		(
			SELECT '8'
			FROM t_order_vas_code WITH (NOLOCK)
			WHERE wh_id = @local_wh_id
				AND order_number = @order_number
				AND vas_code = N'VASCOMMENT'
		)
		BEGIN						--2345678901234567890
			SET @out_sys_shortmsg = 'VAS TASKS NOT SET'
			GOTO EXITLABEL
		END
		
		--Check if on fork
		IF @loc_type = 'F' AND @plt_loc <> @local_fork_id							--MAMT 2015.10.06
		BEGIN
			SET @out_sys_shortmsg = 'PLT ON FORK'
			GOTO EXITLABEL
		END
		
		--Check if pallet is in Pack location  HJ-4396
		IF @loc_type = 'N' 
		BEGIN
			SET @out_sys_shortmsg = 'PACK DROP NOT DONE'
			GOTO EXITLABEL
		END

		--Check if on cart
		/*IF @loc_type = 'G'
		BEGIN
			SET @out_sys_shortmsg = 'PLT ON CART'
			GOTO EXITLABEL
		END*/
		IF EXISTS (SELECT 8 FROM t_cart_position WITH (NOLOCK) WHERE wh_id = @local_wh_id AND cart_id = @local_parent_hu_id)	--LVC 20191002
		BEGIN
			SET @out_sys_shortmsg = 'PLT ON CART'
			GOTO EXITLABEL
		END
		
		IF EXISTS 
		(	
			SELECT 1 
			FROM t_hu_master WITH (NOLOCK)
			WHERE wh_id = @local_wh_id
				AND type <> N'SO'
				AND parent_hu_id = @local_parent_hu_id
		)
		BEGIN
			SET @out_sys_shortmsg = 'ALL LPNS MUST BE SO'
			GOTO EXITLABEL
		END		
		
		IF EXISTS 
		(	
			SELECT 1 
			FROM t_hu_master hum WITH (NOLOCK)
				INNER JOIN t_stored_item sto (NOLOCK)	--NRS 20170710	Added sto and more pkd.status
					ON hum.wh_id = sto.wh_id
					AND hum.hu_id = sto.hu_id
				INNER JOIN t_pick_detail pkd WITH (NOLOCK)
				   ON sto.[type] = pkd.pick_id
			WHERE hum.wh_id = @local_wh_id
				AND pkd.[status] NOT IN (N'PACKED',N'LOADED',N'SHORTED',N'SHIPPED',N'CANCELLED',N'CANCELED',N'BACKORDER',N'CLOSED') --LVC 20201002 Include CANCELED status with 1 L
				AND pkd.work_type <> N'27'		--JEB 2020.06.11 - ignore replens
				AND parent_hu_id = @local_parent_hu_id
		)
		BEGIN
			SET @out_sys_shortmsg = 'MUST BE PACKED'
			GOTO EXITLABEL
		END		

		--JEB 2020.08.07
		--VALIDATE THIS IS NOT A PALLET WITH 42s NOT STARTED IN BUILD PALLET/PICK TO PALLET
		IF --ISNULL(@wh_type,'') <> 'OPCO'		--JEB 2021.04.30
		--AND 
		EXISTS (	
			SELECT 1 
			FROM t_hu_master hum WITH (NOLOCK)
			INNER JOIN t_stored_item sto (NOLOCK)	--NRS 20170710	Added sto and more pkd.status
				ON  hum.wh_id = sto.wh_id
				AND hum.hu_id = sto.hu_id
			INNER JOIN t_pick_detail pkd WITH (NOLOCK)
				ON  sto.[type] = pkd.pick_id
				AND sto.wh_id = pkd.wh_id
			INNER JOIN t_pick_detail pkp WITH (NOLOCK)
				ON  pkp.wh_id = pkd.wh_id
				AND pkp.pallet_batch_id = pkd.pallet_batch_id
			INNER JOIN t_order orm WITH (NOLOCK)
				ON  orm.wh_id = pkp.wh_id
				AND orm.order_number = pkp.order_number
			INNER JOIN t_whse_route wr WITH (NOLOCK)
				ON  wr.src_wh_id = orm.wh_id
				AND wr.route_id = orm.route
			INNER JOIN t_ship_via sv WITH (NOLOCK)			--TAT 2020.09.15
				ON  wr.src_wh_id = sv.wh_id
				AND wr.ship_via = sv.ship_via
			LEFT OUTER JOIN t_carrier car WITH (NOLOCK)
				ON orm.carrier_code = car.carrier_code
			WHERE hum.wh_id = @local_wh_id
				AND hum.parent_hu_id = @local_parent_hu_id
				AND CASE	WHEN sv.ship_via = N'BWY' AND ISNULL(orm.flagship_processed_flag, 0) = 0 THEN N'PCL'	--LVC 20200508 Added flagship logic
							WHEN sv.ship_via = N'BWY' AND orm.flagship_processed_flag = 1 AND car.manifest_carrier_flag = 'Y' THEN N'PCL'
							WHEN sv.ship_via = N'BWY' AND orm.flagship_processed_flag = 1 AND ISNULL(car.manifest_carrier_flag, 'N') = 'N' THEN N'LTL'
							ELSE sv.flow_path END = N'LTL'	--TAT 2020.09.15
						--END IN ('LTL','ADD','WCL','SDT')
				AND pkd.[status] IN (N'RELEASED',N'PICKED',N'PENDING')
				--AND ((@wh_type = N'RETAIL' AND sv.wh_processing_type IS NULL) OR sv.wh_processing_type = 'RETAIL')		--JEB 2021.04.30
				AND (ISNULL(orm.wh_processing_type, @wh_type) = N'RETAIL')		--PCB 2021.05.12
		)
		BEGIN
			SET @out_sys_shortmsg = 'PT MUST BE COMPLETE'
			GOTO EXITLABEL
		END		

		--MJM 20200520 - Moving to top of sproc
		/*SELECT @label_printer_id = lbl_printer_id
		FROM t_location WITH (NOLOCK)
		WHERE wh_id = @local_wh_id
			AND location_id = @local_fork_id


		IF ISNULL(@label_printer_id, '') = '' 
			OR NOT EXISTS (SELECT 8 FROM t_lbl_printer (NOLOCK) WHERE wh_id = @local_wh_id AND printer_id = @label_printer_id)
		BEGIN
			SET @out_sys_shortmsg = 'LBL PRINTER NOT SET'
			GOTO EXITLABEL
		END*/	--LVC 20200522 Commented out since printing happens later and they are entering the printer.

		
		--Check if any order on pallet not assigned to load
		IF NOT EXISTS (	SELECT 1
						FROM t_hu_master hum WITH (NOLOCK)
						INNER JOIN t_stored_item sto WITH (NOLOCK)		--LVC 20191104 Join on sto and pkd to get orders for LPN, since control number is not used
							ON hum.wh_id = sto.wh_id
							AND hum.hu_id = sto.hu_id
						INNER JOIN t_pick_detail pkd WITH (NOLOCK)		--JEB 2020.06.11 - ANY STO NOT ON A PICK CAN BE IGNORED
							ON  sto.wh_id = pkd.wh_id
							AND sto.[type] = pkd.pick_id
						LEFT OUTER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
							ON pkd.wh_id = oso.wh_id--hum.control_number = oso.order_number
							AND pkd.order_number = oso.order_number--hum.wh_id = oso.wh_id
						LEFT OUTER JOIN t_outbound_load_shipments osl WITH (NOLOCK)
							ON oso.shipment_number = osl.shipment_number
							AND oso.wh_id = osl.wh_id
						WHERE hum.parent_hu_id = @local_parent_hu_id
						AND hum.wh_id = @local_wh_id
						AND pkd.work_type <> N'27'						--JEB 2020.06.11 - REPLENS CAN BE IGNORED
						AND ISNULL(osl.load_number,0) = @load_number 			--	Pallet needs to be on load OR
						  /* OR (@packhold_order = 0 AND osl.load_number IS NULL) */ ) --	Pallet not on a load and is not a pack and hold order -- ZRB 2022.04;06 removed load NULL check
		BEGIN
			SET @out_sys_shortmsg = 'PLT NOT FOR LOAD'
			GOTO EXITLABEL
		END --end check orders on load

		--Check that all LPNs that exist for the control_number don’t have a NULL pallet_build_status on t_hu_master
		IF EXISTS (	SELECT 1
					FROM t_hu_master hum WITH (NOLOCK)
					INNER JOIN t_stored_item sto WITH (NOLOCK)		--LVC 20191104 Join on sto and pkd to get orders for LPN, since control number is not used
						ON hum.wh_id = sto.wh_id
						AND hum.hu_id = sto.hu_id
					INNER JOIN t_pick_detail pkd WITH (NOLOCK)
						ON sto.wh_id = pkd.wh_id
						AND sto.[type] = pkd.pick_id
					INNER JOIN t_order orm (NOLOCK)
						/*ON hum.wh_id = orm.wh_id
						AND hum.control_number = orm.order_number*/
						ON pkd.wh_id = orm.wh_id
						AND pkd.order_number = orm.order_number
					INNER JOIN t_location loc WITH (NOLOCK)
						ON hum.location_id = loc.location_id
						AND hum.wh_id = loc.wh_id
					WHERE hum.parent_hu_id = @local_parent_hu_id
						AND hum.wh_id = @local_wh_id
						AND ISNULL(hum.pallet_build_status, '') NOT IN (N'C', N'S'))	--LVC 20200917 Only fully built if C or S status
		BEGIN
			SET @out_sys_shortmsg = 'PLT NOT FULLY BUILT'
			GOTO EXITLABEL
		END
		
		--2018.10.22 SRY - Do not allow loading to dock door when load is not in 'loading' status
		IF EXISTS 
		(	
			SELECT TOP (1)
				 load_number
				,[status]
				,door_loc_id
			FROM t_outbound_load WITH (NOLOCK)
			WHERE load_number = @load_number
				AND wh_id = @local_wh_id
				AND [status] <> N'LOADING' AND isnull(door_loc_id,N'') <> N''
		)
		BEGIN
			SET @out_sys_shortmsg = 'INVALID LOAD STATUS'
			GOTO EXITLABEL
		END

		--JEB 2021.02.17
		--DISPLAY ERROR IF OUTBOUND VAS IS STILL NEEDED
		IF EXISTS (
			SELECT 1
			FROM t_pick_detail pkd WITH (NOLOCK)
			INNER JOIN t_hu_master hum WITH (NOLOCK)
				ON  pkd.wh_id = hum.wh_id
				AND pkd.container_id = hum.hu_id
			INNER JOIN t_order orm WITH (NOLOCK)
				ON  orm.wh_id = pkd.wh_id
				AND orm.order_number = pkd.order_number
			INNER JOIN t_customer cus WITH (NOLOCK)
				ON cus.customer_code = orm.customer_code
			INNER JOIN t_customer_national ncs WITH (NOLOCK)
				ON ncs.customer_code = cus.consolidated_customer_number
			WHERE hum.wh_id = @local_wh_id
			  AND hum.parent_hu_id = @local_parent_hu_id
			  AND ISNULL(ncs.ob_vas_flag,0) > 0
			  AND ISNULL(pkd.ob_vas_processed_flag,0) = 0
		)
		BEGIN
			SET @out_sys_shortmsg = 'OB VAS REQUIRED'
			GOTO EXITLABEL
		END

		--BCD 2021.11.18
		--DISPLAY ERROR IF INVOICE REQUIRED PRIOR TO LOADING
		IF EXISTS (
			SELECT 1
			FROM t_order orm WITH (NOLOCK)
			INNER JOIN t_pick_detail pkd WITH (NOLOCK)
				ON	pkd.wh_id = orm.wh_id
				AND pkd.order_number = orm.order_number
			INNER JOIN t_hu_master hum WITH (NOLOCK)
				ON	hum.wh_id = pkd.wh_id
				AND hum.hu_id = pkd.container_id
			INNER JOIN t_whse_route wr WITH (NOLOCK)
				ON orm.wh_id = wr.src_wh_id
				AND orm.[route] = wr.route_id
			INNER JOIN t_ship_via sv WITH (NOLOCK)
				ON wr.src_wh_id = sv.wh_id
				AND wr.ship_via = sv.ship_via
			WHERE	orm.wh_id = @local_wh_id
				AND hum.parent_hu_id = @local_parent_hu_id
				AND orm.[status] NOT IN (N'SHIPPED', N'LOADED', N'CANCELED', N'CANCELLED')
				AND ISNULL(orm.ship_confirm_sent, 0) <> 1
				AND sv.pack_ship_confirm = 1
				AND NOT EXISTS (
					SELECT 1
					FROM t_pick_detail pkd2 WITH (NOLOCK)
					WHERE pkd2.wh_id = orm.wh_id
						AND pkd2.order_number = orm.order_number
						AND pkd2.[status] IN (N'PENDING', N'RELEASED', N'PICKED')
				)
			
		)
		BEGIN
			SET @out_sys_shortmsg = 'INVOICE REQUIRED'
			GOTO EXITLABEL
		END

		/************************************************************************************************************************|
		|	NRS 20170630																										 |
		|	VAS Locations																										 |
		|	0)	Now If there are order level VAS codes with VAS tasks V1 - V4 we will direct them to the associated locations.	 |
		|		With the exception of V2 task we do not mark these task complete. Therefor we determine when and where to take	 |
		|		the pallet based on its current location.																		 |
		|		A pallet with VAS tasks will be taken from the grid to the first vas location. Then the second and so forth. 	 |
		|		The assumtion is that if A pallet is in a Pack and hold, Dock staging or at the door that the pallet has been 	 |
		|		through the required VAS location.																				 |
		|																														 |
		|************************************************************************************************************************|
		|	NRS 20170410																										 |
		|	Suggested Door location																								 |
		|																														 |
		|	1)	Will be a door location if one is assigned and active.															 |
		|	2)	If a door is assigned but not active for loading, will direct the user to the stage loc assigned to the load.	 |
		|	3)	If no door is assigned, will direct the user to a pack and hold loation											 |
		|																														 |
		\************************************************************************************************************************/
	

		/* Not required as per Max

		-- 0)	Check VAS locations

		SELECT TOP(1)
			@vas_task = task_type
		FROM t_order_vas_code (NOLOCK)
		WHERE wh_id = @local_wh_id
			AND order_number = @order_number
			AND (	(task_type IN ('V1','V2','V3','V4') AND @loc_type = 'S' AND (@loc_subtype = 'B' OR @loc_subtype = 'E') ) 
				OR	(task_type IN ('V2','V3','V4') AND ( (@loc_type = 'V' AND @loc_subtype = '1') OR (@loc_type = 'S' AND @loc_subtype = 'E') ) )
				OR	(task_type IN ('V3','V4') AND ( (@loc_type = 'V' AND @loc_subtype = '2') OR (@loc_type = 'S' AND @loc_subtype = 'E') ) )
				OR	(task_type IN ('V4') AND ( (@loc_type = 'V' AND @loc_subtype = '3') OR (@loc_type = 'S' AND @loc_subtype = 'E') ) )
				)
		ORDER BY 
			CASE task_type
				WHEN 'V1' THEN 1 
				WHEN 'V2' THEN 2
				WHEN 'V3' THEN 3
				WHEN 'V4' THEN 4
				ELSE 5
			END

	

		IF @vas_task IS NOT NULL
		BEGIN 
			SELECT TOP 1
				@door_loc = location_id
			FROM t_location (NOLOCK)
			WHERE wh_id = @local_wh_id
				AND c1 = @vas_task

			IF @door_loc IS NOT NULL
			BEGIN
				GOTO MOVE
			END
		END
		
		*/



		IF @load_number IS NOT NULL
		BEGIN
			SELECT TOP 1
				@door_loc = door_loc_id --stage_loc_id
			FROM t_outbound_load ol WITH (NOLOCK)
			/*INNER JOIN t_location loc (NOLOCK)
				ON ol.wh_id = loc.wh_id
				AND ol.door_loc_id = loc.location_id--ol.stage_loc_id = loc.location_id*/	--LVC 20191104 Don't need to join
			WHERE ol.load_number = @load_number
				AND ol.wh_id = @local_wh_id
				AND ol.[status] IN (N'STAGING',N'LOADING')
				--AND loc.location_id <> ISNULL(@plt_loc,'')	--NRS 20170803	Dont direct them to set it back down --LVC 20191002 Haven't moved it yet?

		END
		ELSE
		BEGIN
			-- 1)	Get location for door
			IF @door_loc IS NULL
			BEGIN
				SELECT TOP 1
					@door_loc = door_loc_id
				FROM t_outbound_load ol WITH (NOLOCK)
				INNER JOIN t_location loc (NOLOCK)
					ON ol.wh_id = loc.wh_id
					AND ol.door_loc_id = loc.location_id
				WHERE ol.load_number = @load_number
					AND ol.wh_id = @local_wh_id
					AND ol.[status] = N'LOADING'
			END 

			-- 2)	Get staging location
			IF @door_loc IS NULL
			BEGIN
				SELECT TOP 1
					@door_loc = stage_loc_id
				FROM t_outbound_load ol WITH (NOLOCK)
				INNER JOIN t_location loc (NOLOCK)
					ON ol.wh_id = loc.wh_id
					AND ol.stage_loc_id = loc.location_id
				WHERE ol.load_number = @load_number
					AND ol.wh_id = @local_wh_id
					AND ol.[status] = N'STAGING'
					AND loc.location_id <> ISNULL(@plt_loc,'')	--NRS 20170803	Dont direct them to set if back down
			END
		END


		

		SELECT TOP(1)
			@carrier_group = COALESCE(NULLIF(car.scac_code,''),car.carrier_code)
		FROM t_hu_master hum WITH(NOLOCK)
		INNER JOIN t_stored_item sto WITH (NOLOCK)		--LVC 20191104 Join on sto and pkd to get orders for LPN, since control number is not used
							ON hum.wh_id = sto.wh_id
							AND hum.hu_id = sto.hu_id
		INNER JOIN t_pick_detail pkd WITH (NOLOCK)
			ON sto.wh_id = pkd.wh_id
			AND sto.[type] = pkd.pick_id
		INNER JOIN t_order orm WITH(NOLOCK)
			/*ON  orm.wh_id = hum.wh_id
			AND orm.order_number = hum.control_number*/
			ON pkd.wh_id = orm.wh_id
			AND pkd.order_number = orm.order_number
		LEFT OUTER JOIN t_carrier car (NOLOCK)
			ON orm.carrier_code = car.carrier_code
		WHERE hum.wh_id = @local_wh_id
			AND hum.parent_hu_id = @local_parent_hu_id


		GROUP BY hum.wh_id 
				--,COALESCE(NULLIF(car.carrier_group,''),car.carrier_code)
				,COALESCE(NULLIF(car.scac_code,''),car.carrier_code)
		ORDER BY COUNT(DISTINCT hum.hu_id) DESC

		SET @out_carrier_code = LEFT(@carrier_group,30)

		
		/*SET THE OUT FLAG FOR IF THERE ARE LPNS ON THE PALLET THAT ARE ON ORDERS NOT DESIGNATED TO THE LOAD*/
		IF ISNULL(@load_number,-1) <> -1--ISNULL(@local_load_id,-1) <> -1	--LVC 20191002
		BEGIN
			SELECT TOP 1													--MAMT 2015.09.28
				@out_flag_offload_needed = CASE WHEN COUNT(DISTINCT hum.hu_id) > 0 THEN 1 ELSE 0 END,
				@out_offload_lpn_count = COUNT(DISTINCT hum.hu_id),
				@out_offload_customer = CASE COUNT(DISTINCT orm.customer_name)
											WHEN 0 THEN NULL
											WHEN 1 THEN MAX(orm.customer_name)
											ELSE 'MIXED CUSTOMER' END
			--MJM 20151019 - Changed to account for multi-shipment/load orders
			FROM t_hu_master hum WITH(NOLOCK)
			INNER JOIN t_stored_item sto WITH (NOLOCK)		--LVC 20191104 Join on sto and pkd to get orders for LPN, since control number is not used
							ON hum.wh_id = sto.wh_id
							AND hum.hu_id = sto.hu_id
			INNER JOIN t_pick_detail pkd WITH (NOLOCK)		--JEB 2020.06.11 - IGNORE INV STO
				ON sto.wh_id = pkd.wh_id
				AND sto.[type] = pkd.pick_id
			LEFT OUTER JOIN t_order orm WITH(NOLOCK)
				/*ON  orm.wh_id = hum.wh_id
				AND orm.order_number = hum.control_number*/
				ON pkd.wh_id = orm.wh_id
				AND pkd.order_number = orm.order_number
			WHERE hum.wh_id = @local_wh_id
				AND hum.parent_hu_id = @local_parent_hu_id
				AND pkd.work_type <> '27'					--JEB 2020.06.11 - IGNORE REPLENS
				AND NOT EXISTS (SELECT 8 FROM t_outbound_shipment_orders oso WITH (NOLOCK)
								INNER JOIN t_outbound_load_shipments ols WITH (NOLOCK)
									ON ols.wh_id = oso.wh_id
									AND ols.shipment_number = oso.shipment_number
								WHERE oso.wh_id = pkd.wh_id--hum.wh_id
								AND oso.order_number = pkd.order_number--hum.control_number
								AND ols.load_number = @load_number)
			ORDER BY COUNT(DISTINCT hum.hu_id) DESC
		END 
		ELSE 
		BEGIN
		
			SELECT TOP 1													--MAMT 2015.09.28
				@out_flag_offload_needed = CASE WHEN COUNT(DISTINCT hum.hu_id) > 0 THEN 1 ELSE 0 END,
				@out_offload_lpn_count = COUNT(DISTINCT hum.hu_id),
				@out_offload_customer = CASE COUNT(DISTINCT orm.customer_name)
											WHEN 0 THEN NULL
											WHEN 1 THEN MAX(orm.customer_name)
											ELSE 'MIXED CUSTOMER' END
			--MJM 20151019 - Changed to account for multi-shipment/load orders
			FROM t_hu_master hum WITH(NOLOCK)
			INNER JOIN t_stored_item sto WITH (NOLOCK)		--LVC 20191104 Join on sto and pkd to get orders for LPN, since control number is not used
				ON hum.wh_id = sto.wh_id
				AND hum.hu_id = sto.hu_id
			INNER JOIN t_pick_detail pkd WITH (NOLOCK)		--JEB 2020.06.11 - IGNORE INV STO
				ON sto.wh_id = pkd.wh_id
				AND sto.[type] = pkd.pick_id
			LEFT OUTER JOIN t_order orm WITH(NOLOCK)
				ON  orm.wh_id = pkd.wh_id--hum.wh_id
				AND orm.order_number = pkd.order_number--hum.control_number
			LEFT OUTER JOIN t_carrier car (NOLOCK)
				ON orm.carrier_code = car.carrier_code
			WHERE hum.wh_id = @local_wh_id
				AND hum.parent_hu_id = @local_parent_hu_id
				AND pkd.work_type <> '27'					--JEB 2020.06.11 - IGNORE REPLENS
				AND COALESCE(NULLIF(car.scac_code,''),car.carrier_code) <>  @carrier_group
			ORDER BY COUNT(DISTINCT hum.hu_id) DESC

			

		END



		-- If any order on pallet are not assigned to shipments on the load the system will direct
		-- them to error resolution location instead.
		-- If any LPN on pallet has been overpicked or the order is on CSR Hold the user is 
		-- directed to take the pallet to error resolution location instead (whse control).
		IF EXISTS (	SELECT 1
					FROM t_hu_master hum WITH (NOLOCK)
					INNER JOIN t_stored_item sto WITH (NOLOCK)
						ON hum.wh_id = sto.wh_id
						AND hum.hu_id = sto.hu_id
					INNER JOIN t_pick_detail pkd WITH (NOLOCK)
						/*ON hum.hu_id = pkd.container_id
						AND hum.wh_id = pkd.wh_id*/
						ON sto.wh_id = pkd.wh_id
						AND sto.[type] = pkd.pick_id
					INNER JOIN t_order o WITH (NOLOCK)
						ON pkd.wh_id = o.wh_id--hum.control_number = o.order_number		--LVC 20191104
						AND pkd.order_number = o.order_number--hum.wh_id = o.wh_id		--LVC 20191104
					LEFT OUTER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
						ON hum.control_number = oso.order_number
						AND hum.wh_id = oso.wh_id
					LEFT OUTER JOIN t_outbound_load_shipments osl WITH (NOLOCK)
						ON oso.shipment_number = osl.shipment_number
						AND oso.wh_id = osl.wh_id
					WHERE hum.parent_hu_id = @parent_hu_id
					AND hum.wh_id = @local_wh_id
					AND (
						pkd.picked_quantity > pkd.planned_quantity
						OR o.status IN (N'EBSHOLD', N'HOLD')))
			OR @out_flag_offload_needed = 1							--MAMT 2015.09.30
		BEGIN
			--If order on pallet for different load
			--Get warehouse control value for error res drop location
			SELECT @door_loc = loc.location_id
			FROM t_whse_control whc WITH (NOLOCK)
			INNER JOIN t_location loc WITH (NOLOCK)
				ON whc.c1 = loc.location_id
				AND whc.wh_id = loc.wh_id
			WHERE whc.control_type = N'PALLETER'
			AND whc.wh_id = @local_wh_id

			IF @@ROWCOUNT = 0
			BEGIN
				DELETE t_whse_control where control_type = 'PALLETER' and wh_id = @local_wh_id

				INSERT INTO t_whse_control (wh_id, control_type, description, allow_edit, c1)
				SELECT @local_wh_id, 'PALLETER', 'PT Error res location', 'Y', 'PTERR01'
				
				IF NOT EXISTS (	SELECT 1
								FROM t_location loc WITH (NOLOCK)
								WHERE location_id = N'PTERR01'
								AND wh_id = @local_wh_id )
				BEGIN
					INSERT INTO t_location
						(wh_id
						,location_id
						,description
						,type
						,subtype
						,item_hu_indicator
						,pallet_controlled
						--,check_digit
						--,spoken_location
						)
					SELECT
						 @local_wh_id, 
						 'PTERR01', 
						 'PT Error resolution 1', 
						 'S',
						 'E',
						 'H',
						 'Y'
						 --'01',
						 --'Pallet Error 1'
					SET @door_loc = 'PTERR01'
				END
			END
		END --end check orders on load



	MOVE:

		IF @local_debug_flag = 'true'
		BEGIN
			SELECT
				@door_loc	AS [@door_loc]
		END

		SET @out_parent_hu_id = @parent_hu_id
		SET @out_door_location = @door_loc
		
		SELECT @out_lpn_count = COUNT(DISTINCT hu_id)
		FROM t_hu_master WITH (NOLOCK)
		WHERE parent_hu_id = @parent_hu_id
		AND wh_id = @local_wh_id

		SELECT TOP 1 @out_customer_name = '(' + ISNULL(orm.stop, '0') + ') ' + cst.customer_name --TAT 2020.05.11 Add stop to output
		  FROM t_customer cst WITH (NOLOCK)
		 INNER JOIN t_order orm WITH (NOLOCK)
			ON orm.customer_code = cst.customer_code
		 -- AND orm.wh_id = cst.wh_id					--BCD 20220801
		 INNER JOIN t_pick_detail pkd WITH (NOLOCK)		--LVC 20191104 Join on pkd and sto to link orders with the LPN, since control number is not used
			ON orm.wh_id = pkd.wh_id
			AND orm.order_number = pkd.order_number
		 INNER JOIN t_stored_item sto WITH (NOLOCK)
			ON pkd.wh_id = sto.wh_id
			AND pkd.pick_id = sto.[type]
		 INNER JOIN t_hu_master hum WITH (NOLOCK)
			/*ON hum.control_number = orm.order_number
		   AND hum.wh_id = orm.wh_id*/
		   ON sto.wh_id = hum.wh_id
		   AND sto.hu_id = hum.hu_id
		 WHERE hum.wh_id = @local_wh_id
		   AND hum.parent_hu_id = @parent_hu_id




		/* Get TRX date/times */
	/*	EXECUTE usp_trn_calculate_times			--LVC 20191002 Moved further down
			@local_device_id,
			@local_employee_id,
			@local_wh_id,
			@out_sys_shortmsg		OUTPUT,
			@out_deadlock_flag	OUTPUT,
			@out_start_datetime	OUTPUT,
			@out_elapsed		OUTPUT,
			@out_end_datetime	OUTPUT

		IF ISNULL(@out_sys_shortmsg,'') <> '' OR @out_deadlock_flag = 1
		BEGIN
			GOTO EXITLABEL
		END	*/
		
		/*ASSIGN THE PALLET TO THE USER*/
		UPDATE TOP (1) opa											--MAMT 2015.09.30
		SET opa.parent_hu_id = @local_parent_hu_id
		FROM t_outbound_pallet_assign opa
		WHERE opa.wh_id = @local_wh_id
		  AND opa.employee_id = @local_employee_id
		  AND opa.[type] = N'LOADING'

		  /*
		SELECT TOP(1)
			@out_flag_rf_initiated_loads = 0 CASE ISNULL(emp.can_initiate_rf_load_flag,'N') 
												WHEN 'Y' THEN 1 
												ELSE 0 
											END
		FROM t_employee emp WITH (NOLOCK)
		WHERE emp.id = @local_employee_id

		*/

		--IF @out_flag_rf_initiated_loads = 'false' AND ISNULL(@out_door_location,'') = ''
		--BEGIN
		--	GOTO EXITLABEL
		--END

		/*IF THE PALLET IS ON THE USERS FORK THEN DO NOT RE-MOVE IT*/
		IF @plt_loc = @local_fork_id									--MAMT 2015.10.06
		BEGIN 
			GOTO APT -- EXITLABEL
		END

		--Move pallet to fork
		BEGIN TRAN

			SET @proc_id = OBJECT_NAME(@@PROCID)
			
		/*	EXEC dbo.usp_move_pallet			--LVC 20191002 Don't use usp_move_pallet to move the pallet
				@local_employee_id,
				@local_fork_id,
				@local_wh_id,
				@local_device_id,
				'342',
				@local_parent_hu_id,
				@local_fork_id,
				@out_start_datetime,
				@out_end_datetime,
				@out_sys_shortmsg OUTPUT,
				@proc_id 
				
				IF ISNULL(@out_sys_shortmsg,'') <> ''
			BEGIN
				IF @@TRANCOUNT > 1
					ROLLBACK TRANSACTION
				GOTO EXITLABEL
			END
				*/

			UPDATE hum
			SET pallet_build_status	= 'S',	-- 2017.08.10 EJK - Update the pallet build status to indicate leaving the grid/staging
				location_id = @local_fork_id
			FROM t_hu_master hum
			WHERE hum.wh_id = @local_wh_id
				AND hum.parent_hu_id = @local_parent_hu_id

			UPDATE sto
			SET location_id = @local_fork_id
			FROM t_stored_item sto
			INNER JOIN t_hu_master hum
			ON sto.wh_id = hum.wh_id
				AND sto.hu_id = hum.hu_id
			WHERE sto.wh_id = @local_wh_id
				AND hum.parent_hu_id = @local_parent_hu_id	

		COMMIT TRAN

		-- 2018.05.24 EJK - Update status of pallet group
		UPDATE pgm
		SET [status]	= 'LOADING'
		FROM t_pallet_group_master pgm
		WHERE pgm.pallet_group_id = @plt_group
			AND pgm.[status] NOT IN (N'LOADING',N'CLOSED')


		SELECT
			 @plt_group_upstream_containers	= COUNT(DISTINCT CASE WHEN ISNULL(hum.pallet_build_status,'') NOT IN ('S','G') THEN pkd.container_id ELSE NULL END)
			,@plt_group_multi_grid_in_grid	= 0 --COUNT(DISTINCT CASE WHEN ISNULL(hum.pallet_build_status,'') <> 'S' /* AND itm.multi_grid_loc = 1 */ THEN pkd.container_id ELSE NULL END)
			,@plt_group_remaining_in_grid	= COUNT(DISTINCT CASE WHEN ISNULL(hum.pallet_build_status,'') = 'G' THEN pkd.container_id ELSE NULL END)
		FROM t_pick_detail pkd WITH (NOLOCK)
		INNER JOIN t_item_master itm WITH (NOLOCK)
			ON pkd.wh_id = itm.wh_id
			AND pkd.item_number = itm.item_number
		INNER JOIN t_order orm WITH (NOLOCK)
			ON pkd.wh_id = orm.wh_id
			AND pkd.order_number = orm.order_number
		LEFT OUTER JOIN t_hu_master hum WITH (NOLOCK)
			ON pkd.wh_id = hum.wh_id
			AND pkd.container_id = hum.hu_id
		WHERE orm.wh_id = @local_wh_id
			AND orm.pallet_group = @plt_group
			AND pkd.[status] NOT IN (N'BACKORDER',N'CANCELLED',N'CANCELED',N'LOADED',N'SHIPPED',N'SHORTED')

		IF @plt_group_upstream_containers > 0
		BEGIN
			-- 2017.08.10 EJK - Release the location this pallet was in
			UPDATE TOP(1) loc
			SET  pallet_build_status		= 'C'
				,pallet_batch_id	= NULL
			FROM t_location loc
			WHERE loc.wh_id = @local_wh_id
				AND loc.location_id = @plt_loc
		END
		ELSE IF @plt_group_upstream_containers = 0
			AND @plt_group_multi_grid_in_grid = 0
			AND @plt_group_remaining_in_grid > 0 
		BEGIN
			-- 2017.08.10 EJK - Release any empty, assigned locations for the pallet group
			UPDATE loc
			SET  pallet_build_status		= 'C' --'CLEAR'
				--,pallet_build_status	= NULL
			FROM t_location loc
			WHERE loc.wh_id = @local_wh_id
				AND loc.pallet_batch_id = @plt_group
				AND NOT EXISTS
				(
					SELECT
						sto.item_number
					FROM t_stored_item sto WITH (NOLOCK)
					WHERE sto.wh_id = @local_wh_id
						AND sto.location_id = loc.location_id
				)
		END
		ELSE IF @plt_group_remaining_in_grid = 0
		BEGIN
			-- 2017.08.14 EJK - Release the entire pallet group's assignments
			UPDATE loc
			SET  pallet_build_status		= 'C' -- 'CLEAR'
				,pallet_batch_id	= NULL
			FROM t_location loc
			WHERE loc.wh_id = @local_wh_id
				AND loc.pallet_batch_id = @plt_group
		END
		
		--LVC 20191002 TRAN LOGGING
		SELECT @tran_desc = description
		FROM t_transaction WITH (NOLOCK)
		WHERE tran_type = @local_tran_type
			AND system_id = N'WA'

		IF @@ROWCOUNT = 0
		BEGIN
			SET @tran_desc = 'Loading (Pick)'

			INSERT INTO t_transaction (system_id, tran_type, description, send_to_adv_link, inventory_action, trk_tran_group_id, tran_process_type)
			VALUES ('WA', @local_tran_type, @tran_desc, 'NO', 'MOVE', NULL, NULL)
		END

		EXECUTE [dbo].[usp_trn_calculate_times]
			@local_device_id,
			@local_employee_id,
			@local_wh_id,
			@out_sys_shortmsg		OUTPUT,
			@out_deadlock_flag	OUTPUT,
			@out_start_datetime	OUTPUT,
			@out_elapsed		OUTPUT,
			@out_end_datetime	OUTPUT

		IF ISNULL(@out_sys_shortmsg,'') <> '' OR @out_deadlock_flag = 1
		BEGIN
			GOTO EXITLABEL
		END	

		INSERT INTO t_tran_log_holding
		(	tran_type,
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
			destination_hu_id,
			source_parent_hu_id,
			destination_parent_hu_id,
			source_storage_type,
			destination_storage_type,
			control_number,		--LVC 20210324
			item_number,
			lot_number,
			expiration_date,
			tran_qty,
			line_number,
			outbound_order_number,
			shipment_id,
			load_id,
			tracking_number,
			elapsed_time,
			sys_device,
			calling_procedure)
		SELECT
			@local_tran_type, --tran_type
			@tran_desc, --tran_desc
			CAST(@out_start_datetime AS DATE),--CONVERT(DATETIME,CONVERT(VARCHAR(10), @out_start_datetime,101)),		--start_tran_date,
			CAST(@out_start_datetime AS TIME),--CONVERT(DATETIME,CONVERT(VARCHAR(8), @out_start_datetime,108)),		--start_tran_time,
			CAST(@out_end_datetime AS DATE),--CONVERT(DATETIME,CONVERT(VARCHAR(10), @out_end_datetime,101)), --end_tran_date
			CAST(@out_end_datetime AS TIME),--CONVERT(DATETIME,CONVERT(VARCHAR(8), @out_end_datetime,108)), --end_tran_time
			@local_employee_id,
			sto.wh_id,
			@plt_loc,--location_id,	--source_location_id
			sto.location_id,	--destination_location_id
			sto.hu_id,			--source_hu_id
			sto.hu_id,			--destination_hu_id
			hum.parent_hu_id,
			hum.parent_hu_id,
			sto.[type],			--source_storage_type
			sto.[type],	--destination_storage_type
			sto.[type],			--control_number		--LVC 20210324 Added
			sto.item_number,
			sto.lot_number,
			ISNULL(sto.expiration_date, '1/1/1900'),
			sto.actual_qty,
			pkd.line_number,
			pkd.order_number,
			ls.shipment_number,--shipment_id
			ls.load_number,--load_id
			st.tracking_number,		--tracking_number	--LVC 20200319
			@out_elapsed,	--elapsed_time
			@local_device_id,
			OBJECT_NAME(@@PROCID)
		FROM t_hu_master hum WITH (NOLOCK)
		INNER JOIN t_stored_item sto WITH (NOLOCK)
		ON sto.wh_id = hum.wh_id
			AND sto.hu_id = hum.hu_id
		INNER JOIN t_pick_detail pkd WITH (NOLOCK)
		ON sto.wh_id = pkd.wh_id
			AND sto.[type] = pkd.pick_id
		/*LEFT OUTER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
		ON pkd.order_number = oso.order_number
			AND pkd.wh_id = oso.wh_id
		LEFT OUTER JOIN t_outbound_load_shipments osl WITH (NOLOCK)
		ON oso.shipment_number = osl.shipment_number
			AND oso.wh_id = osl.wh_id*/
		LEFT OUTER JOIN (SELECT ROW_NUMBER() OVER (PARTITION BY oso.wh_id, oso.order_number 
													ORDER BY CASE WHEN ol.load_number = @load_number THEN 0
																WHEN ol.[status] = N'LOADING' THEN 1
																WHEN ol.[status] IN (N'LOADED', N'OPEN') THEN 2
																ELSE 3 END,
															ol.load_number,
															osl.shipment_number
													) AS row_num,
								oso.wh_id,
								oso.order_number,
								osl.shipment_number,
								osl.load_number
							FROM (SELECT DISTINCT pkd.wh_id,			--LVC/ZAJ/PCB 2021.07.15
													pkd.order_number
									FROM t_hu_master hum WITH (NOLOCK)
									INNER JOIN t_pick_detail pkd WITH (NOLOCK)
									ON hum.wh_id = pkd.wh_id
											AND hum.hu_id = pkd.container_id
									WHERE hum.wh_id = @local_wh_id
											AND hum.parent_hu_id = @local_parent_hu_id
											AND pkd.[status] NOT IN (N'CANCELED', N'CANCELLED')
									) AS orm   --LVC 20210714 This limits the number of orders to look at for the joins
						INNER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
						ON orm.wh_id = oso.wh_id
							AND orm.order_number = oso.order_number
						INNER JOIN t_outbound_load_shipments osl WITH (NOLOCK)
						ON oso.shipment_number = osl.shipment_number
							AND oso.wh_id = osl.wh_id
						INNER JOIN t_outbound_load ol WITH (NOLOCK)
						ON osl.wh_id = ol.wh_id
							AND osl.load_number = ol.load_number
						WHERE oso.wh_id = @local_wh_id
						GROUP BY oso.wh_id,
							oso.order_number,
							osl.shipment_number,
							osl.load_number,
							ol.load_number,
							ol.[status]         --LVC 20210714 This reduces the number of rows returned (no duplicates)
						) AS ls			--LVC 20210324 Select most relevant load/shipment if order is on multiple loads
					ON pkd.order_number = ls.order_number
						AND pkd.wh_id = ls.wh_id
						AND ls.row_num = 1
		LEFT JOIN t_shipment_track st WITH (NOLOCK)		--LVC 20200319 Get tracking info
		 ON pkd.wh_id = st.wh_id
			AND pkd.order_number = st.order_number
			AND pkd.cartonization_container_id = st.hu_id
		WHERE hum.wh_id = @local_wh_id
		AND hum.parent_hu_id = @local_parent_hu_id

		APT:
		--GET DOOR FOR LOAD
		SELECT @door = door_loc_id
		FROM t_outbound_load WITH (NOLOCK)
		WHERE wh_id = @local_wh_id
		  AND load_number = @load_number

		--APT LOG
		EXEC [dbo].[usp_apt_act_ldg_pick_log]
			/*Standard Variables*/
				@out_sysshort			= @out_sys_shortmsg		OUTPUT	
			,	@out_deadlock_flag		= @out_deadlock_flag	OUTPUT
			,	@in_employee_id			= @local_employee_id	
			,	@in_device_id			= @local_device_id	
			,	@in_wh_id				= @local_wh_id		
			,	@in_fork_id				= @local_fork_id		
			/*Specific Variables*/	
			,	@in_location_id			= @plt_loc
			,	@in_door				= @door


		--LVC 20191002 Update location status
		EXEC [dbo].[usp_update_location_in_out]
			@out_sys_shortmsg	= @out_sys_shortmsg		OUTPUT,
			@out_deadlock_flag	= @out_deadlock_flag	OUTPUT,
			@in_wh_id			= @local_wh_id,
			@in_source_location	= @plt_loc,
			@in_dest_location	= @local_fork_id

		--BCD 2020.05.17 - Pull label printer and attempt to print the pallet stop label 4x6
		/*SELECT TOP 1 @pallet_batch_id = pallet_batch_id
		FROM t_pick_detail WITH (NOLOCK)
		WHERE wh_id = @local_wh_id
			AND container_id = @out_parent_hu_id
		
		--MJM 20200520 - Moving to top of sproc
		--SELECT @label_printer_id = lbl_printer_id
		--FROM t_location WITH (NOLOCK)
		--WHERE wh_id = @local_wh_id
		--	AND location_id = @local_fork_id


		--IF ISNULL(@label_printer_id, '') = '' 
		--	OR NOT EXISTS (SELECT 8 FROM t_lbl_printer (NOLOCK) WHERE wh_id = @local_wh_id AND printer_id = @label_printer_id)
		--BEGIN
		--	SET @out_sys_shortmsg = 'LBL PRINTER NOT SET'
		--	GOTO EXITLABEL
		--END

		EXEC [dbo].[vistar_print_pallet_stop_label] 
			@out_sysshort		  = @out_sys_shortmsg OUTPUT,
			@out_deadlock_flag	  = @out_deadlock_flag OUTPUT,
			@in_tran_type		  = @local_tran_type,
			@in_user_id			  = @local_employee_id,
			@in_device_id		  = @local_device_id,
			@in_wh_id			  = @local_wh_id,
			@in_fork_id			  = @local_fork_id,
			@in_printer_id		  = @label_printer_id,
			@in_format_file		  = 'VistarPalletStopLabel4x6.btw',
			@in_copies			  = 1,
			@in_pallet_batch_id	  = @pallet_batch_id,
			@in_pre_pick		  = 0,							
			@out_multiple_formats = @multiple_formats OUTPUT

			IF ISNULL(@out_sys_shortmsg, '') <> '' OR @out_deadlock_flag = 1
			BEGIN
				GOTO EXITLABEL
			END*/ --LVC 20200522 Commented out since this is called later

		--JEB 2020.06.11
		--CHECK FOR ANY RESIDUAL INVENTORY ON THE PALLET
			IF EXISTS(
				SELECT 1
				FROM t_hu_master hum WITH (NOLOCK)
				INNER JOIN t_stored_item sto WITH (NOLOCK)
					ON  sto.wh_id = hum.wh_id
					AND sto.hu_id = hum.hu_id
				INNER JOIN t_pick_detail pkd WITH (NOLOCK)
					ON  pkd.wh_id = sto.wh_id
					AND pkd.pick_id = sto.type
				INNER JOIN t_stored_item sto2 WITH (NOLOCK)
					ON  sto2.wh_id = hum.wh_id
					AND sto2.hu_id = hum.hu_id
					AND sto2.type <> pkd.pick_id
				LEFT OUTER JOIN t_pick_detail pkd2 WITH (NOLOCK)
					ON  pkd2.wh_id = sto2.wh_id
					AND pkd2.pick_id = sto2.type
				WHERE hum.wh_id = @local_wh_id
				  AND hum.location_id = @local_fork_id 
				  AND pkd.work_type = '47'
				  AND ISNULL(pkd2.work_type,'27') = '27'
			)
			BEGIN
				SET @out_pir_lpn_flag = 1

			END

		--JEB 2020.06.25
		--CHECK IF THE PALLET IS PIR AND SKIPPED PICK TO PALLET
		IF EXISTS(
			SELECT 1
			FROM t_hu_master hum WITH (NOLOCK)
			INNER JOIN t_stored_item sto WITH (NOLOCK)
				ON  sto.wh_id = hum.wh_id
				AND sto.hu_id = hum.hu_id
			INNER JOIN t_pick_detail pkd WITH (NOLOCK)
				ON  pkd.wh_id = sto.wh_id
				AND pkd.pick_id = sto.type
			WHERE hum.wh_id = @local_wh_id
			  AND hum.location_id = @local_fork_id 
			  AND pkd.bulk_pickup_flag = 1
		)
		BEGIN
			--GET OUTPUTS
			SELECT TOP 1
				@out_pir_lpn = hum.parent_hu_id
			,	@out_pir_item_number = sto.item_number
			,	@out_pir_quantity_str = CONVERT(NVARCHAR(10),SUM(sto.actual_qty/*pkd.picked_quantity*/ / uom.conversion_factor)) + ' ' + pkd.uom	--LVC 20200716 Use STO qty
			,	@out_pir_quantity = SUM(sto.actual_qty)--SUM(pkd.picked_quantity)		--LVC 20200716 Use STO qty
			FROM t_hu_master hum WITH (NOLOCK)
			INNER JOIN t_stored_item sto WITH (NOLOCK)
				ON  sto.wh_id = hum.wh_id
				AND sto.hu_id = hum.hu_id
			INNER JOIN t_pick_detail pkd WITH (NOLOCK)
				ON  pkd.wh_id = sto.wh_id
				AND pkd.pick_id = sto.type
			INNER JOIN t_item_uom uom WITH (NOLOCK)
				ON  uom.wh_id = pkd.wh_id
				AND uom.item_number = pkd.item_number
				AND uom.uom = pkd.uom
			WHERE hum.wh_id = @local_wh_id
			  AND hum.location_id = @local_fork_id 
			  AND pkd.bulk_pickup_flag = 1
			GROUP BY
				hum.parent_hu_id
			,	sto.item_number
			,	pkd.uom

			--GET OUTPUTS
			SELECT 
			  @out_pir_item_count = COUNT(DISTINCT sto.item_number) --ZRB 2023
			FROM t_hu_master hum WITH (NOLOCK)
			INNER JOIN t_stored_item sto WITH (NOLOCK)
				ON  sto.wh_id = hum.wh_id
				AND sto.hu_id = hum.hu_id
			INNER JOIN t_pick_detail pkd WITH (NOLOCK)
				ON  pkd.wh_id = sto.wh_id
				AND pkd.pick_id = sto.type
			INNER JOIN t_item_uom uom WITH (NOLOCK)
				ON  uom.wh_id = pkd.wh_id
				AND uom.item_number = pkd.item_number
				AND uom.uom = pkd.uom
			WHERE hum.wh_id = @local_wh_id
			  AND hum.location_id = @local_fork_id 
			  AND pkd.bulk_pickup_flag = 1
			GROUP BY
				hum.parent_hu_id


			--SET FLAG
			SET @out_pir_conf_flag = 1
			SET @out_apt_location = @plt_loc
		END

	END TRY
	BEGIN CATCH
		--PRINT 'ERROR'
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



