DECLARE @wh NVARCHAR(10) = N'TX'
    , @item NVARCHAR(30) = N''
    , @uom NVARCHAR(20) = N''
    , @order NVARCHAR(60) = N''
    , @po NVARCHAR(60) = N''
    , @load NVARCHAR(8) = N'121928'
    , @wave NVARCHAR(40) = N''
    , @hu NVARCHAR(44) = N''
    , @location NVARCHAR(100) = N''
    , @fork NVARCHAR(100) = N''
    , @zone NVARCHAR(20) = N''
    , @pick_area NVARCHAR(20) = N''
    , @employee NVARCHAR(20) = N''
    , @debug INT = 0


--two wave ids under the same load id - NOPE 
SELECT orm.order_number, orm.route, oso.shipment_number, ol.load_number, ol.route
	, CASE WHEN orm.route <> ol.route THEN 'NO BUENO' ELSE '' END AS decision
	, orm.promised_date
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
JOIN t_whse_route wr WITH(NOLOCK)
	ON wr.src_wh_id = orm.wh_id
	AND wr.route_id = orm.route
JOIN t_ship_via sv WITH(NOLOCK)
	ON sv.wh_id = wr.src_wh_id
	AND sv.ship_via = wr.ship_via
WHERE	ol.wh_id = @wh
	AND orm.status = 'RELEASED'
	AND ol.route <> orm.route
	AND sv.ship_via <> 'ADD'		--don't mess with add on orders they are allowed to be mismatched load and order route tie
ORDER BY 1 ASC

--PICKS PER LOAD = 0 
SELECT orm.order_number, ol.load_number, orm.ship_status, hum.hu_id, hum.location_id, pkd.*
FROM t_pick_detail pkd WITH(NOLOCK)
JOIN t_hu_master hum (NOLOCK)
	ON pkd.wh_id = hum.wh_id
	AND pkd.container_id = hum.hu_id
INNER JOIN t_order orm WITH(NOLOCK)	
	ON orm.wh_id = pkd.wh_id
	AND orm.order_number = pkd.order_number
INNER JOIN t_outbound_shipment_orders oso (NOLOCK)
	ON  oso.wh_id = orm.wh_id
	AND oso.order_number = orm.order_number
INNER JOIN t_outbound_load_shipments ols (NOLOCK)
	ON  ols.wh_id = oso.wh_id
	AND ols.shipment_number = oso.shipment_number
INNER JOIN t_outbound_load ol WITH(NOLOCK)
	ON ol.wh_id = ols.wh_id
	AND ol.load_number = ols.load_number
WHERE 1=1  
AND orm.wh_id = 'TX' --@wh_id
AND orm.order_number = '85934812.01'--@order_number


-- CHECK - Outbound 
DECLARE @wh_id			NVARCHAR(10)	= 'TX'
	,	@order_number	NVARCHAR(50)	= '85935239'
	,	@wave_id		NVARCHAR(50)	= '8771'
	,	@load_number	NVARCHAR(50)	= ''
	,	@item_number	NVARCHAR(50)	= '%'
	,	@employee_id	NVARCHAR(50)	= '%'
	,	@hu_id			NVARCHAR(50)	= '%'
	,	@location_id	NVARCHAR(50)	= '%'
	,	@tran_log_id	NVARCHAR(50)	= '%'

--SEARCH OUTBOUND LOADS - GOOD LOADS from TX 
SELECT *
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
WHERE	ol.wh_id = @wh_id
	--AND ol.load_number = 'TTRE02267'
	AND orm.order_number IN (
	
	 '85935239.01'
	,'85939273.01'
	,'85955114.01'
	,'85955183.01'
	,'85955314.01'
	,'85955318.01'
	
	)
	AND ol.ship_date > '2025-07-21'


	DECLARE @wh_id			NVARCHAR(10)	= 'TX'
	,	@order_number	NVARCHAR(50)	= '85935239'
	,	@wave_id		NVARCHAR(50)	= '8771'
	,	@load_number	NVARCHAR(50)	= ''
	,	@item_number	NVARCHAR(50)	= '%'
	,	@employee_id	NVARCHAR(50)	= '%'
	,	@hu_id			NVARCHAR(50)	= '%'
	,	@location_id	NVARCHAR(50)	= '%'
	,	@tran_log_id	NVARCHAR(50)	= '%'

--SEARCH OUTBOUND LOADS for the BAD LOAD 
SELECT ol.status ol_status, orm.status orm_status, *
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
WHERE	ol.wh_id = @wh_id
	--AND ol.load_number = 'TTRE02267'
	AND orm.order_number IN (
	
	 '85934812.01'
	)

-- NOTHING IN PKD 

SELECT  *
FROM t_pick_detail pkd (NOLOCK)
WHERE	pkd.wh_id = 'TX'
	AND pkd.order_number = '85934812.01'--@order_number
	--AND pkd.item_number = @item_number
	--AND pkd.container_id = @hu_id
	AND pkd.status NOT IN ('SHIPPED', 'CLOSED', 'CANCELED', 'CANCELLED')


-- FIX STATUS to CANCELED for BAD ORDER THAT was CANCELED 
BEGIN TRAN 
UPDATE ol
SET ol.status = 'CANCELED'
--SELECT ol.status, orm.status, *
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
WHERE	ol.wh_id = 'TX' --
	--AND ol.load_number = 'TTRE02267'
	AND orm.order_number IN (
	 '85934812.01'
	)

UPDATE orm
SET 
  orm.status = 'CANCELED'
, orm.host_wms_status = 'ORDCNL' 
, orm.ship_status = 'CNL'

--SELECT ol.status ol_status, orm.status orm_status, orm.host_wms_status,  orm.ship_status, orm.*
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
WHERE	ol.wh_id = 'TX' --
AND orm.order_number IN (
	 '85934812.01'
	)

--ROLLBACK TRAN 
COMMIT TRAN 



select pq.printer_id, pt.printer_ip,  *
from t_print_queue pq with(nolock)
JOIN t_printer pt (NOLOCK)
	ON pq.printer_id = pt.printer_id
	AND pt.wh_id = 'RW'
where pq.status = 'N'
order by pq.inserted DESC

SELECT * FROM t_print_queue pq WITH (NOLOCK) WHERE pq.printer_id LIKE 'PRWRHOSP'

USE AAD
GO 
EXEC usp_job_process_print_queue


DECLARE @single_run_flag	NVARCHAR(1) = 'Y'

EXEC [dbo].[usp_job_process_print_queue]
	@single_run_flag	