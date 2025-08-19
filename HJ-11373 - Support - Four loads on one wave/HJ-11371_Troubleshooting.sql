
--DECLARE @wh NVARCHAR(10) = N'KC'
--    , @item NVARCHAR(30) = N''
--    , @uom NVARCHAR(20) = N''
--    , @order NVARCHAR(60) = N''
--    , @po NVARCHAR(60) = N''
--    , @load NVARCHAR(8) = N'96808'
--    , @wave NVARCHAR(40) = N''
--    , @hu NVARCHAR(44) = N''
--    , @location NVARCHAR(100) = N''
--    , @fork NVARCHAR(100) = N''
--    , @zone NVARCHAR(20) = N''
--    , @pick_area NVARCHAR(20) = N''
--    , @employee NVARCHAR(20) = N''
--    , @debug INT = 0

--BEGIN TRAN

--Insert SQL queries here for Testing
--search 'No more plts to load'

--search 'No more'


--search 'No more plts to load'

--SELECT 
--FROM t_outbound_load_shipments ols WITH(NOLOCK)
--INNER JOIN t_outbound_shipment_orders oso (NOLOCK)
--	ON  ols.wh_id = oso.wh_id
--	AND ols.shipment_number = oso.shipment_number
--INNER JOIN t_order orm WITH (NOLOCK)					--LVC 20200918
--ON oso.wh_id = orm.wh_id
--AND oso.order_number = orm.order_number
--LEFT JOIN t_pick_detail pkd WITH (NOLOCK)
--	ON pkd.wh_id = orm.wh_id
--	AND pkd.order_number = orm.order_number
--LEFT JOIN t_stored_item sto WITH (NOLOCK)
--	ON sto.wh_id = pkd.wh_id
--	AND sto.[type] = pkd.pick_id
--LEFT JOIN t_location loc WITH (NOLOCK)
--	ON sto.wh_id = loc.wh_id
--	AND sto.location_id = loc.location_id
--WHERE ols.wh_id = @wh
--	AND ols.load_number = @load
--	AND ( (pkd.pick_id IS NULL AND orm.[status] NOT IN (N'SHIPPED', N'CANCELED', N'CANCELLED'))	--LVC 20200918 Consider orders that have not yet been released
--		OR pkd.[status] IN (N'PENDING', N'RELEASED')
--		OR (sto.sto_id IS NOT NULL AND loc.[type] <> N'D'))


--SELECT ol.load_number, orm.ship_status, hum.hu_id, hum.parent_hu_id,  hum.location_id, orm.status, loc.type, hum.type, pkd.*
--FROM t_pick_detail pkd WITH(NOLOCK)
--JOIN t_hu_master hum (NOLOCK)
--	ON pkd.wh_id = hum.wh_id
--	AND pkd.container_id = hum.hu_id
--JOIN  t_location loc with(NOLOCK)
--	ON hum.wh_id  = loc.wh_id 
--		AND hum.location_id = loc.location_id
--INNER JOIN t_order orm WITH(NOLOCK)	
--	ON orm.wh_id = pkd.wh_id
--	AND orm.order_number = pkd.order_number
--INNER JOIN t_outbound_shipment_orders oso (NOLOCK)
--	ON  oso.wh_id = orm.wh_id
--	AND oso.order_number = orm.order_number
--INNER JOIN t_outbound_load_shipments ols (NOLOCK)
--	ON  ols.wh_id = oso.wh_id
--	AND ols.shipment_number = oso.shipment_number
--INNER JOIN t_outbound_load ol WITH(NOLOCK)
--	ON ol.wh_id = ols.wh_id
--	AND ol.load_number = ols.load_number
--WHERE orm.wh_id = @wh
--AND ol.load_number = @load
--AND hum.parent_hu_id IN (
--'10570664',
--'10712988'
--)
--AND hum.type <> 'LO'
--and pkd.status <> 'LOADED'


--SELECT * FROM t_outbound_load  WHERE load_number = 96808

--SELECT * FROM t_hu_master hum WITH (NOLOCK) where hu_id = '10712988'


--BEGIN TRAN

---– update the status from PACKED to CANCELED for the pick line where the planned qty and picked qty are zero
--			update t_pick_detail
--			set status ='CANCELED'
--			where pick_id = 21247458

----Parent Hu Id was blank
--UPDATE t_hu_master
--set parent_hu_id =  hu_id
--where hu_id ='10712988'

--SELECT  hum.parent_hu_id
--	,hum.[type]
--	,pkd.work_type
--	,hum.pallet_build_status
--	,pkd.[status]
--	,loc.[type]
--	,loc.subtype
--	,hum.*

--		FROM t_hu_master hum WITH (NOLOCK)
--		INNER JOIN t_location loc WITH (NOLOCK)
--			ON hum.location_id = loc.location_id
--			AND hum.wh_id = loc.wh_id
--		INNER JOIN t_stored_item sto WITH (NOLOCK)		
--				ON hum.wh_id = sto.wh_id
--				AND hum.hu_id = sto.hu_id
--		INNER JOIN t_pick_detail pkd WITH (NOLOCK)
--			ON sto.wh_id = pkd.wh_id
--			AND sto.[type] = pkd.pick_id
--		INNER JOIN t_outbound_shipment_orders oso (NOLOCK)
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
--		WHERE osl.load_number = @load
--			AND osl.wh_id = @wh
--			AND hum.hu_id IN (
--			'10570664',
--			'10712988'
--			)

/*			AND ISNULL(hum.parent_hu_id, N'') <> N''
			AND hum.[type] = N'SO'
			AND ISNULL(hum.pallet_build_status, N'') IN (N'C', N'S')
			AND pkd.[status] IN (N'PACKED', N'LOADED')				
			AND loc.[type] NOT IN ( N'G',N'D',N'V') 
			AND (								--JEB 2021.03.19
					@skip_seq_flag = 0
					OR
					loc.[type] <> N'F'
			)
			AND (
				(@load_status NOT IN (N'STAGING',N'LOADING') AND loc.subtype NOT IN (N'S',N'P') )
			  OR	
				(@load_status = N'STAGING' AND loc.subtype NOT IN ('S') )
			  OR	
				(@load_status = N'LOADING' AND 1=1 ) )

			AND NOT EXISTS (	SELECT 1 FROM t_outbound_pallet_skip ops WITH(NOLOCK)			--MAMT 2015.09.28
						WHERE ops.wh_id = hum.wh_id
						  AND ops.parent_hu_id = hum.parent_hu_id
						  AND ops.employee_id = @in_employee_id
						  AND ops.[type] = N'LOADING')
			AND NOT EXISTS (	SELECT 1 
								FROM t_order_vas_code (NOLOCK)
								WHERE wh_id = @in_wh_id 
									AND vas_code = N'VASCOMMENT' )							
			AND (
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
					)
			)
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
*/

--UPDATE hum
--SET status = 'C'
--, hum.location_id = 'LDOOR12'
--FROM dbo.t_hu_master hum 
--WHERE parent_hu_id = '10570664'

--UPDATE pkd
--SET status = 'PACKED'
--, pkd.packed_quantity = pkd.picked_quantity
--FROM t_pick_detail pkd 
--JOIN dbo.t_hu_master hum 
--ON hum.hu_id = pkd.container_id
--AND hum.wh_id = pkd.wh_id
--WHERE hum.hu_id = '10570664'
--AND hum.wh_id = @wh
--AND pkd.wave_id = '10366'

DECLARE @wh NVARCHAR(10) = N'KC'
    , @item NVARCHAR(30) = N''
    , @uom NVARCHAR(20) = N''
    , @order NVARCHAR(60) = N''
    , @po NVARCHAR(60) = N''
    , @load NVARCHAR(8) = N'96808'
    , @wave NVARCHAR(40) = N''
    , @hu NVARCHAR(44) = N'10570664'
    , @location NVARCHAR(100) = N''
    , @fork NVARCHAR(100) = N''
    , @zone NVARCHAR(20) = N''
    , @pick_area NVARCHAR(20) = N''
    , @employee NVARCHAR(20) = N'HQBVARNE'
    , @debug INT = 1

	DECLARE
		@out_sys_shortmsg			NVARCHAR(20)
	,	@out_deadlock_flag			INT	

BEGIN TRAN

	SELECT orm.wave_id, order_id, host_wms_status,--(
		invoice_id, ship_status, pkd.container_id, hum.location_id, pkd.*
	FROM t_outbound_load ol (NOLOCK) 
	JOIN t_outbound_load_shipments ols (NOLOCK)
		ON  ols.wh_id = ol.wh_id
		AND ols.load_number = ol.load_number
	JOIN t_outbound_shipment_orders oso (NOLOCK)
		ON  oso.wh_id = ols.wh_id
		AND oso.shipment_number = ols.shipment_number
	JOIN t_order orm (NOLOCK)
		ON  orm.wh_id = oso.wh_id
		AND orm.order_number = oso.order_number
	JOIN t_pick_detail pkd (NOLOCK)
		ON orm.wh_id = pkd.wh_id
		AND orm.wave_id = pkd.wave_id
		AND orm.order_number = pkd.order_number
	JOIN t_hu_master hum (NOLOCK)
		ON pkd.wh_id = hum.wh_id
		AND pkd.container_id = hum.hu_id
	WHERE	ol.wh_id = 'KC'
		AND ol.load_number = '96808'
		AND orm.order_number = '84661418.01'
		--AND pkd.status <> 'LOADED'
		--AND pkd.status = 'LOADED'



--UPDATE hum
--SET location_id = 'DOOR12' 
--FROM dbo.t_hu_master hum WITH (NOLOCK)
--WHERE hum.hu_id = '10570664'
--AND hum.wh_id ='KC'



	--UPDATE pkd
	--SET status = 'LOADED'
	--, pkd.loaded_quantity = pkd.picked_quantity
	--FROM t_pick_detail pkd 
	--JOIN dbo.t_hu_master hum 
	--ON hum.hu_id = pkd.container_id
	--AND hum.wh_id = pkd.wh_id
	--WHERE hum.hu_id = '10570664'
	--AND hum.wh_id = @wh
	--AND pkd.wave_id = '10366'


	--SELECT * 
	--FROM t_pick_detail pkd 
	--JOIN dbo.t_hu_master hum 
	--ON hum.hu_id = pkd.container_id
	--AND hum.wh_id = pkd.wh_id
	--WHERE hum.hu_id = '10570664'
	--AND hum.wh_id = 'KC'
	--AND pkd.wave_id = '10366'

	--SELECT * FROM t_outbound_pallet_assign WITH (NOLOCK) WHERE wh_id = 'KC' 

--search 'INSERT INTO t_outbound_pallet_assign'
		/*RECORD THE PALLET ASSIGNMENT*/
		--DECLARE @out_flag_found INT = 1
		--INSERT INTO t_outbound_pallet_assign(												--MAMT 2015.09.28
		--				--unique_id
		--	wh_id,
		--	employee_id,
		--	[type],
		--	parent_hu_id,
		--	date_inserted
		--)
		--SELECT
		--				--unique_id
		--	'KC',		--wh_id
		--	'HQBVARNE',	--employee_id 'HQBVARNE'
		--	'LOADING',			--type
		--	'10570664',	--parent_hu_id '10570664'
		--	GETDATE()			--date_inserted
		--WHERE @out_flag_found = 1
		--	AND NOT EXISTS (SELECT * FROM t_outbound_pallet_assign WITH (NOLOCK)  --JPM, 11/17/15 (case 19544): Added not exists logic
		--						WHERE employee_id = 'HQBVARNE' --@employee
		--							AND wh_id = 'KC'-- @wh
		--							AND parent_hu_id = '10570664'
		--							AND [type] = N'LOADING') 
		SELECT *  
		FROM dbo.t_outbound_pallet_assign WITH (NOLOCK) 
		WHERE wh_id = 'KC'

		SELECT * FROM t_pick_detail pkd WITH (NOLOCK) WHERE wh_id = 'KC' AND pkd.order 


--SELECT * FROM t_employee WITH (NOLOCK) WHERE id LIKE 'HQB%'

		--SELECT * 
		--FROM t_outbound_pallet_assign --MAMT 2015.09.30
		--WHERE wh_id = 'KC' --@wh_id
		--  --AND employee_id = @employee_id
		--  --AND [type] = N'LOADING'
		--  AND parent_hu_id = '10570664' -- @parent_hu_id

	EXEC [dbo].[usp_ldng_val_loc]
		@in_tran_type				= '343'
	,	@in_wh_id					= 'KC'
	,	@in_device_id				= 'WT_007'
	,	@in_employee_id				= @employee
	,	@in_fork_id					= 'HQBVARNE'
	,	@out_sys_shortmsg			= @out_sys_shortmsg		OUTPUT
	,	@out_deadlock_flag			= @out_deadlock_flag	OUTPUT
	,	@in_location_id				= 'LDOOR12'
	,	@in_load_id					= '96808'
	,	@in_parent_hu_id			= '10570664'
	,	@in_door_location_id		= 'LDOOR12'
	,	@in_load_val_type			= 'DOOR'
	,	@in_force_load_flag			= 0
	,	@debug						= 1

		SELECT 
		@out_sys_shortmsg	
	,	@out_deadlock_flag	


				EXEC [dbo].[usp_update_location_in_out]
				@out_sys_shortmsg	= @out_sys_shortmsg		OUTPUT,
				@out_deadlock_flag	= @out_deadlock_flag	OUTPUT,
				@in_wh_id			= @wh,
				@in_source_location	= 'DOOR12',
				@in_dest_location	= 'LDOOR12',
				@in_debug =1 

	SELECT *
	FROM t_hu_master (NOLOCK)
	WHERE wh_id = 'KC'
		AND location_id = 'DOOR12'

	SELECT *
	FROM t_hu_master WITH (NOLOCK)
	WHERE parent_hu_id = '10570664'

	SELECT '' AS "t_TranLogHolding", * 
	FROM dbo.t_tran_log_holding tol 
	WHERE tol.outbound_order_number = '84661418.01' 
	AND tol.tran_type = '426'
/********************************************************
USED the HJ App to move from LOADED to Shipped 
The code below was used to correct the one errant pallet

********************************************************/
BEGIN TRAN

UPDATE t_pick_detail SET status = 'SHIPPED', shipped_quantity = packed_quantity WHERE pick_id = '98901765'

USE [AAD]
GO

INSERT INTO [dbo].[t_hu_master_shipped]
           ([wh_id]
           ,[hu_id]
           ,[type]
           ,[load_id]
           ,[shipment_number]
           ,[control_number]
           ,[location_id]
           ,[subtype]
           ,[status]
           ,[fifo_date]
           ,[load_position]
           ,[haz_material]
           ,[load_seq]
           ,[ver_flag]
           ,[zone]
           ,[reserved_for]
           ,[container_type]
           ,[stop_id]
           ,[parent_hu_id]
           ,[user_id]
           ,[disposition]
           ,[shipped]
           ,[ship_status]
           ,[sent_to_host]
           ,[cod_amount]
           ,[weight]
           ,[pack_seq]
           ,[packed_user_id]
           ,[sscc_id]
           ,[container_number]
           ,[label_status]
           ,[packed_on]
           ,[putaway_loc]
           ,[partial_order_ship_flag]
           ,[actual_shipment_number]
           ,[actual_load_id]
           ,[flag_split_bol]
           ,[vas_complete_date])
     SELECT
           wh_id
           ,hu_id
           ,type
           ,'96808'
           ,shipment_number
           ,control_number
           ,location_id
           ,subtype
           ,'A'
           ,fifo_date
           ,load_position
           ,haz_material
           ,load_seq
           ,ver_flag
           ,zone
           ,reserved_for
           ,container_type
           ,stop_id
           ,parent_hu_id
           ,user_id
           ,disposition
           ,GETDATE()
           ,NULL
           ,0
           ,NULL
           ,NULL
           ,NULL
           ,NULL
           ,sscc_id
           ,NULL
           ,NULL
           ,NULL
           ,NULL
           ,NULL
           ,NULL
           ,NULL
           ,0
           ,vas_complete_date
  FROM t_hu_master 
  WHERE  hu_id = '10570664' and wh_id = 'KC'

  USE [AAD]


INSERT INTO [dbo].[t_stored_item_shipped]
           ([sequence]
           ,[item_number]
           ,[load_number]
           ,[actual_qty]
           ,[unavailable_qty]
           ,[status]
           ,[wh_id]
           ,[location_id]
           ,[fifo_date]
           ,[expiration_date]
           ,[reserved_for]
           ,[lot_number]
           ,[inspection_code]
           ,[serial_number]
           ,[type]
           ,[put_away_location]
           ,[stored_attribute_id]
           ,[hu_id]
           ,[coo]
           ,[shipped]
           ,[ship_status]
           ,[sent_to_host])
     SELECT
           sequence
           ,item_number
           ,'96808'
           ,actual_qty
           ,unavailable_qty
           ,status
           ,wh_id
           ,location_id
           ,fifo_date
           ,expiration_date
           ,reserved_for
           ,lot_number
           ,NULL
       ,NULL
           ,type
           ,put_away_location
           ,stored_attribute_id
           ,hu_id
           ,NULL
           ,GETDATE()
           ,NULL
           ,0
  FROM t_stored_item
  WHERE  hu_id = '10570664' and wh_id = 'KC'



  DELETE FROM t_stored_item WHERE  hu_id = '10570664' and wh_id = 'KC'
  DELETE FROM t_hu_master WHERE  hu_id = '10570664' and wh_id = 'KC'



  --SELECT * FROM t_stored_item WHERE  hu_id = '10570664' and wh_id = 'KC'
    --SELECT * FROM t_stored_item_shipped WHERE load_number = '96808' and wh_id = 'KC'

--SELECT top 100 * FROM t_hu_master_shipped with(NOLOCK) where wh_id = 'KC' and hu_id = parent_hu_id

--Commit TRAN
ROLLBACK TRAN