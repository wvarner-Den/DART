
BEGIN TRAN
	SELECT status, *  
	FROM  t_pick_detail pd WITH (NOLOCK) 
	WHERE 1= 1 
	AND wh_id = 'RE' 
	AND order_number = '85426914.01'
	AND planned_quantity = 0

	SELECT status, * 
	FROM  t_pick_detail pd WITH (NOLOCK) 
	WHERE 1= 1 
	AND wh_id = 'RE' 
	AND order_number = '85429497.01'
	AND planned_quantity = 0

	UPDATE t_pick_detail
	SET status = 'CANCELED'
	WHERE pick_id = 107035014

	UPDATE t_pick_detail
	SET status = 'CANCELED'
	WHERE pick_id = 107035015

	SELECT status, * 
	FROM  t_pick_detail pd WITH (NOLOCK) 
	WHERE 1= 1 
	AND wh_id = 'RE' 
	AND order_number = '85429497.01'
	AND planned_quantity = 0

	SELECT status, *  
	FROM  t_pick_detail pd WITH (NOLOCK) 
	WHERE 1= 1 
	AND wh_id = 'RE' 
	AND order_number = '85426914.01'
	AND planned_quantity = 0

--ROLLBACK TRAN
COMMIT TRAN