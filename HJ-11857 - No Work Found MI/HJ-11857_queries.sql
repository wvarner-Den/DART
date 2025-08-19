BEGIN TRAN
	
	search 'load_id'
	search 'route'
	
	SELECT ord.wave_id, route, * 
	FROM t_order ord WITH (NOLOCK) 
	WHERE 1=1 
	AND ord.wh_id = 'MI' 
	AND ord.route = '900122'
	AND ord.wave_id = '19569'

	SELECT container_id, cartonization_container_id, wave_id, wh_id, pallet_batch_id pbi, status sts, pick_location, user_assigned, item_number, work_type, *
	FROM t_pick_detail (NOLOCK)
	WHERE 1=1 --  
	AND wh_id = 'MI'
	--AND wave_id = 19569
	AND container_id = '118%'
	ORDER BY pallet_batch_id, status


	SELECT * FROM dbo.t_hu_master hum WITH (NOLOCK) WHERE hum.load_id = '118585'
	--looks like part of it is picked then dropped at loading door b4 the rest of the picks assigned to that pallet are picked
	--SELECT *
	--FROM t_tran_log (NOLOCK)
	--WHERE wh_id = 'MI'
	----AND destination_hu_id IN ('118585')				-- '10864484', '10864485', '10946355', '10864470', '10946354', '10909243', '11051744', '10946479', '10946425', '10946434', '10946353', '10945336')
	--ORDER BY start_tran_date, start_tran_time

	--SELECT item_number, location_id, *
	--FROM t_stored_item (NOLOCK)
	--WHERE wh_id = 'MI'
	--AND hu_id IN ('10864484', '10864485', '10946355', '10864470', '10946354', '10909243', '11051744', '10946479', '10946425', '10946434', '10946353', '10945336')
	
--	UPDATE t_pick_detail
--	SET container_id = cartonization_container_id
--	FROM t_pick_detail (NOLOCK)
--	WHERE wh_id = 'MI'
--	AND wave_id = 19569
--ROLLBACK TRAN
----COMMIT TRAN



BEGIN TRAN

SELECT container_id, hu.hu_id, *
FROM t_pick_detail pkd with(nolock)
LEFT OUTER JOIN t_hu_master hu with(nolock)
on pkd.wh_id = hu.wh_id
and pkd.container_id = hu.hu_id
WHERE wave_id IN ('19569')
AND pkd.wh_id = 'MI'
and pkd.status = 'RELEASED'

UPDATE pkd
SET container_id = NULL
FROM t_pick_detail pkd
LEFT OUTER JOIN t_hu_master hu
on pkd.wh_id = hu.wh_id
and pkd.container_id = hu.hu_id
WHERE wave_id IN ('19569')
AND pkd.wh_id = 'MI'
and pkd.status = 'RELEASED'

SELECT container_id, hu.hu_id, *
FROM t_pick_detail pkd with(nolock)
LEFT OUTER JOIN t_hu_master hu with(nolock)
on pkd.wh_id = hu.wh_id
and pkd.container_id = hu.hu_id
WHERE wave_id IN ('19569')
AND pkd.wh_id = 'MI'
and pkd.status = 'RELEASED'

COMMIT TRAN
