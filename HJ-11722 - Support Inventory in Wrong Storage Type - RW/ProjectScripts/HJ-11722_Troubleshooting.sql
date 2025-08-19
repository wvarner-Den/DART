DECLARE @wh NVARCHAR(10) = N'KC'
    , @item NVARCHAR(30) = N''
    , @uom NVARCHAR(20) = N''
    , @order NVARCHAR(60) = N''
    , @po NVARCHAR(60) = N''
    , @load NVARCHAR(8) = N'100213'
    , @wave NVARCHAR(40) = N''
    , @hu NVARCHAR(44) = N''
    , @location NVARCHAR(100) = N''
    , @fork NVARCHAR(100) = N''
    , @zone NVARCHAR(20) = N''
    , @pick_area NVARCHAR(20) = N''
    , @employee NVARCHAR(20) = N''
    , @debug INT = 0

BEGIN TRAN
--wave 26641

--SELECT * FROM t_wes_carton_label_queue WITH (NOLOCK) WHERE wh_id LIKE 'KC' AND [status] <> 'C'

--SELECT TOP 100 * FROM [dbo].[t_wes_carton_label_queue] WHERE hu_id LIKE 'W.09696739'

UPDATE [dbo].[t_wes_carton_label_queue]
SET [status] = 'N'
WHERE hu_id LIKE 'W.09696739' 
COMMIT TRAN


--SELECT * FROM t_whse_route WITH(NOLOCK)
--WHERE route_id LIKE '444%'

--two wave ids under the same load id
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

--DELETE FROM oso 
--FROM t_outbound_load ol (NOLOCK)
--JOIN t_outbound_load_shipments ols (NOLOCK)
--	ON  ols.wh_id = ol.wh_id
--	AND ols.load_number = ol.load_number
--JOIN t_outbound_shipment_orders oso (NOLOCK)
--	ON  oso.wh_id = ols.wh_id
--	AND oso.shipment_number = ols.shipment_number
--JOIN t_order orm (NOLOCK)
--	ON  orm.wh_id = oso.wh_id
--	AND orm.order_number = oso.order_number
--JOIN t_whse_route wr WITH(NOLOCK)
--	ON wr.src_wh_id = orm.wh_id
--	AND wr.route_id = orm.route
--JOIN t_ship_via sv WITH(NOLOCK)
--	ON sv.wh_id = wr.src_wh_id
--	AND sv.ship_via = wr.ship_via
--WHERE	ol.wh_id = @wh
--	AND orm.status = 'RELEASED'
--	AND ol.route <> orm.route
--	AND sv.ship_via <> 'ADD'		--don't mess with add on orders they are allowed to be mismatched load and order route tie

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


--SELECT * FROM t_outbound_load WITH(NOLOCK)
--WHERE wh_id = @wh
--	AND load_number = @load



ROLLBACK TRAN