BEGIN TRAN

--	85389495.01 - Present 
--	85425001.01	- Present 
--	85425284.01	- Present 
--	85440140.01	- Present 
 -- 85385916.01 - Present
 -- 85411983.01 - Present 
 --	85435270.01	- Present 
	SELECT DISTINCT order_number 
	SELECT status, error_message, initial_cartonize_flag, route_closed, ship_status, cartonize_date, *
	FROM t_order (NOLOCK)
	WHERE wh_id = 'MI'
	AND order_number IN ('85389495.01', '85425001.01',  '85425284.01', '85440140.01', '85385916.01','85411983.01','85435270.01' )
 

SELECT * 
FROM t_order 
WHERE 1=1  
-- AND order_id = '5000442'
AND order_number = '85385916.01'


SELECT  * 
FROM [dbo].[t_pick_detail_cartonize] WITH (NOLOCK)
WHERE 1 = 1 
AND order_number IN ('85389495.01', '85425001.01',  '85425284.01', '85440140.01', '85385916.01','85411983.01','85435270.01' )

SELECT [order_number],[line_number],type,uom, work_q_id, status, item_number,
ROW_NUMBER() OVER (PARTITION BY order_number, line_number, type, uom, work_q_id, status, item_number ORDER BY order_number, line_number ) AS rn 
FROM [dbo].[t_pick_detail_cartonize] WITH (NOLOCK)
WHERE order_number = '85385916.01'


SELECT ord.status, ol.* 
FROM t_order ord WITH(NOLOCK)
LEFT OUTER JOIN t_outbound_shipment_orders oso WITH(NOLOCK)
  ON ord.order_number = oso.order_number
  AND ord.wh_id = oso.wh_id
LEFT OUTER JOIN t_outbound_load_shipments ols with(nolock)
  ON oso.shipment_number = ols.shipment_number
  AND oso.wh_id = ols.wh_id
LEFT OUTER JOIN t_outbound_load ol with(nolock)
  on ols.load_number = ol.load_number
  AND ols.wh_id = ol.wh_id
WHERE ord.wh_id LIKE 'MI'
AND oso.order_number = '85385916.01'

	SELECT  *
	FROM t_pick_detail pd WITH(NOLOCK)
	WHERE wh_id = 'MI'
	AND order_number IN ('85389495.01', '85425001.01',  '85425284.01', '85440140.01', '8538916.01','8555411983.01','8543270.01' )
	-- Empty 

	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number ='85389495.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '85389495.01'
	--ROLLBACK TRAN
	COMMIT TRAN

	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number ='85425001.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '85425001.01'
	--ROLLBACK TRAN
	COMMIT TRAN

	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number = '85425284.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '85425284.01'
	--ROLLBACK TRAN
	COMMIT TRAN

	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number = '85440140.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '85440140.01'
	--ROLLBACK TRAN
	COMMIT TRAN

	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number = '85385916.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number =  '85385916.01'
	ROLLBACK TRAN
	-- COMMIT TRAN
	
	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number = '8555411983.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '8555411983.01'
	--ROLLBACK TRAN
	COMMIT TRAN

	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number ='85425001.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '85425001.01'
	--ROLLBACK TRAN
	COMMIT TRAN

	BEGIN TRAN
		UPDATE t_order
		SET status = N'RECARTONIZE', initial_cartonize_flag = 2, error_message =  NULL
		WHERE order_number ='8543270.01'

		EXECUTE usp_cartonize_order_cart_fix 1    

        SELECT ship_status, error_message, status 
		FROM t_order WITH(NOLOCK)
		WHERE order_number = '8543270.01'
	ROLLBACK TRAN
	--COMMIT TRAN