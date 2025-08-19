USE [AAD]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO


ALTER PROCEDURE [dbo].[usp_ldng_find_pt]
	@in_tran_type				NVARCHAR(3),
	@in_wh_id					NVARCHAR(30),
	@in_device_id				NVARCHAR(30),
	@in_employee_id				NVARCHAR(30),
	@in_fork_id					NVARCHAR(50),
	@out_sys_shortmsg			NVARCHAR(20)	OUTPUT,
	@out_deadlock_flag			INT				OUTPUT,
	@in_load_id					NVARCHAR(30),
	@out_flag_found				INT				OUTPUT,
	@out_flag_complete			INT				OUTPUT,											
	@out_parent_hu_id			NVARCHAR(22)	OUTPUT,
	@out_location_id			NVARCHAR(50)	OUTPUT,
	@out_right_flag				INT				OUTPUT,
	@out_assigned_flag			INT				OUTPUT,		--JEB 2021.03.09
	@out_customer_name			NVARCHAR(30)	OUTPUT,
	@out_calculated_cube		DECIMAL(15,2)	OUTPUT,		--BMV 2025.02.26
	@in_debug					INT = 0			

AS 

/*************************************************************************************************************************
PURPOSE: This stored procedure finds the next, if any exist, parent_hu_id to be loaded on the load.
*************************************************************************************************************************
BEGIN TRAN

	DECLARE @out_sys_shortmsg		NVARCHAR(20),
		@out_deadlock_flag			INT,
		@out_flag_found				INT,
		@out_flag_complete			INT,											
		@out_parent_hu_id			NVARCHAR(22),
		@out_location_id			NVARCHAR(50),
		@out_right_flag				INT,
		@out_assigned_flag			INT,
		@out_customer_name			NVARCHAR(30),
		@out_calculated_cube		DECIMAL(15,2)

	EXEC [dbo].[usp_ldng_find_pt]
		@in_tran_type				= '',
		@in_wh_id					= 'DE',
		@in_device_id				= 'VT_008',
		@in_employee_id				= 'LILA',
		@in_fork_id					= 'LILA',
		@out_sys_shortmsg			= @out_sys_shortmsg		OUTPUT,
		@out_deadlock_flag			= @out_deadlock_flag	OUTPUT,
		@in_load_id					= '293',
		@out_flag_found				= @out_flag_found		OUTPUT,
		@out_flag_complete			= @out_flag_complete	OUTPUT,											
		@out_parent_hu_id			= @out_parent_hu_id		OUTPUT,
		@out_location_id			= @out_location_id		OUTPUT,
		@out_right_flag				= @out_right_flag		OUTPUT,
		@out_assigned_flag			= @out_assigned_flag	OUTPUT,
		@out_customer_name			= @out_customer_name	OUTPUT,
		@out_calculated_cube		= @out_calculated_cube  OUTPUT,
		@in_debug					= 1 

	SELECT @out_sys_shortmsg		AS out_sys_shortmsg,
		@out_deadlock_flag			AS out_deadlock_flag,
		@out_flag_found				AS out_flag_found,
		@out_flag_complete			AS out_flag_complete,											
		@out_parent_hu_id			AS out_parent_hu_id,
		@out_location_id			AS out_location_id,
		@out_right_flag				AS out_right_flag,
		@out_assigned_flag			AS out_assigned_flag,
		@out_customer_name			AS out_customer_name
		@out_calculated_cube		AS out_calculated_cube		


ROLLBACK TRAN
*************************************************************************************************************************
Version			Date			Modified By					Comments
1.0				2019-08-30		Sandi Bagchi				Initial Creation: Loading
				2019-10-18		Lila Van Court				Update load status to LOADED when load is complete.
				2019-11-04		Lila Van Court				Join on sto and pkd to get orders for LPN, since control number is not used
				2019-12-11		Lila Van Court				Only look at packed LPNs
				2020-02-06		Lila Van Court				Check that there are no unpicked picks before marking loads as loaded.
				2020-05-12		TAT							Order results to load the pallets in load order (4,3,2,1)
				2020.08.07		JEB							Exclude Retail LTL pallets with 42s built to them, but not started in build pallet/pick to pallet yet.
				2020.09.15		TAT							Update to use flow_path on t_ship_via HJ-992
				2020.09.17		LVC							Pallet build status needs to be C or S (HJ-1158)
				2020.09.21		LVC							Do not mark load as completed if there are unreleased orders on it (HJ-1177)
				2020.10.02		LVC							Ignore picks in CANCELLED status (2 'L's) when checking for next load sequence
				2020.10.06		JEB							Allow loading by side, output the side for the pallet
				2020.10.30		LVC							Don't enforce load sequence if RETAIL whse and there are no STD route types on the load (HJ-1554)
				2021.02.11		LVC							Generate BOL if RETAIL and load is fully loaded (and not previously set to LOADED) (HJ-2072)
				2021.02.17		JEB							Prevent finding pallets still requiring outbound VAS (HJ-416)
				2021.03.09		JEB							Check if the next pallets are already assigned (HJ-2562)
				2021.04.30		JEB							Account for wh processing type override (HJ-2950)
				2021.05.12		PCB							Rework HJ-2950 to use t_order.wh_processing_type
				2021.10.07		LVC							Further rework for HJ-2950 to use t_order.wh_processing_type
				2022.08.01		BCD							Added @out_customer_name OUTPUT to capture and display sooner on RF (HJ-5609)
				2025.03.03		BMV							Added Calculated Cube (HJ-10121) 
************************************************************************************************************************/

BEGIN
	SET NOCOUNT ON
		

	BEGIN TRY
		
		DECLARE 
			@error_num			INT,
			@error_msg			NVARCHAR(MAX),
		/*WORKING VARS*/
			@door_loc			NVARCHAR(50),
			@err_loc			NVARCHAR(50),
			@load_number		BIGINT,
			@row_count			INT = 0,			--MAMT 2015.09.28
			@load_status		NVARCHAR(20),		--NRS 20170413
			@next_sequence		NVARCHAR(20),		--MJM 20200517
			@pt_sequence		NVARCHAR(20)		--MJM 20200517
		,	@wh_type			NVARCHAR(10) --dc_type		--JEB 2020.08.07
		,	@assigned			INT					--JEB 2021.03.09
		,	@first_side_assign	INT					--JEB 2021.03.19
		--next sequence by side validation			--JEB 2020.10.06
		,	@next_seq_lft		NVARCHAR(20)
		,	@next_seq_rt		NVARCHAR(20)
		,	@check_side_flag	INT	
		,	@skip_seq_flag		INT					--LVC 20201030		

		SELECT
			@out_flag_found = 0,
			@out_flag_complete = 0					--MAMT 2015.09.30
		,	@check_side_flag = 0
		,	@skip_seq_flag = 0						--LVC 20201030
		,	@out_assigned_flag = 0					--JEB 2021.03.10
			
		SET @load_number = CONVERT(BIGINT, @in_load_id)
		
		--Get location for door
		SELECT TOP 1
			 @door_loc = door_loc_id
			,@load_status = status
		FROM t_outbound_load ol WITH (NOLOCK)
		WHERE ol.load_number = @load_number
		AND ol.wh_id = @in_wh_id

		IF @load_status = 'LOADED'
		BEGIN 
			SET @out_flag_complete = 1
			GOTO EXITLABEL
		END

		--JEB 2020.08.07
		--GET WH TYPE
		SELECT @wh_type = ISNULL(dc_type ,'')
		FROM t_whse WITH (NOLOCK)
		WHERE wh_id = @in_wh_id

		--Get warehouse control value for error res drop location
		SELECT @err_loc = loc.location_id
		FROM t_whse_control whc WITH (NOLOCK)
		INNER JOIN t_location loc WITH (NOLOCK)
			ON whc.c1 = loc.location_id
			AND whc.wh_id = loc.wh_id
		WHERE whc.control_type = N'PALLETER'
		AND whc.wh_id = @in_wh_id

		--LVC 20201030 Don't enforce load sequence in RETAIL whse if there are no STD route types on the load
		IF --@wh_type = N'RETAIL'
		EXISTS(
			SELECT 1
			FROM /*t_whse_route wr WITH (NOLOCK)	--LVC 20211007
			INNER JOIN*/ t_order orm WITH (NOLOCK)
				--ON orm.wh_id = wr.src_wh_id
				--AND orm.[route] = wr.route_id	--LVC 20211007
			INNER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
				ON oso.wh_id = orm.wh_id
				AND oso.order_number = orm.order_number
			INNER JOIN t_outbound_load_shipments ols WITH (NOLOCK)
				ON ols.wh_id = oso.wh_id
				AND ols.shipment_number = oso.shipment_number
			/*INNER JOIN t_ship_via sv WITH (NOLOCK)
				ON  sv.wh_id = wr.src_wh_id
				AND sv.ship_via = wr.ship_via*/	--LVC 20211007
			WHERE ols.wh_id = @in_wh_id
				AND ols.load_number = @load_number
				AND orm.[status] NOT IN (N'CANCELED', N'CANCELLED', N'SHIPPED')
				AND ISNULL(orm.wh_processing_type, @wh_type) = N'RETAIL'--((@wh_type = N'RETAIL' AND sv.wh_processing_type IS NULL) OR sv.wh_processing_type = N'RETAIL')	--LVC 20211007
		)
			AND NOT EXISTS (SELECT 8 FROM t_whse_route wr WITH (NOLOCK)
							INNER JOIN t_order orm WITH (NOLOCK)
								ON orm.wh_id = wr.src_wh_id
								AND orm.[route] = wr.route_id
							INNER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
								ON oso.wh_id = orm.wh_id
								AND oso.order_number = orm.order_number
							INNER JOIN t_outbound_load_shipments ols WITH (NOLOCK)
								ON ols.wh_id = oso.wh_id
								AND ols.shipment_number = oso.shipment_number
							WHERE ols.wh_id = @in_wh_id
								AND ols.load_number = @load_number
								AND orm.[status] NOT IN (N'CANCELED', N'CANCELLED', N'SHIPPED')
								AND wr.route_type = N'STD'
								)
		BEGIN
			SET @skip_seq_flag = 1
		END

		IF @skip_seq_flag = 0	--LVC 20201030
		BEGIN
			--MJM 20200517
			SELECT @next_sequence = MAX(load_sequence)
				FROM t_pick_detail pkd WITH (NOLOCK)
			INNER JOIN t_order orm WITH (NOLOCK)
				ON orm.wh_id = pkd.wh_id
				AND orm.order_number = pkd.order_number
			INNER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
				ON oso.wh_id = orm.wh_id
				AND oso.order_number = orm.order_number
			INNER JOIN t_outbound_load_shipments ols WITH (NOLOCK)
				ON ols.wh_id = oso.wh_id
				AND ols.shipment_number = oso.shipment_number
			WHERE pkd.wh_id = @in_wh_id
				AND ols.load_number = @load_number
				AND pkd.status NOT IN (N'LOADED',N'CANCELED',N'CANCELLED',N'SHIPPED')	--LVC 20201002 Include CANCELLED status (2 Ls)

			--JEB 2020.10.06
			--NEXT SEQ LEFT
			SELECT @next_seq_lft = MAX(load_sequence)
				FROM t_pick_detail pkd WITH (NOLOCK)
			INNER JOIN t_order orm WITH (NOLOCK)
				ON orm.wh_id = pkd.wh_id
				AND orm.order_number = pkd.order_number
			INNER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
				ON oso.wh_id = orm.wh_id
				AND oso.order_number = orm.order_number
			INNER JOIN t_outbound_load_shipments ols WITH (NOLOCK)
				ON ols.wh_id = oso.wh_id
				AND ols.shipment_number = oso.shipment_number
			WHERE pkd.wh_id = @in_wh_id
				AND ols.load_number = @load_number
				AND pkd.status NOT IN (N'LOADED',N'CANCELED',N'CANCELLED',N'SHIPPED')
				AND pkd.load_sequence % 2 = 0

			--NEXT SEQ RIGHT
			SELECT @next_seq_rt = MAX(load_sequence)
				FROM t_pick_detail pkd WITH (NOLOCK)
			INNER JOIN t_order orm WITH (NOLOCK)
				ON orm.wh_id = pkd.wh_id
				AND orm.order_number = pkd.order_number
			INNER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
				ON oso.wh_id = orm.wh_id
				AND oso.order_number = orm.order_number
			INNER JOIN t_outbound_load_shipments ols WITH (NOLOCK)
				ON ols.wh_id = oso.wh_id
				AND ols.shipment_number = oso.shipment_number
			WHERE pkd.wh_id = @in_wh_id
				AND ols.load_number = @load_number
				AND pkd.status NOT IN (N'LOADED',N'CANCELED',N'CANCELLED',N'SHIPPED')
				AND pkd.load_sequence % 2 = 1

		END

		IF @in_debug > 0
		BEGIN
			SELECT @skip_seq_flag AS [@skip_seq_flag], @next_sequence AS [@next_sequence], @next_seq_lft AS [@next_seq_lft], @next_seq_rt AS [@next_seq_rt]
		END
FIND_PT:																						--MAMT 2015.09.28

		--JEB 2021.03.10		--JEB 2021.03.19
		SELECT
			@out_parent_hu_id		= NULL
		,	@out_location_id		= NULL
		,	@pt_sequence 			= NULL
		,	@out_right_flag 		= NULL
		,	@assigned 				= NULL
		,	@out_customer_name		= NULL														--BCD 2022.08.01
		
		--Find pallet for load not at door
		SELECT TOP 1
			@out_parent_hu_id = hum.parent_hu_id
		,	@out_location_id = hum.location_id
		,	@pt_sequence = pkd.load_sequence			--MJM 20200517
		,	@out_right_flag = pkd.load_sequence % 2
		,	@assigned = CASE WHEN opa.employee_id IS NOT NULL OR loc.[type] = 'F' THEN 1 ELSE 0 END
		,	@out_customer_name = '(' + ISNULL(orm.stop, '0') + ') ' + cus.customer_name			--BCD 2022.08.01
		FROM t_hu_master hum WITH (NOLOCK)
		INNER JOIN t_location loc WITH (NOLOCK)
			ON hum.location_id = loc.location_id
			AND hum.wh_id = loc.wh_id
		INNER JOIN t_stored_item sto WITH (NOLOCK)		--LVC 20191104 Join on sto and pkd to get orders for LPN, since control number is not used
				ON hum.wh_id = sto.wh_id
				AND hum.hu_id = sto.hu_id
		INNER JOIN t_pick_detail pkd WITH (NOLOCK)
			ON sto.wh_id = pkd.wh_id
			AND sto.[type] = pkd.pick_id
		INNER JOIN t_outbound_shipment_orders oso (NOLOCK)
			/*ON hum.wh_id = oso.wh_id
			AND hum.control_number = oso.order_number*/
			ON pkd.wh_id = oso.wh_id
			AND pkd.order_number = oso.order_number
		INNER JOIN t_outbound_load_shipments osl
			ON oso.shipment_number = osl.shipment_number
			AND oso.wh_id = osl.wh_id
		INNER JOIN t_order orm WITH (NOLOCK)				--TAT 20200512 Join to orm to get stop
			 ON orm.wh_id = pkd.wh_id
			AND orm.order_number = pkd.order_number
		INNER JOIN t_customer cus WITH (NOLOCK)				--JEB 2021.02.17
			ON  cus.customer_code = orm.customer_code
		LEFT OUTER JOIN t_customer_national ncs WITH (NOLOCK)	--JEB 2021.02.17
			ON  ncs.customer_code = cus.consolidated_customer_number
		LEFT OUTER JOIN t_outbound_pallet_assign opa WITH (NOLOCK)
			ON  opa.wh_id = hum.wh_id
			AND opa.parent_hu_id = hum.parent_hu_id
			AND opa.employee_id <> @in_employee_id
			AND opa.[type] = N'LOADING'
		--INNER JOIN t_whse_route wr WITH (NOLOCK)			--PCB 2021.05.12 commented out --JEB 2021.04.30 
		--	ON  wr.src_wh_id = orm.wh_id
		--	AND wr.route_id = orm.route
		--INNER JOIN t_ship_via sv WITH (NOLOCK)
		--	ON  sv.wh_id = wr.src_wh_id
		--	AND sv.ship_via = wr.ship_via
		WHERE osl.load_number = @load_number
			AND osl.wh_id = @in_wh_id
			AND ISNULL(hum.parent_hu_id, N'') <> N''
			--AND hum.location_id <> ISNULL(@door_loc, '')
		--	AND hum.location_id <> ISNULL(@err_loc, '')		--NRS 20170418	We want to load pallets from this location.
			AND hum.[type] = N'SO'
			--MJM 20150224 - Changed to check against hum.type isntead of location being not at a door
			AND ISNULL(hum.pallet_build_status, N'') IN (N'C', N'S')	--LVC 20191211	--LVC 20200917 Only look at C or S
			AND pkd.[status] IN (N'PACKED', N'LOADED')				--LVC 20191211
			AND loc.[type] NOT IN (/*N'F',*/ N'G',N'D',N'V') --Not on fork, cart or at door --NRS 20170630 Added 'V' to exclude VAS locations. These should be moved PT Mode
			AND (								--JEB 2021.03.19
					@skip_seq_flag = 0
					OR
					loc.[type] <> N'F'
			)
			AND (
				--NRS 20170413	IF load status not STAGING or LOADING we dont want to look for inventory in staging or pack and hold locations
				(@load_status NOT IN (N'STAGING',N'LOADING') AND loc.subtype NOT IN (N'S',N'P') )
			  OR	--IF We are STAGING we dont want to looking in staging locations but can look in pack and hold
				(@load_status = N'STAGING' AND loc.subtype NOT IN ('S') )
			  OR	-- IF we are loading we can look everywhere but the door
				(@load_status = N'LOADING' AND 1=1 ) )

			--AND				--JEB 2021.03.10 - removed so that assigned pallets can trigger an error
			--	(	ISNULL(@skip_seq_flag,0) <> 1				--JEB 2021.03.09 - if skipping sequence, exclude assigned pallets
			--		OR
			--		NOT EXISTS (	
			--			SELECT 1 FROM t_outbound_pallet_assign opa WITH(NOLOCK)			--MAMT 2015.09.28
			--			WHERE opa.wh_id = hum.wh_id
			--			  AND opa.parent_hu_id = hum.parent_hu_id
			--			  AND opa.employee_id <> @in_employee_id
			--			  AND opa.[type] = N'LOADING'
			--		)
			--	)
			AND NOT EXISTS (	SELECT 1 FROM t_outbound_pallet_skip ops WITH(NOLOCK)			--MAMT 2015.09.28
						WHERE ops.wh_id = hum.wh_id
						  AND ops.parent_hu_id = hum.parent_hu_id
						  AND ops.employee_id = @in_employee_id
						  AND ops.[type] = N'LOADING')
			AND NOT EXISTS (	SELECT 1 
								FROM t_order_vas_code (NOLOCK)
								WHERE wh_id = @in_wh_id 
									AND order_number = pkd.order_number--hum.control_number
									AND vas_code = N'VASCOMMENT' )							--NRS 20170630	Lets not find pallets on orders that have un processed VAS comments
			--JEB 2020.08.07 - exclude retail pallets with 42s and unstarted 44s
			AND (
					--((@wh_type = 'OPCO' AND sv.wh_processing_type IS NULL) OR sv.wh_processing_type = 'OPCO')
					(ISNULL(orm.wh_processing_type, @wh_type) = N'OPCO')		--PCB 2021.05.12
				OR
					NOT EXISTS (
						SELECT 1
						FROM t_pick_detail pkp WITH (NOLOCK)
						INNER JOIN t_order orm WITH (NOLOCK)
							ON  orm.wh_id = pkp.wh_id
							AND orm.order_number = pkp.order_number
						INNER JOIN t_whse_route wr WITH (NOLOCK)
							ON  wr.src_wh_id = orm.wh_id
							AND wr.route_id = orm.route
						INNER JOIN t_ship_via sv WITH (NOLOCK)		--TAT 2020.09.15
							ON  sv.wh_id = wr.src_wh_id
							AND sv.ship_via = wr.ship_via
						LEFT OUTER JOIN t_carrier car WITH (NOLOCK)
							ON orm.carrier_code = car.carrier_code
						WHERE pkp.wh_id = pkd.wh_id
						  AND pkp.pallet_batch_id = pkd.pallet_batch_id
						  AND pkp.work_type IN (N'44',N'47')
						  AND pkp.status IN (N'PENDING',N'RELEASED',N'PICKED')
						  AND CASE	WHEN sv.ship_via = N'BWY' AND ISNULL(orm.flagship_processed_flag, 0) = 0 THEN N'PCL'	--LVC 20200508 Added flagship logic
									WHEN sv.ship_via = N'BWY' AND orm.flagship_processed_flag = 1 AND car.manifest_carrier_flag = 'Y' THEN N'PCL'
									WHEN sv.ship_via = N'BWY' AND orm.flagship_processed_flag = 1 AND ISNULL(car.manifest_carrier_flag, 'N') = 'N' THEN N'LTL'
									ELSE sv.flow_path END = N'LTL'	
								--END IN ('LTL','ADD','WCL','SDT')
					)
			)
			--JEB 2020.10.06 - side by side checking logic
			AND (
					@skip_seq_flag = 1	--LVC 20201030 Don't care about load sequence if this flag is set

				OR

					@check_side_flag = 0	--get the very next one to do
				OR
					(
						@check_side_flag = 1			--get the next right pallet
						AND 
						pkd.load_sequence % 2 = 1
					)
				OR
					(
						@check_side_flag = 2			--get the next left pallet
						AND 
						pkd.load_sequence % 2 = 0
					)
			)
			--JEB 2021.02.17 - Only find pallets that don't still need outbound vas
			AND (
					ISNULL(ncs.ob_vas_flag,0) = 0
				OR
					(
						ISNULL(ncs.ob_vas_flag,0) > 0
						AND 
						NOT EXISTS(
							SELECT 1
							FROM t_pick_detail pkv WITH (NOLOCK)
							WHERE pkv.wh_id = pkd.wh_id
							  AND pkv.pick_id = pkd.pick_id
							  AND ISNULL(pkv.ob_vas_processed_flag,0) = 0
						)
					)
			)
		ORDER BY 
			 CASE WHEN opa.employee_id IS NULL AND @skip_seq_flag = 1 THEN 0 ELSE 1 END ASC		--JEB 2021.03.09
			,pkd.load_sequence DESC			--MJM 20200520 - Always look at next load sequence
			,orm.stop DESC					--TAT 20200512 Order by stop desc for load order
			,CASE 
				WHEN loc.[type] = N'S' AND loc.subtype = N'B' THEN 1	--GRID LOCATIONS
				WHEN loc.[type] = N'S' AND loc.subtype = N'P' THEN 2	--PACK AND HOLD
				WHEN loc.[type] = N'S' AND loc.subtype = N'S' THEN 3	--SHIP STAGING
				ELSE 4
			END 
			,ISNULL(loc.aisle,0)
			,loc.pick_put_seq
			,pkd.order_number--hum.control_number 
	
		SET @row_count = @@ROWCOUNT															--MAMT 2015.09.28


		--BMV 2025.03.03
		-- All items being Cubed 
		IF @in_debug > 0 
		BEGIN 
			--Show what goes in the #Temp Table 
			SELECT hum.wh_id, hum.[parent_hu_id],  pkd.container_id
				, CASE WHEN MAX(con.container_type) IS NOT NULL THEN CAST(MAX((con.full_length/12) * (con.full_width/12) * (con.full_height/12)) AS DECIMAL(15,2))--GET A SINGLE CUBE FOR THE CONTAINER
						ELSE CAST(SUM((pkd.planned_quantity / uom.conversion_factor) * ((uom.length/12) * (uom.width/12) * (uom.height/12))) AS DECIMAL(15,2))--GET THE INDIVIDUAL ITEMS
					END AS ItemsCubed 
			FROM t_hu_master hum WITH (NOLOCK) 
			INNER JOIN t_pick_detail pkd WITH(NOLOCK)
				ON pkd.wh_id = hum.wh_id
				AND pkd.container_id = hum.hu_id
			LEFT JOIN t_container con WITH(NOLOCK)		--in case of an overpack
				ON pkd.wh_id = con.wh_id
				AND pkd.container_type = con.container_type
			INNER JOIN t_item_uom uom WITH(NOLOCK)
				ON uom.wh_id = pkd.wh_id
				AND uom.item_number = pkd.item_number
				AND uom.uom = pkd.uom
			INNER JOIN t_order orm WITH(NOLOCK)
				ON orm.wh_id = pkd.wh_id
				AND orm.order_number = pkd.order_number
			INNER JOIN t_customer cus WITH(NOLOCK)
				ON cus.customer_code = orm.customer_code
			WHERE hum.wh_id = @in_wh_id
				AND hum.parent_hu_id = @out_parent_hu_id	
			GROUP BY hum.wh_id, hum.[parent_hu_id], cus.consolidated_customer_number, pkd.container_id, pkd.order_number
		END 

		----BMV 2025.03.03
		-- Calculated_Cube for all items
		;WITH ItemizedCubes
		AS (
			SELECT hum.wh_id, hum.[parent_hu_id],  pkd.container_id
				, CASE WHEN MAX(con.container_type) IS NOT NULL THEN CAST(MAX((con.full_length/12) * (con.full_width/12) * (con.full_height/12)) AS DECIMAL(15,2))--GET A SINGLE CUBE FOR THE CONTAINER
						ELSE CAST(SUM((pkd.planned_quantity / uom.conversion_factor) * ((uom.length/12) * (uom.width/12) * (uom.height/12))) AS DECIMAL(15,2))--GET THE INDIVIDUAL ITEMS
					END AS ItemsCubed 
			FROM t_hu_master hum WITH (NOLOCK) 
			INNER JOIN t_pick_detail pkd WITH(NOLOCK)
				ON pkd.wh_id = hum.wh_id
				AND pkd.container_id = hum.hu_id
			LEFT JOIN t_container con WITH(NOLOCK)		--in case of an overpack
				ON pkd.wh_id = con.wh_id
				AND pkd.container_type = con.container_type
			INNER JOIN t_item_uom uom WITH(NOLOCK)
				ON uom.wh_id = pkd.wh_id
				AND uom.item_number = pkd.item_number
				AND uom.uom = pkd.uom
			INNER JOIN t_order orm WITH(NOLOCK)
				ON orm.wh_id = pkd.wh_id
				AND orm.order_number = pkd.order_number
			INNER JOIN t_customer cus WITH(NOLOCK)
				ON cus.customer_code = orm.customer_code
			-- OR MAYBE NOT 
			WHERE hum.wh_id = @in_wh_id
				AND hum.parent_hu_id = @out_parent_hu_id	
			GROUP BY hum.wh_id, hum.[parent_hu_id], cus.consolidated_customer_number, pkd.container_id, pkd.order_number
		)
		-- Sum the Items Cubed for Calulated Cube 
		SELECT @out_calculated_cube = (SELECT SUM(ItemsCubed)
										FROM ItemizedCubes
									)

		IF @in_debug > 0
		BEGIN
			SELECT 			
				@out_parent_hu_id		AS [@out_parent_hu_id]
			,	@out_location_id		AS [@out_location_id]
			,	@pt_sequence 			AS [@pt_sequence 	]
			,	@out_right_flag 		AS [@out_right_flag ]
			,	@assigned 				AS [@assigned 		]   
			,	@out_calculated_cube    AS [@out_calculated_cube] -- --BMV 2025.03.03
		END
		DROP TABLE IF EXISTS #total_plt_cube_by_nat

		IF @row_count > 0
		BEGIN
			SET @out_flag_found = 1

			--JEB 2021.03.10
			--CHECK IF THE ONE FOUND IS ALREADY ASSIGNED AND NOT FOLLOWING SEQUENCE
			IF @skip_seq_flag = 1 AND @assigned = 1
			BEGIN
				SELECT
					@out_flag_found = 0
				,	@out_assigned_flag = 1
			END
		END
		ELSE IF @row_count = 0																--MAMT 2015.09.28
		/*IF A PALLET WAS NOT FOUND THEN CLEAR THE SKIP TABLE*/
		BEGIN
			
			IF @in_debug > 1		--JEB 2021.03.19
			BEGIN
				SELECT 'delete OB pallet skip'
			END

			/*DELETE ANY RECORDS FROM THE SKIP TABLE FOR THE USER*/
			DELETE
			FROM t_outbound_pallet_skip
			WHERE wh_id = @in_wh_id
			  AND employee_id = @in_employee_id
			  AND [type] = N'LOADING'
			SET @row_count = @@ROWCOUNT

			/*IF ANY ROWS WHERE CLEARED, THEN ATTEMPT TO FIND A PALLET AGAIN*/
			IF @row_count > 0
			BEGIN
				SET @check_side_flag = 0			--JEB 2020.10.06

				GOTO FIND_PT
			END

		END

		IF @in_debug > 0
		BEGIN
			SELECT @pt_sequence AS [@pt_sequence]
		END

		IF @skip_seq_flag = 0	--LVC 20201030 Only check this if enforcing load sequence
			AND (	@next_sequence <> ISNULL(@pt_sequence,-1)		--JEB 2021.03.19
					OR
					@assigned = 1				--JEB 2021.03.09 - if it's assigned, we may need to check the other side
				)
		BEGIN

			--JEB 2020.10.06
			IF @check_side_flag = 0			--if not checking a side, check the right
			BEGIN
				SET @check_side_flag = 1

					IF @in_debug > 1
					BEGIN
						SELECT '@check_side_flag = 1'
					END

				GOTO FIND_PT
			END

			IF @check_side_flag = 1			--if checking the right only, see if this is a match for the next one
			BEGIN
				IF ISNULL(@pt_sequence,-1) = @next_seq_rt		--match? keep going		--JEB 2021.03.19
					AND ISNULL(@assigned,0) <> 1				--JEB 2021.03.09 - if assigned, it's not a match
				BEGIN
					GOTO CONTINUE_RUN
				END
				ELSE								--no match? check left
				BEGIN
					SET @check_side_flag = 2

					IF ISNULL(@assigned,0) = 1		--JEB 2021.03.19
					BEGIN
						SET @first_side_assign = 1
					END

					IF @in_debug > 1		--JEB 2021.03.19
					BEGIN
						SELECT '@check_side_flag = 2'
					END

					GOTO FIND_PT
				END
			END

			IF @check_side_flag = 2			--if checking the left only, see if this is a match for the next one
			BEGIN
				IF ISNULL(@pt_sequence,-1) = @next_seq_lft		--match? keep going		--JEB 2021.03.19
					AND ISNULL(@assigned,0) <> 1				--JEB 2021.03.09 - if assigned, it's not a match
				BEGIN
					GOTO CONTINUE_RUN
				END
			END										--no match? we're done

			SELECT 
				@out_flag_found = 0,
				@out_flag_complete = 0

			IF @in_debug > 1		--JEB 2021.03.19
			BEGIN
				SELECT '@out_flag_found = 0'
			END

			IF @assigned = 1
				OR @first_side_assign = 1		--JEB 2021.03.19
			BEGIN
				SET @out_assigned_flag = 1
			END

			GOTO EXITLABEL
		END

	CONTINUE_RUN:
		/*REMOVE PREVIOUS RECORDS THE USER IS ASSIGNED TO*/
		DELETE																				--MAMT 2015.09.30
		FROM t_outbound_pallet_assign
		WHERE wh_id = @in_wh_id
		  AND employee_id = @in_employee_id
		  AND [type] = 'LOADING'

		/*RECORD THE PALLET ASSIGNMENT*/
		INSERT INTO t_outbound_pallet_assign(												--MAMT 2015.09.28
			--unique_id
			wh_id,
			employee_id,
			[type],
			parent_hu_id,
			date_inserted
		)
		SELECT
								--unique_id
			@in_wh_id,			--wh_id
			@in_employee_id,	--employee_id
			'LOADING',			--type
			@out_parent_hu_id,	--parent_hu_id
			GETDATE()			--date_inserted
		WHERE @out_flag_found = 1
			AND NOT EXISTS (SELECT * FROM t_outbound_pallet_assign WITH (NOLOCK)  --JPM, 11/17/15 (case 19544): Added not exists logic
								WHERE employee_id = @in_employee_id
									AND wh_id = @in_wh_id
									AND parent_hu_id = @out_parent_hu_id
									AND [type] = N'LOADING') 


		/*SET THE COMPLETE FLAG IF THERE ARE NO MORE LOADABLE PALLETS*/
		SELECT @out_flag_complete = 1														--MAMT 2015.09.30
		WHERE NOT EXISTS (	/*SELECT 1 FROM t_hu_master hum WITH(NOLOCK)
							INNER JOIN t_location loc WITH(NOLOCK)
								ON  loc.wh_id = hum.wh_id
								AND loc.location_id = hum.location_id
							INNER JOIN t_stored_item sto WITH (NOLOCK)		--LVC 20191104 Join on sto and pkd to get orders for LPN, since control number is not used
								ON hum.wh_id = sto.wh_id
								AND hum.hu_id = sto.hu_id
							INNER JOIN t_pick_detail pkd WITH (NOLOCK)
								ON sto.wh_id = pkd.wh_id
								AND sto.[type] = pkd.pick_id
							INNER JOIN t_outbound_shipment_orders oso (NOLOCK)
								/*ON hum.wh_id = oso.wh_id
								AND hum.control_number = oso.order_number*/
								ON pkd.wh_id = oso.wh_id
								AND pkd.order_number = oso.order_number
							INNER JOIN t_outbound_load_shipments ols WITH(NOLOCK)
								ON  ols.wh_id = oso.wh_id
								AND ols.shipment_number = oso.shipment_number
							WHERE ols.wh_id = @in_wh_id
								AND ols.load_number = @load_number
								--AND hum.[type] <> 'SO'
								AND loc.[type] <> N'D')*/
						SELECT 1 FROM t_outbound_load_shipments ols WITH(NOLOCK)
						INNER JOIN t_outbound_shipment_orders oso (NOLOCK)
							ON  ols.wh_id = oso.wh_id
							AND ols.shipment_number = oso.shipment_number
						INNER JOIN t_order orm WITH (NOLOCK)					--LVC 20200918
						ON oso.wh_id = orm.wh_id
						AND oso.order_number = orm.order_number
						LEFT JOIN t_pick_detail pkd WITH (NOLOCK)
							ON pkd.wh_id = orm.wh_id
							AND pkd.order_number = orm.order_number
						LEFT JOIN t_stored_item sto WITH (NOLOCK)
							ON sto.wh_id = pkd.wh_id
							AND sto.[type] = pkd.pick_id
						LEFT JOIN t_location loc WITH (NOLOCK)
							ON sto.wh_id = loc.wh_id
							AND sto.location_id = loc.location_id
						WHERE ols.wh_id = @in_wh_id
							AND ols.load_number = @load_number
							AND ( (pkd.pick_id IS NULL AND orm.[status] NOT IN (N'SHIPPED', N'CANCELED', N'CANCELLED'))	--LVC 20200918 Consider orders that have not yet been released
								OR pkd.[status] IN (N'PENDING', N'RELEASED')
								OR (sto.sto_id IS NOT NULL AND loc.[type] <> N'D'))
						)	--LVC 20200206 Re-ordered and use left joins to check if there are any unpicked picks left on the load

		--MJM 20151019 - Added loading_finished_date if loading is complete
		IF @out_flag_complete = 1
		BEGIN
			UPDATE t_outbound_load
			SET [status] = 'LOADED',		--LVC 20191018 Update status to LOADED
				loading_finished_date = GETDATE()
			WHERE wh_id = @in_wh_id
			AND load_number = @load_number

			--LVC 20210211 Generate BOL if RETAIL and load is fully loaded (and not previously set to LOADED)
			IF @wh_type = N'RETAIL' AND @load_status <> 'LOADED'
			BEGIN
				EXEC [dbo].[usp_generate_bol]
					@in_wh_id = @in_wh_id
					,@in_load_number = @load_number
			END
		END

	END TRY
	BEGIN CATCH
		--PRINT 'ERROR'
		SET @error_num = ERROR_NUMBER()
		SET @error_msg = CONVERT(NVARCHAR, ERROR_NUMBER()) + ' ' + ERROR_MESSAGE()
		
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


