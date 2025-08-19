DECLARE @wh NVARCHAR(10) = N'RE'
	, @item NVARCHAR(30) = N''
	, @uom NVARCHAR(20) = N''
	, @order NVARCHAR(60) = N'85446146.01'
	, @load NVARCHAR(8) = N''
	, @wave NVARCHAR(40) = N'15869'
	, @hu NVARCHAR(44) = N''
	, @location NVARCHAR(100) = N''
	, @zone NVARCHAR(20) = N''
	, @pick_area NVARCHAR(20) = N''
	, @employee NVARCHAR(20) = N''
	, @debug INT = 0

BEGIN TRAN

SELECT * FROM t_pick_detail WITH(NOLOCK)
WHERE wh_id = @wh AND wave_id = @wave	
	AND status NOT IN (N'CANCELED', N'CANCELLED', N'LOADED', N'SHIPPED')


----cancel gelpack
UPDATE t_pick_detail SET status = 'CANCELED' 
WHERE wh_id = @wh AND wave_id = @wave
	AND status NOT IN (N'CANCELED', N'CANCELLED', N'LOADED', N'SHIPPED')

----send ship confirm
INSERT INTO t_tran_log_holding (
	tran_type
	, description
	, start_tran_date
	, start_tran_time
	, end_tran_date
	, end_tran_time
	, employee_id
	, wh_id
	, sys_device
	, outbound_order_number
	, calling_procedure
	)
	SELECT
	'426'
	, 'Gemini Ship Confirm'
	, CAST(GETDATE() AS DATE) --start_tran_date
	, CAST(GETDATE() AS TIME) --start_tran_time
	, CAST(GETDATE() AS DATE) --end_tran_date
	, CAST(GETDATE() AS TIME) --end_tran_time
	, 'VTRBILL'
	, orm.wh_id
	, 'SQL'
	, orm.order_number
	, 'Manual Insert HJ-11796'
	FROM t_order orm
	WHERE orm.wh_id = @wh
	AND orm.order_number = @order
	AND ISNULL(orm.ship_confirm_sent, 0) <> 1

SELECT * FROM t_wave_master WITH(NOLOCK)
WHERE wh_id = @wh AND wave_id = @wave	

SELECT host_wms_status, * FROM t_order WITH(NOLOCK)
WHERE wh_id = @wh AND order_number = @order

--ROLLBACK TRAN
COMMIT TRAN