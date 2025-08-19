USE AAD
GO
/*******************************************************************************
-- Testing 
--		usp_vistar_print_driver_documents_xml
--		usp_vistar_print_outbound_documents_xml
--		usp_vistar_print_outbound_documents_pack_xml
--
******************************************************************************/
--search 'load_number'
--search order_number
--SELECT TOP 100 * FROM t_outbound_load				WHERE load_number = 36631 --158 --39510 
--SELECT TOP 100 * FROM t_ww_load_plan_tasks			WHERE wh_id LIKE 'DE'  AND load_number = 36631 --39510 
--SELECT TOP 100 * FROM t_outbound_load_shipments		WHERE load_number = 36631 --39510 
--SELECT TOP 100 * FROM t_outbound_shipment			WHERE shipment_number  = 606907 --wh_id LIKE 'DE'
--SELECT TOP 100 * FROM t_order
--SELECT TOP 100 * FROM t_order_detail
--SELECT TOP 100 * FROM t_pick_detail

--SELECT type, location_id, parent_hu_id, disposition, pallet_build_status 
--FROM dbo.t_hu_master  hum
--WHERE wh_id = 'DE'
--AND hu_id <> parent_hu_id

--SELECT sto.hu_id, sto.location_id, sto.item_number, sto.actual_qty, sto.type, *
--FROM dbo.t_stored_item sto WITH(NOLOCK)
--WHERE wh_id = 'DE' 

----SELECT *, order_number, shipment_number 
----FROM t_outbound_load obl
----JOIN t_outbound_load_shipments ols
----	ON obl.wh_id= ols.wh_id
----JOIN t_outbound_shipment os
----	ON os.wh_id = obl.wh_id
----WHERE obl.status LIKE 'OPEN' AND obl.wh_id LIKE 'DE'

--load_number		shipment_number		wh_id	shipment_number		order_number	order_id
--39502			629843				DE		629843				77205053.01		2277312

--search 'container_id'

--SELECT orm.pro_number, * 
--FROM dbo.t_outbound_load ol WITH(NOLOCK)
--JOIN dbo.t_outbound_load_shipments ols WITH(NOLOCK)
--	ON ols.wh_id = ol.wh_id
--	AND ols.load_number = ol.load_number
--JOIN [dbo].[t_outbound_shipment_orders] oso WITH(NOLOCK)
--	ON oso.wh_id = ols.wh_id
--	AND oso.shipment_number = ols.shipment_number
--JOIN t_order orm WITH (NOLOCK)
--	ON orm.wh_id = oso.wh_id
--	AND orm.order_number = oso.order_number
--WHERE ol.wh_id = 'DE' --@wh_id
--	AND ol.load_number = 39502 -- @load_number 
--	AND orm.order_number = '77205053.01'

--SELECT pro_number, * 

--FROM dbo.t_order orm
--UPDATE t_order
--SET pro_number = 12345
--WHERE 1=1 
--	AND pro_number IS NOT NULL 
--	AND orm.load_number = 39502 -- @load_number 
--	AND order_number = '77205053.01'
--	AND order_id = 2277312
--	AND wh_id LIKE 'DE'

--search 'in_station'

--SELECT * FROM dbo.t_printer prt WHERE wh_id LIKE 'DE'




--select *
--FROM [dbo].[t_pick_detail] 
--WHERE 1=1
--AND ([status] NOT like 'CANCELED' 
--	AND [status] NOT like 'CANCELLED')
--AND [status] LIKE 'PICKED'
--ORDER BY order_number

	 --[order_number] LIKE '88902011%'
-- CLOSED
-- LOADED
-- PACKED
-- PICKED
-- RELEASED
-- SHIPPED

DECLARE @wh NVARCHAR(10) = N''
    , @item NVARCHAR(30) = N''
    , @uom NVARCHAR(20) = N''
    , @order NVARCHAR(60) = N''
    , @po NVARCHAR(60) = N''
    , @load NVARCHAR(8) = N''
    , @wave NVARCHAR(40) = N''
    , @hu NVARCHAR(44) = N''
    , @location NVARCHAR(100) = N''
    , @fork NVARCHAR(100) = N''
    , @zone NVARCHAR(20) = N''
    , @pick_area NVARCHAR(20) = N''
    , @employee NVARCHAR(20) = N''
    , @debug INT = 1
--
--	User Vars 
--
	, @out_sysshort				VARCHAR(20)
	, @out_deadlock_flag		INT
--BEGIN TRAN

----SELECT TOP 100 * FROM AAD.[dbo].[t_load_master]
----SELECT TOP 100 * FROM AAD.[dbo].[t_outbound_load_shipments]

--EXEC [dbo].[usp_vistar_print_driver_documents_xml]
--	@in_ww_username = 'BRETT',
--	@in_wh_id = 'DE',
--	@in_load_number = '39502',
--	@in_printer_id = 'DEVC001',	--PRINTER0001	--PHQ557
--	@in_hazmat = 1,
--	@in_bol = 1,
--	@in_pallet_manifest = 1,
--	@in_master_route_manifest = 1,
--	@in_container_contents = 1,
--	@in_pick_up_request = 1,
--	@in_pack_list = 1,
--	@in_invoice_810 = 1,
--	@in_load_diagram = 1,
--	@in_delivery_summary = 1,
--	@in_debug = 1,
--	@out_sysshort = @out_sysshort	OUTPUT,
--	@out_deadlock_flag = @out_deadlock_flag OUTPUT

--SELECT @out_sysshort, @out_deadlock_flag

--SELECT * FROM t_print_queue ORDER BY inserted DESC 

--ROLLBACK TRAN


--BEGIN TRAN

--DECLARE  @out_report_count	INT
--		,@in_debug			INT 

--EXEC [dbo].[usp_vistar_print_outbound_documents_xml]
--	@in_wh_id = 'DE',
--	@in_order_number = '77205053.01',
--	@in_station = 'PCKST001',
--	@out_report_count = @out_report_count OUTPUT,
--	@out_sysshort = @out_sysshort	OUTPUT,
--	@out_deadlock_flag = @out_deadlock_flag OUTPUT,
--	@in_debug = 1

--SELECT @out_report_count as RPTCount, @out_sysshort as SysShort, @out_deadlock_flag as DeadlockFlg
	
--SELECT * FROM t_print_queue ORDER by inserted DESC

--ROLLBACK TRAN

DECLARE @out_report_count INT 
BEGIN TRAN

EXEC [dbo].[usp_vistar_print_outbound_documents_pack_xml]
	@in_wh_id = 'DE',
	@in_order_number = '77205053.01',
	@in_container_id = 'W.00009538',
	@in_station = 'PCKST001',
	@out_report_count = @out_report_count OUTPUT,
	@out_sysshort = @out_sysshort	OUTPUT,
	@out_deadlock_flag = @out_deadlock_flag OUTPUT,
	@in_debug = 1


SELECT @out_report_count as RPTCount, @out_sysshort as SysShort, @out_deadlock_flag as DeadlockFlg
	
SELECT * FROM t_print_queue ORDER by inserted DESC

ROLLBACK TRAN



--select * from t_printer 
--select * 
--from t_location 
--where wh_id like 'DE' 
--AND location_id like 'PCKST001%' 
--order by location_id 