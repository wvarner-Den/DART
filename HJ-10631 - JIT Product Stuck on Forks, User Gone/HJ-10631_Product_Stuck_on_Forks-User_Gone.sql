DECLARE @wh NVARCHAR(10) = N'KC'
    , @item NVARCHAR(30) = N''
    , @uom NVARCHAR(20) = N''
    , @order NVARCHAR(60) = N''
    , @po NVARCHAR(60) = N''
    , @load NVARCHAR(8) = N''
    , @wave NVARCHAR(40) = N''
    , @hu NVARCHAR(44) = N''
    , @location NVARCHAR(100) = N''
    , @fork NVARCHAR(100) = N'KCPDONNI'
    , @zone NVARCHAR(20) = N''
    , @pick_area NVARCHAR(20) = N''
    , @employee NVARCHAR(20) = N''
    , @debug INT = 0

BEGIN TRAN
/*
SELECT * FROM t_hu_master WITH(NOLOCK)
WHERE wh_id = @wh
	AND location_id = @fork

SELECT * FROM t_stored_item WITH(NOLOCK)
WHERE wh_id = @wh
	AND location_id = @fork

SELECT '' AS other_lpns_in_JP01, * FROM t_hu_master WITH(NOLOCK)
WHERE wh_id = @wh
	AND location_id = 'JP01'

SELECT '' AS other_items_in_JP01, * FROM t_stored_item WITH(NOLOCK)
WHERE wh_id = @wh
	AND location_id = 'JP01'

--SELECT TOP 100 * FROM t_tran_log WITH(NOLOCK)
--WHERE wh_id = @wh
--	AND employee_id = @fork
--	AND N'09878066' IN (source_hu_id, destination_hu_id, source_parent_hu_id, destination_parent_hu_id)
--ORDER BY 1 DESC

UPDATE t_hu_master SET location_id = 'JP01'
WHERE wh_id = @wh
	AND location_id = @fork

UPDATE t_stored_item SET location_id = 'JP01'
WHERE wh_id = @wh
	AND location_id = @fork
*/

SELECT '' AS post_update_hum_JP01, * FROM t_hu_master WITH(NOLOCK)
WHERE wh_id = @wh
	AND location_id = 'JP01'

SELECT '' AS post_update_sto_JP01, * FROM t_stored_item WITH(NOLOCK)
WHERE wh_id = @wh
	AND location_id = 'JP01'


--INSERT INTO t_allocate_item (wh_id, item_number, processed_flag, calling_procedure)
--SELECT DISTINCT wh_id, item_number, 0, 'PCB HJ-10631'
--FROM t_stored_item WITH(NOLOCK)
--WHERE wh_id = @wh
--	AND location_id = 'JP01'
--	AND hu_id = '09878066'

SELECT * FROM t_allocate_item WITH(NOLOCK)
WHERE wh_id = @wh
	AND calling_procedure LIKE 'PCB%'

SELECT pick_location, *
FROM t_pick_detail WITH(NOLOCK)
WHERE wh_id = @wh
	AND status = 'RELEASED'
	AND item_number IN (SELECT DISTINCT item_number
						FROM t_stored_item WITH(NOLOCK)
						WHERE wh_id = @wh
							AND location_id = 'JP01'
							AND hu_id = '09878066'
					)

ROLLBACK TRAN