DECLARE @wh NVARCHAR(10) = N'RE'
    , @item NVARCHAR(30) = N'NES25121'
    , @uom NVARCHAR(20) = N''
    , @order NVARCHAR(60) = N'88913957.01'
    , @po NVARCHAR(60) = N''
    , @load NVARCHAR(8) = N''
    , @wave NVARCHAR(40) = N''
    , @hu NVARCHAR(44) = N''
    , @location NVARCHAR(100) = N''
    , @fork NVARCHAR(100) = N''
    , @zone NVARCHAR(20) = N''
    , @pick_area NVARCHAR(20) = N''
    , @employee NVARCHAR(20) = N''
    , @debug INT = 1

BEGIN TRAN

--search 'available containers'

SELECT TOP 10 * FROM t_message_log_cartonization WITH(NOLOCK)
WHERE result NOT IN ('SUCCESS'
				, 'Error in cartonization socket call: An error occurred in the Microsoft .NET Framework while trying to load assembly id 65545. The server may be running out of resources, or the assembly may not be trusted with PERMISSION_SET = EXTERNAL_ACCESS or UNSAFE. Run the query again, or check documentation to'
				--, 'Products not loaded'
				, 'Timed Out Receiving'
)
	--AND xml_response <> '<error>Timed Out Receiving</error>'
	AND ip_address IS NOT NULL


SELECT order_number, item_number, order_uom
FROM t_order_detail WITH(NOLOCK)
WHERE wh_id = @wh
	AND order_number = @order

SELECT '' AS "b4", container_group, *
FROM t_item_uom WITH(NOLOCK)
WHERE wh_id = 'RE' --@wh
	AND item_number = @item
	AND uom = 'CS'


-- Original Length = 9.6, width = 5.3, height = 4.5
--UPDATE t_item_uom SET length = 17.25, width =  13.05, height = 16.20
--WHERE wh_id = @wh
--	AND item_number = @item
--	AND uom = 'CS'

SELECT '' AS 'after', container_group, *
FROM t_item_uom WITH(NOLOCK)
WHERE wh_id = @wh
	AND item_number = @item
	AND uom = 'CS'

SELECT * FROM dbo.t_item_uom WHERE item_number LIKE 'NES25121' AND uom = 'CS'


SELECT * FROM t_container_group WITH(NOLOCK)
WHERE wh_id = @wh



SELECT * FROM t_container_group_detail WITH(NOLOCK)
WHERE wh_id = 'RE'--@wh
	--AND container

SELECT * FROM t_container WITH(NOLOCK)
WHERE wh_id = 'RE' --@wh
	AND container_type = '22x16x14'


SELECT '' AS original--CASE WHEN ISNULL(uom.container_group, '') = '' THEN 'Default' ELSE  ISNULL(uom.container_group, '') END AS bottom_where_clause
		,CASE WHEN			--position 1
							( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
								AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
								AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  )
							--position 2
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END   
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  )
							--position 3
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  )
							--position 4
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  )
							--position 5
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  )
							--position 6
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  )
	THEN 1			--leave as fits
	ELSE 0 END	AS fits	--does not fit
	--FROM @unloaded_items tmp 
	--INNER JOIN t_item_uom uom WITH(NOLOCK)
	--	ON uom.item_number = tmp.item
	--	AND uom.uom = tmp.uom
	FROM t_item_uom uom WITH(NOLOCK)
	JOIN t_container_group cg WITH(NOLOCK)
		ON cg.wh_id = uom.wh_id
	JOIN t_container_group_detail cd WITH(NOLOCK)
		ON cg.wh_id = cd.wh_id
		AND cg.group_name = cd.group_name
	JOIN t_container ct WITH(NOLOCK)
		ON cd.wh_id = ct.wh_id
		AND cd.container_type = ct.container_type
	WHERE uom.wh_id = 'RE'
		AND uom.item_number = @item
		AND uom.uom = 'CS'
		AND ct.container_type IN ('22x16x14') -- (SELECT T.C.value('@containerid', 'NVARCHAR(60)') FROM @local_xml.nodes('(/cubeiq/containers/container)') AS T(C))
		AND cg.group_name = CASE WHEN ISNULL(uom.container_group, '') = '' THEN 'Default' ELSE  ISNULL(uom.container_group, '') END		--PCB 2021.12.20


SELECT '' AS Paul_changes--CASE WHEN ISNULL(uom.container_group, '') = '' THEN 'Default' ELSE  ISNULL(uom.container_group, '') END AS bottom_where_clause
		,CASE WHEN			--position 1
							( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
								AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
								AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  )
							--position 2
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END   
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  )
							--position 3
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  )
							--position 4
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  )
							--position 5
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  )
							--position 6
							OR ( uom.height <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
									AND uom.length <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
									AND uom.width <= CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.internal_width, 0 ) ELSE ISNULL(full_width, 0) END  )
	THEN 1			--leave as fits
	ELSE 0 END	AS fits	--does not fit
	--FROM @unloaded_items tmp 
	--INNER JOIN t_item_uom uom WITH(NOLOCK)
	--	ON uom.item_number = tmp.item
	--	AND uom.uom = tmp.uom
	FROM t_item_uom uom WITH(NOLOCK)
	JOIN t_container_group cg WITH(NOLOCK)
		ON cg.wh_id = uom.wh_id
	JOIN t_container_group_detail cd WITH(NOLOCK)
		ON cg.wh_id = cd.wh_id
		AND cg.group_name = cd.group_name
	JOIN t_container ct WITH(NOLOCK)
		ON cd.wh_id = ct.wh_id
		AND cd.container_type = ct.container_type
	WHERE uom.wh_id = 'RE'
		AND uom.item_number = @item
		AND uom.uom = 'CS'
		AND ct.container_type IN ('22x16x14') -- (SELECT T.C.value('@containerid', 'NVARCHAR(60)') FROM @local_xml.nodes('(/cubeiq/containers/container)') AS T(C))
		AND cg.group_name = CASE WHEN ISNULL(uom.container_group, '') = '' THEN cg.group_name ELSE  ISNULL(uom.container_group, '') END		--PCB 2021.12.20

--original dims from message
	--length="17.25" width="13.05" height="16.20"
	
	--item dims now 
	--16.5	12.5	15.75

ROLLBACK TRAN
