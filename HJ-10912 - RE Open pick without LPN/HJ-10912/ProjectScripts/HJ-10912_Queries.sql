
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
    , @debug INT = 0

BEGIN TRAN
	SELECT container_id, cartonization_container_id, totenization_container_id, status, *
	FROM t_pick_detail (NOLOCK)
	WHERE wh_id = 'RE'
	AND wave_id = '12590'
	AND status = 'RELEASED'
	AND container_id IS NULL
	
	UPDATE t_pick_detail
		SET container_id = cartonization_container_id
	FROM t_pick_detail (NOLOCK)
	WHERE wh_id = 'RE'
	AND wave_id = '12590'
	AND status = 'RELEASED'
	AND container_id IS NULL
	
	SELECT container_id, cartonization_container_id, totenization_container_id, status, *
	FROM t_pick_detail (NOLOCK)
	WHERE wh_id = 'RE'
	AND wave_id = '12590'
	AND status = 'RELEASED'
	AND container_id IS NULL


	SELECT *
	FROM t_pick_detail pkd WITH (NOLOCK)
	WHERE pkd.wave_id = '13403'
		AND pkd.status <> 'CANCELED' --'SHIPPED' all are CANCELED
		AND pkd.pick_id = 90478166


	UPDATE t_pick_detail 
	SET container_id = cartonization_container_id, work_type = '42' 
	WHERE pick_id = 90478166	

	SELECT *
	FROM t_pick_detail pkd WITH (NOLOCK)
	WHERE pkd.wave_id = '13403'
		AND pkd.status <> 'SHIPPED'
		AND pkd.pick_id = 90478166





ROLLBACK TRAN
--COMMIT TRAN


SELECT * FROM t_order WHERE order_number ='83878126%'
