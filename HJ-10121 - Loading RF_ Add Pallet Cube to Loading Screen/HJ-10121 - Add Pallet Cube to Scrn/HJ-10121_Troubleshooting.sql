



DECLARE @wh NVARCHAR(10) = N'DE'
    , @item NVARCHAR(30) = N''
    , @uom NVARCHAR(20) = N''
    , @order NVARCHAR(60) = N''
    , @po NVARCHAR(60) = N''
    , @load NVARCHAR(8) = N''
    , @wave NVARCHAR(40) = N''
    , @hu NVARCHAR(44) = N''
    , @location NVARCHAR(100) = N'LoadingDoor4'
    , @fork NVARCHAR(100) = N''
    , @zone NVARCHAR(20) = N''
    , @pick_area NVARCHAR(20) = N''
    , @employee NVARCHAR(20) = N''
   
   /*******************************/
	--, @in_employee_id		NVARCHAR(30)
	--, @load_status			NVARCHAR(20)
	--, @next_sequence		NVARCHAR(20)
	--, @pt_sequence			NVARCHAR(20)
	--, @wh_type				NVARCHAR(10)

	--, @assigned				INT			
	--, @first_side_assign	INT			
	--, @next_seq_lft			NVARCHAR(20)
	--, @next_seq_rt			NVARCHAR(20)
	--, @check_side_flag		INT	= 0 
	--, @skip_seq_flag		INT	= 1 
	--, @out_flag_found		INT 
	--, @out_flag_complete	INT 																--MAMT 2015.09.30
	--, @out_assigned_flag	INT 	
	 /*******************************/ 
	, @debug INT = 1

	--SELECT * FROM dbo.t_outbound_pallet_assign

BEGIN TRAN

		--SELECT
		--	@out_flag_found = 0
		--,	@out_flag_complete = 0																--MAMT 2015.09.30
		--,	@out_assigned_flag = 0	
		--,	@check_side_flag = 0
		--,	@skip_seq_flag = 0	


-- Cube Calculation
SELECT [hu_id]
	, hum.parent_hu_id
	, hum.[location_id]
	, hum.[wh_id]
	, hum.[zone]
	, hum.[container_type]
	, [pallet_build_status]
	, pkd.[pick_id]
	, pkd.[load_id]
	, pkd.[wave_id]
	, pkd.[staging_location]
	, pkd.[status]
	, pkd.[uom]
	, pkd.[order_number]
	, pkd.[line_number]

,	CASE WHEN MAX(con.container_type) IS NOT NULL THEN CAST(MAX((con.full_length/12) * (con.full_width/12) * (con.full_height/12)) AS DECIMAL(15,2))--GET A SINGLE CUBE FOR THE CONTAINER
		ELSE CAST(SUM((pkd.planned_quantity / uom.conversion_factor) * ((uom.length/12) * (uom.width/12) * (uom.height/12))) AS DECIMAL(15,2))--GET THE INDIVIDUAL ITEMS
	END AS calculated_cube
	--,CAST(SUM((pkd.planned_quantity / uom.conversion_factor) * uom.package_weight) AS DECIMAL(15,2)) AS calculated_weight --GET THE INDIVIDUAL ITEMS
FROM t_hu_master hum WITH (NOLOCK)
INNER JOIN t_pick_detail pkd WITH(NOLOCK)
	ON pkd.wh_id = hum.wh_id
	AND pkd.container_id = hum.hu_id
INNER JOIN t_item_uom uom WITH (NOLOCK)
	ON uom.wh_id = pkd.wh_id
	AND uom.item_number = pkd.item_number
	AND uom.uom = pkd.uom
LEFT JOIN t_container con WITH (NOLOCK)
	ON pkd.wh_id = con.wh_id
	AND pkd.container_type = con.container_type
WHERE hum.wh_id = 'DE'
	AND hum.parent_hu_id = 'LMDLPN001'
GROUP BY hum.hu_id
	, hum.parent_hu_id
	, hum.[location_id]
	, hum.[wh_id]
	, hum.[zone]
	, hum.[container_type]
	, [pallet_build_status]
	, pkd.[pick_id]
	, pkd.[load_id]
	, pkd.[wave_id]
	, pkd.[staging_location]
	, pkd.[status]
	, pkd.[uom]
	, pkd.[order_number]
	, pkd.[line_number]

--SELECT DISTINCT  status FROM  [dbo].[t_pick_detail]
--status
--NULL
--CANCELED
--CANCELLED
--CLOSED
--HOLD
--LOADED
--NORELEASED
--PACKED
--PENDING
--PICKED
--RELASED
--RELEASED
--SHIPPED
--SHORTED
--STAGED

--SELECT DISTINCT hum.pallet_build_status FROM dbo.t_hu_master hum 
--pallet_build_status
--S
--NULL
--O
--C

--SELECT hum.parent_hu_id, pkd.container_id, pkd.wh_id


--FROM t_hu_master hum WITH (NOLOCK)
--		INNER JOIN t_location loc WITH (NOLOCK)
--			ON hum.location_id = loc.location_id
--			AND hum.wh_id = loc.wh_id
--		INNER JOIN t_stored_item sto WITH (NOLOCK)		--LVC 20191104 Join on sto and pkd to get orders for LPN, since control number is not used
--				ON hum.wh_id = sto.wh_id
--				AND hum.hu_id = sto.hu_id
--		INNER JOIN t_pick_detail pkd WITH (NOLOCK)
--			ON sto.wh_id = pkd.wh_id
--			AND sto.[type] = pkd.pick_id
--			AND hum.parent_hu_id = pkd.container_id
--		INNER JOIN t_outbound_shipment_orders oso (NOLOCK)
--			/*ON hum.wh_id = oso.wh_id
--			AND hum.control_number = oso.order_number*/
--			ON pkd.wh_id = oso.wh_id
--			AND pkd.order_number = oso.order_number
--		INNER JOIN t_outbound_load_shipments osl
--			ON oso.shipment_number = osl.shipment_number
--			AND oso.wh_id = osl.wh_id
--		INNER JOIN t_order orm WITH (NOLOCK)				--TAT 20200512 Join to orm to get stop
--			 ON orm.wh_id = pkd.wh_id
--			AND orm.order_number = pkd.order_number
--		INNER JOIN t_customer cus WITH (NOLOCK)				--JEB 2021.02.17
--			ON  cus.customer_code = orm.customer_code
--		LEFT OUTER JOIN t_customer_national ncs WITH (NOLOCK)	--JEB 2021.02.17
--			ON  ncs.customer_code = cus.consolidated_customer_number
--		LEFT OUTER JOIN t_outbound_pallet_assign opa WITH (NOLOCK)
--			ON  opa.wh_id = hum.wh_id
--			AND opa.parent_hu_id = hum.parent_hu_id
--			AND opa.employee_id <> @in_employee_id
--			AND opa.[type] = N'LOADING'
--		--INNER JOIN t_whse_route wr WITH (NOLOCK)			--PCB 2021.05.12 commented out --JEB 2021.04.30 
--		--	ON  wr.src_wh_id = orm.wh_id
--		--	AND wr.route_id = orm.route
--		--INNER JOIN t_ship_via sv WITH (NOLOCK)
--		--	ON  sv.wh_id = wr.src_wh_id
--		--	AND sv.ship_via = wr.ship_via
--		WHERE osl.load_number = @load_number
--			AND osl.wh_id = @in_wh_id
--			AND hum.parent_hu_id = 'LMDLPN001'
			
--			--AND ISNULL(hum.parent_hu_id, N'') <> N''
			
--		--  AND hum.location_id <> ISNULL(@door_loc, '')
--		--	AND hum.location_id <> ISNULL(@err_loc, '')		--NRS 20170418	We want to load pallets from this location.
--			AND hum.[type] = N'SO'
--			--MJM 20150224 - Changed to check against hum.type isntead of location being not at a door
--			AND ISNULL(hum.pallet_build_status, N'') IN (N'C', N'S')	--LVC 20191211	--LVC 20200917 Only look at C or S
--			AND pkd.[status] IN (N'PACKED', N'LOADED')				--LVC 20191211
--			AND loc.[type] NOT IN (/*N'F',*/ N'G',N'D',N'V') --Not on fork, cart or at door --NRS 20170630 Added 'V' to exclude VAS locations. These should be moved PT Mode
--			AND (								--JEB 2021.03.19
--					@skip_seq_flag = 0
--					OR
--					loc.[type] <> N'F'
--			)
--			AND (
--				--NRS 20170413	IF load status not STAGING or LOADING we dont want to look for inventory in staging or pack and hold locations
--				(@load_status NOT IN (N'STAGING',N'LOADING') AND loc.subtype NOT IN (N'S',N'P') )
--			  OR	--IF We are STAGING we dont want to looking in staging locations but can look in pack and hold
--				(@load_status = N'STAGING' AND loc.subtype NOT IN ('S') )
--			  OR	-- IF we are loading we can look everywhere but the door
--				(@load_status = N'LOADING' AND 1=1 ) )

--			AND NOT EXISTS (	SELECT 1 FROM t_outbound_pallet_skip ops WITH(NOLOCK)			--MAMT 2015.09.28
--						WHERE ops.wh_id = hum.wh_id
--						  AND ops.parent_hu_id = hum.parent_hu_id
--						  AND ops.employee_id = @in_employee_id
--						  AND ops.[type] = N'LOADING')
--			AND NOT EXISTS (	SELECT 1 
--								FROM t_order_vas_code (NOLOCK)
--								WHERE wh_id = @in_wh_id 
--									AND order_number = pkd.order_number--hum.control_number
--									AND vas_code = N'VASCOMMENT' )							--NRS 20170630	Lets not find pallets on orders that have un processed VAS comments
--			--JEB 2020.08.07 - exclude retail pallets with 42s and unstarted 44s
--			AND (
--					--((@wh_type = 'OPCO' AND sv.wh_processing_type IS NULL) OR sv.wh_processing_type = 'OPCO')
--					(ISNULL(orm.wh_processing_type, @wh_type) = N'OPCO')		--PCB 2021.05.12
--				OR
--					NOT EXISTS (
--						SELECT 1
--						FROM t_pick_detail pkp WITH (NOLOCK)
--						INNER JOIN t_order orm WITH (NOLOCK)
--							ON  orm.wh_id = pkp.wh_id
--							AND orm.order_number = pkp.order_number
--						INNER JOIN t_whse_route wr WITH (NOLOCK)
--							ON  wr.src_wh_id = orm.wh_id
--							AND wr.route_id = orm.route
--						INNER JOIN t_ship_via sv WITH (NOLOCK)		--TAT 2020.09.15
--							ON  sv.wh_id = wr.src_wh_id
--							AND sv.ship_via = wr.ship_via
--						LEFT OUTER JOIN t_carrier car WITH (NOLOCK)
--							ON orm.carrier_code = car.carrier_code
--						WHERE pkp.wh_id = pkd.wh_id
--						  AND pkp.pallet_batch_id = pkd.pallet_batch_id
--						  AND pkp.work_type IN (N'44',N'47')
--						  AND pkp.status IN (N'PENDING',N'RELEASED',N'PICKED')
--						  AND CASE	WHEN sv.ship_via = N'BWY' AND ISNULL(orm.flagship_processed_flag, 0) = 0 THEN N'PCL'	--LVC 20200508 Added flagship logic
--									WHEN sv.ship_via = N'BWY' AND orm.flagship_processed_flag = 1 AND car.manifest_carrier_flag = 'Y' THEN N'PCL'
--									WHEN sv.ship_via = N'BWY' AND orm.flagship_processed_flag = 1 AND ISNULL(car.manifest_carrier_flag, 'N') = 'N' THEN N'LTL'
--									ELSE sv.flow_path END = N'LTL'	
--								--END IN ('LTL','ADD','WCL','SDT')
--					)
--			)
--			--JEB 2020.10.06 - side by side checking logic
--			AND (
--					@skip_seq_flag = 1	--LVC 20201030 Don't care about load sequence if this flag is set

--				OR

--					@check_side_flag = 0	--get the very next one to do
--				OR
--					(
--						@check_side_flag = 1			--get the next right pallet
--						AND 
--						pkd.load_sequence % 2 = 1
--					)
--				OR
--					(
--						@check_side_flag = 2			--get the next left pallet
--						AND 
--						pkd.load_sequence % 2 = 0
--					)
--			)
--			--JEB 2021.02.17 - Only find pallets that don't still need outbound vas
--			AND (
--					ISNULL(ncs.ob_vas_flag,0) = 0
--				OR
--					(
--						ISNULL(ncs.ob_vas_flag,0) > 0
--						AND 
--						NOT EXISTS(
--							SELECT 1
--							FROM t_pick_detail pkv WITH (NOLOCK)
--							WHERE pkv.wh_id = pkd.wh_id
--							  AND pkv.pick_id = pkd.pick_id
--							  AND ISNULL(pkv.ob_vas_processed_flag,0) = 0
--						)
--					)
--			)




--search 'fork_id'
----SELECT TOP (100) * FROM   t_al_host_receipt						where fork_id like 'LILA'
----SELECT TOP (100) * FROM   t_al_host_rma_return					where fork_id like 'LILA'
----SELECT TOP (100) * FROM   t_device								where fork_id like 'LILA'
----SELECT TOP (100) * FROM   t_emp_input_log						where fork_id like 'LILA'
----SELECT TOP (100) * FROM   t_emp_input_log_holding				where fork_id like 'LILA'
----SELECT TOP (100) * FROM   t_equipment_safety_check_working		where fork_id like 'LILA'
----SELECT TOP (100) * FROM   t_force_load_working					where fork_id like 'LILA'
--SELECT TOP (100) * FROM   t_receipt								where fork_id like 'LILA'
----SELECT TOP (100) * FROM   t_returns								where fork_id like 'LILA'
----SELECT TOP (100) * FROM   v_al_host_receipt						where fork_id like 'LILA'

SELECT * 
FROM dbo.t_hu_master hum  WITH(NOLOCK) 
WHERE 1=1 
AND hum.wh_id = 'DE' 
AND 	hum.parent_hu_id = 	'LMDLPN001'
--FROM t_hu_master hum WITH(NOLOCK)					 	AND hum.parent_hu_id = 'LMDLPN001'
--INNER JOIN t_pick_detail pkd WITH(NOLOCK)			 GROUP BY hum.parent_hu_id
--	ON pkd.wh_id = hum.wh_id
--	AND pkd.container_id = hum.hu_id
--INNER JOIN t_item_uom uom WITH(NOLOCK)
--	ON uom.wh_id = pkd.wh_id
--	AND uom.item_number = pkd.item_number
--	AND uom.uom = pkd.uom
--LEFT JOIN t_container con WITH(NOLOCK)
--	ON pkd.wh_id = con.wh_id
--	AND pkd.container_type = con.container_type
--WHERE hum.wh_id = 'DE'
--	AND hum.parent_hu_id = 'LMDLPN001'
--GROUP BY hum.parent_hu_id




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





	--outbound load 
	--load shipments
	-- orders 
	-- and has picks 

	EXEC [dbo].[usp_ldng_find_pt]
		@in_tran_type				= '',
		@in_wh_id					= 'DE',
		@in_device_id				= 'VT_008',
		@in_employee_id				= 'LILA',
		@in_fork_id					= 'LILA',
		@out_sys_shortmsg			= @out_sys_shortmsg		OUTPUT,
		@out_deadlock_flag			= @out_deadlock_flag	OUTPUT,
		@in_load_id					= '31',
		@out_flag_found				= @out_flag_found		OUTPUT,
		@out_flag_complete			= @out_flag_complete	OUTPUT,											
		@out_parent_hu_id			= @out_parent_hu_id		OUTPUT,
		@out_location_id			= @out_location_id		OUTPUT,
		@out_right_flag				= @out_right_flag		OUTPUT,
		@out_assigned_flag			= @out_assigned_flag	OUTPUT,
		@out_customer_name			= @out_customer_name	OUTPUT,
		@out_calculated_cube		= @out_calculated_cube  OUTPUT

	SELECT @out_sys_shortmsg		AS out_sys_shortmsg,
		@out_deadlock_flag			AS out_deadlock_flag,
		@out_flag_found				AS out_flag_found,
		@out_flag_complete			AS out_flag_complete,											
		@out_parent_hu_id			AS out_parent_hu_id,
		@out_location_id			AS out_location_id,
		@out_right_flag				AS out_right_flag,
		@out_assigned_flag			AS out_assigned_flag,
		@out_customer_name			AS out_customer_name,
		@out_calculated_cube		AS out_calculated_cube		




-- Commit TRAN
ROLLBACK TRAN