

SELECT TOP 100 *
FROM t_stored_item WITH (NOLOCK)
WHERE 1 = 1 	
AND wh_id = 'RE' 
AND item_number = 'FRI36131'
AND location_id = 'LOSTITMLOC'
--AND sto_id = 120566952
-- sto_id = 120566952

SELECT * 
FROM t_stored_item sto WITH (NOLOCK)	
WHERE 1 =1 
AND sto.sto_id = '120566952'



BEGIN TRAN

	SELECT * 
	FROM t_stored_item sto WITH (NOLOCK)	
	WHERE 1 = 1 
	AND sto.sto_id = '120566952'

	UPDATE t_stored_item 
	SET type = 0 
	WHERE 1 = 1
	AND sto_id = '120566952'

	SELECT *
	FROM t_stored_item sto WITH (NOLOCK)
	WHERE	sto_id = '120566952'


--COMMIT TRAN 
ROLLBACK TRAN