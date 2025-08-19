	
SELECT status, error_message, initial_cartonize_flag, route_closed, ship_status, cartonize_date, *
	FROM t_order (NOLOCK)
	WHERE wh_id = 'MI'
	AND order_number IN ('85389495.01', '85425001.01',  '85425284.01', '85440140.01', '85385916.01','85411983.01','85435270.01')

--85385916.01
SELECT  * 
FROM dbo.t_pick_detail_cartonize WITH (NOLOCK)
WHERE 1 = 1 
AND order_number IN ('85385916.01')


SELECT  * 
FROM dbo.t_pick_detail_cartonize WITH (NOLOCK)
WHERE 1 = 1 
AND order_number IN ('85389495.01', '85425001.01',  '85425284.01', '85440140.01', '85385916.01','85411983.01','85435270.01' )

/***********************************************/
	-- Verify nothing is in Picking 
	SELECT  * 
	FROM dbo.t_pick_detail_cartonize WITH (NOLOCK)
	WHERE 1 = 1 
	AND order_number IN ('85472524.01','85411983.01','85435270.01' )

	-- Recartonize orders 
	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number ='85472524.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

      SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '85472524.01'
	--ROLLBACK TRAN
	COMMIT TRAN ---

	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number ='85411983.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '85411983.01'
	--ROLLBACK TRAN
	COMMIT TRAN ---

	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number ='85435270.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '85435270.01'
	--ROLLBACK TRAN
	COMMIT TRAN ---



BEGIN TRAN
		
	--WARNING: Re-Cartonizing orders that are released will delete their pick records, messy!!

	--Check status and ensure it is not on a wave.
	SELECT wh_id, order_number, cartonize_date, error_message, status, wave_id
	FROM t_order WITH(NOLOCK)
	WHERE status IN (N'CARTONIZING', N'INIT_CART') 
		OR order_number IN ('85472524.01')--, '85337567.01', '85280090.01','85300240.01','85331845.01')
	ORDER BY cartonize_date

	SELECT *
	FROM t_pick_detail WITH (NOLOCK)
	WHERE wh_id = 'MI'
	AND wave_id = '18528'

	SELECT *
	FROM t_order WITH (NOLOCK)
	WHERE wh_id = 'MI'
	AND wave_id = '18535'

	SELECT *
	FROM t_wave_master WITH (NOLOCK)
	WHERE wh_id = 'MI'
	AND wave_id = '18535'

	-- Ensure no picks generated
	SELECT *
	FROM t_pick_detail WITH (NOLOCK)
	WHERE order_number IN ('85472524.01') --, '85273552.01', '85281986.01', '85282719.01', '85284661.01', '85280090.01')

	-- Cartonization pick records may exist but will get replaced on Re-Cart
	SELECT *
	FROM t_pick_detail_cartonize WITH (NOLOCK)
	WHERE order_number IN ('85472524.01')

	--UPDATE status to Re-Cart
	update t_order set status = N'RECARTONIZE', initial_cartonize_flag = 0, error_message =  null where order_number ='85472524.01'

	--OLD Method to by pass Rollup issues

	--exec usp_cartonize_order_zhj
	--	@in_thread_id = -1,
	--	@inp_order_number = '85337567.01',
	--	@in_debug = 0
	
	SELECT wh_id, order_number, cartonize_date, error_message, status, wave_id
	FROM t_order WITH(NOLOCK)
	WHERE status IN (N'CARTONIZING', N'INIT_CART') 
		OR order_number IN ('85472524.01')
	ORDER BY cartonize_date

	--NEW Method - Zakir worked out fix in one off SPROC in PROD, trying to get it to UAT and out.
	EXECUTE usp_cartonize_order_cart_fix 1    

    select ship_status, error_message, status from t_order with(nolock)
    where order_number ='85472524.01'

ROLLBACK TRAN