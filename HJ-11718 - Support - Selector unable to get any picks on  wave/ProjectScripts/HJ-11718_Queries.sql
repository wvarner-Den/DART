
DECLARE @wh NVARCHAR(10) = N'TX'
    , @item NVARCHAR(30) = N''
    , @uom NVARCHAR(20) = N''
    , @order NVARCHAR(60) = N''
    , @po NVARCHAR(60) = N''
    , @load NVARCHAR(8) = N''
    , @wave NVARCHAR(40) = N'%7762'
    , @hu NVARCHAR(44) = N''
    , @location NVARCHAR(100) = N''
    , @fork NVARCHAR(100) = N''
    , @zone NVARCHAR(20) = N''
    , @pick_area NVARCHAR(20) = N''
    , @employee NVARCHAR(20) = N''
    , @debug INT = 0

BEGIN TRAN
--SELECT * FROM dbo.t_whse WITH (NOLOCK)


DECLARE @wh_id			NVARCHAR(10)	= 'TX'
	,	@order_number	NVARCHAR(50)	= '85296761.01'
	,	@wave_id		NVARCHAR(50)	= ''
	,	@load_number	NVARCHAR(50)	= ''
	,	@item_number	NVARCHAR(50)	= 'HOL12342'
	,	@employee_id	NVARCHAR(50)	= ''
	,	@hu_id			NVARCHAR(50)	= '11252125'
	,	@location_id	NVARCHAR(50)	= ''
	,	@tran_log_id	NVARCHAR(50)	= ''

SELECT * FROM t_order o WITH (NOLOCK) WHERE order_number LIKE '85296761%'
--85296761.01

--SEARCH OUTBOUND LOADS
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
	AND ol.load_number = @load_number

	--PICKS PER LOAD
SELECT ol.load_number, pkd.* FROM t_pick_detail pkd WITH(NOLOCK) 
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
WHERE orm.wh_id = 'TX' AND orm.order_number = '85296761.01'

--SEARCH ORDERS
SELECT *
FROM t_order orm (NOLOCK)
WHERE	orm.wh_id = @wh_id
	AND orm.order_number = @order_number

--SEARCH ORDERS
SELECT *
FROM t_order_detail ord (NOLOCK)
WHERE	ord.wh_id = 'TX'--@wh_id
	AND ord.order_number = '85296761.01'--@order_number
	AND ord.item_number = @item_number
	-- HOL12342 released not picked or packed 


--SEARCH PICKS
SELECT pkd.container_id, *
FROM t_pick_detail pkd (NOLOCK)
WHERE	pkd.wh_id = 'TX' --@wh_id
	AND pkd.order_number = '85296761.01'--@order_number
	AND pkd.item_number = 'HOL12342'-- @item_number
	AND pkd.container_id = '11252125'--@hu_id
SELECT * FROM dbo.t_hu_master WITH (NOLOCK) 
WHERE  control_number = '85296761'

-- Commit TRAN
ROLLBACK TRAN