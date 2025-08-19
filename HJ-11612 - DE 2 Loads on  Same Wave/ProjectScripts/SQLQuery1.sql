SELECT  *
FROM t_oso_logging WITH (NOLOCK)
WHERE 1=1 
--AND oso_shipment_number = '1330591'
--AND order_number IN ('85101294.01')
AND load_id IN ('102881','102882')
ORDER BY insert_time


102881, 102882 
85101294.01


SELECT * 
FROM t_outbound_load ol (NOLOCK)
--WHERE ol.load_number IN ('102881','102882')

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
WHERE	ol.wh_id = 'DE'
	AND orm.status = 'RELEASED'
	AND ol.route <> orm.route
	AND sv.ship_via <> 'ADD'
	AND ol.load_number IN ('102881','102882')--don't mess with add on orders they are allowed to be mismatched load and order route tie
ORDER BY 1 ASC