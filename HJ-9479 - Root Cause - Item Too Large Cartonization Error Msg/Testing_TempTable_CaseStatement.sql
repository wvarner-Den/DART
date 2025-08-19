DECLARE  @out_xml			XML
		, @in_xml			XML
		, @local_xml		XML 
		, @in_debug			INT = 1


SELECT @in_xml   = (SELECT xml_request FROM t_message_log_cartonization WHERE order_number =  N'88914129.01' AND date_inserted = '2025-03-04 08:41:40.620')
SELECT @out_xml = (SELECT xml_response FROM t_message_log_cartonization WHERE order_number =  N'88914129.01' AND date_inserted = '2025-03-04 08:41:40.620')
SET @local_xml = @in_xml

SELECT T.C.value('@containerid', 'NVARCHAR(60)') AS "IN" FROM @local_xml.nodes('(/cubeiq/containers/container)') AS T(C)

DROP TABLE IF EXISTS #unloaded_items 

CREATE TABLE #unloaded_items 
(		item			NVARCHAR(60),
		uom				NVARCHAR(20),
		prot_pkg_flag	NVARCHAR(1),
		fits			INT
)

			INSERT INTO #unloaded_items
				SELECT SUBSTRING(CAST(T.C.query('.') AS NVARCHAR(MAX)), CHARINDEX('"', CAST(T.C.query('.') AS NVARCHAR(MAX)))+1, CHARINDEX('|', CAST(T.C.query('.') AS NVARCHAR(MAX)))-22) AS "item", 	--unloaded item
						SUBSTRING(CAST(T.C.query('.') AS NVARCHAR(MAX)), CHARINDEX('|', CAST(T.C.query('.') AS NVARCHAR(MAX)))+1, 2) AS "uom",
						N'N' AS "prot_pkg_flag",
						1 AS "fits"
				FROM @out_xml.nodes('(/cubeiq/unloadedproducts/unloadedproduct)') AS T(C)							
				WHERE ISNULL(T.C.value('@loadableinownbox', 'nvarchar(10)'),'') <> 'true'


				UPDATE tmp SET prot_pkg_flag = ISNULL(itm.protective_packaging_flag, N'N')
				FROM #unloaded_items tmp 
					INNER JOIN t_item_master itm WITH(NOLOCK)
						ON itm.item_number = tmp.item
				WHERE itm.wh_id = 'RE' -- @local_wh_id

				SELECT * FROM #unloaded_items 

				SELECT T.C.value('@containerid', 'NVARCHAR(60)') AS "containerid" FROM @local_xml.nodes('(/cubeiq/containers/container)') AS T(C)
				
				DROP TABLE IF EXISTS #compareTable

				SELECT *, 1 AS "fits" 
				INTO #compareTable
				FROM (
						SELECT    uom.wh_id 
								, uom.height
								, uom.length
								, uom.width
								, ct.internal_height
								, ct.internal_length
								, ct.internal_width 
								, ct.full_height
								, ct.full_length
								, ct.full_width 
								, tmp.prot_pkg_flag
								, cg.group_name
								--, cg.group_name = (SELECT CASE WHEN ISNULL(ct.container_group, '') = '' THEN 'Default' ELSE  ISNULL(uom.container_group, '') END)
								, uom.container_group
								--, IIF( boolean_expression, true_value, false_value )
								--, COALESCE(cg.group_name,'Default',uom.container_group) AS "group_name"	
								, ct.container_type 
							FROM #unloaded_items tmp 
							INNER JOIN t_item_uom uom WITH (NOLOCK)
								ON uom.item_number = tmp.item
								AND uom.uom = tmp.uom
							JOIN t_container_group cg WITH (NOLOCK)
								ON cg.wh_id = uom.wh_id
							JOIN t_container_group_detail cd WITH (NOLOCK)
								ON cg.wh_id = cd.wh_id
								AND cg.group_name = cd.group_name
							JOIN t_container ct WITH (NOLOCK)
								ON cd.wh_id = ct.wh_id
								AND cd.container_type = ct.container_type 
							WHERE uom.wh_id = 'RE' -- @local_wh_id
								AND ct.container_type IN (
									 '1inLrgFoam'
									,'1inMedFoam'
									,'Ecom 12"'
									,'Large - RE'
									,'M1ENVELOPE'
									,'M2ENVELOPE'
									,'Medium RE'
									,'Small RE'
									,'ECOM12PROT|CHILLAmazon Mars'	)
						) foo 
						
						--SELECT * FROM #compareTable
						--AND cg.group_name = (SELECT CASE WHEN ISNULL(uom.container_group, '') = '' THEN cg.group_name ELSE  ISNULL(uom.container_group, '') END)		--PCB 2021.12.20



SELECT * FROM #unloaded_items

SELECT cg.group_name
	, uom.container_group
	, uom.*
	, cg.*
FROM #unloaded_items tmp 
INNER JOIN t_item_uom uom WITH(NOLOCK)
	ON uom.item_number = tmp.item
	AND uom.uom = tmp.uom
JOIN t_container_group cg WITH(NOLOCK)
	ON cg.wh_id = uom.wh_id
JOIN t_container_group_detail cd WITH(NOLOCK)
	ON cg.wh_id = cd.wh_id
	AND cg.group_name = cd.group_name
JOIN t_container ct WITH(NOLOCK)
	ON cd.wh_id = ct.wh_id
	AND cd.container_type = ct.container_type
WHERE uom.wh_id = 'RE' -- @local_wh_id
	AND ct.container_type IN (
							 '1inLrgFoam'
							,'1inMedFoam'
							,'Ecom 12"'
							,'Large - RE'
							,'M1ENVELOPE'
							,'M2ENVELOPE'
							,'Medium RE'
							,'Small RE'
							,'ECOM12PROT|CHILLAmazon Mars'
						)

--SELECT * FROM t_container_group cg WITH(NOLOCK) WHERE cg.group_name LIKE 'Default'


--SELECT *  FROM t_container_group cg WITH(NOLOCK) WHERE cg.group_name LIKE 'Default'
--SELECT *  FROM t_container_group cg WITH(NOLOCK) WHERE cg.group_name LIKE 'Amazon Mars'

--DECLARE  @out_xml			XML
--		, @in_xml			XML
--		, @local_xml		XML 
--		, @in_debug			INT = 1


SET @in_xml		= (SELECT xml_request FROM t_message_log_cartonization WHERE order_number =  N'88914129.01' AND date_inserted = '2025-03-04 08:41:40.620' )
SET @out_xml	= (SELECT xml_response FROM t_message_log_cartonization WHERE order_number =  N'88914129.01' AND date_inserted = '2025-03-04 08:41:40.620')
SET @local_xml = @in_xml

--search 'item_description'
				;WITH dimchk 
				AS
				(
				SELECT DISTINCT uom.uom, uom.height, uom.item_number
						, uom.length
						, uom.width
						, ct.internal_height
						, ct.internal_length
						, ct.internal_width 
						, ct.full_height
						, ct.full_length
						, ct.full_width 
						, tmp.prot_pkg_flag
						, cg.group_name 
						, ISNULL(uom.container_group, '') AS "container_group"
						, ct.container_type 
					FROM #unloaded_items tmp 
					INNER JOIN t_item_uom uom WITH(NOLOCK)
						ON uom.item_number = tmp.item
						AND uom.uom = tmp.uom
					JOIN t_container_group cg WITH(NOLOCK)
						ON cg.wh_id = uom.wh_id
					JOIN t_container_group_detail cd WITH(NOLOCK)
						ON cg.wh_id = cd.wh_id
						AND cg.group_name = cd.group_name
					JOIN t_container ct WITH(NOLOCK)
						ON cd.wh_id = ct.wh_id
						AND cd.container_type = ct.container_type
					WHERE uom.wh_id = 'RE' -- @local_wh_id
						AND ct.container_type IN (SELECT T.C.value('@containerid', 'NVARCHAR(60)') FROM @local_xml.nodes('(/cubeiq/containers/container)') AS T(C))
						--AND cg.group_name = CASE WHEN ISNULL(uom.container_group, '') = '' THEN cg.group_name ELSE  ISNULL(uom.container_group, '') END		--BMV 2025.02.25

				) SELECT dimchk.uom, 
						CASE WHEN(	--position 1
								(	height <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
								AND length <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
								AND width  <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_width,  0 ) ELSE ISNULL(full_width,  0) END
								)																																		
								--position 2																															
							OR (	height <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
								AND length <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_width,  0 ) ELSE ISNULL(full_width,  0) END   
								AND width  <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_length, 0 ) ELSE ISNULL(full_length, 0) END
								)																																		
								--position 3																															
							OR (	height <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_width,  0 ) ELSE ISNULL(full_width,  0) END  
								AND length <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
								AND width  <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_length, 0 ) ELSE ISNULL(full_length, 0) END
								)																																		
								--position 4																															
							OR (	height <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_width,  0 ) ELSE ISNULL(full_width,  0) END  
								AND length <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
								AND width  <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_height, 0 ) ELSE ISNULL(full_height, 0) END
								)																																		
								--position 5																															
							OR (	height <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
								AND length <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_width,  0 ) ELSE ISNULL(full_width,  0) END  
								AND width  <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_height, 0 ) ELSE ISNULL(full_height, 0) END
								)																																		
								--position 6																															
							OR (	height <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_length, 0 ) ELSE ISNULL(full_length, 0) END  
								AND length <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_height, 0 ) ELSE ISNULL(full_height, 0) END  
								AND width  <= CASE WHEN prot_pkg_flag = 'Y' THEN ISNULL(internal_width,  0 ) ELSE ISNULL(full_width,  0) END
								)
						)
						THEN 1 -- leave as fits
						ELSE 0 -- does not fit
						END fits 
						FROM dimchk
					 
					--AND cg.group_name = CASE WHEN ISNULL(dimchk.container_group, '') = '' THEN 'Default' ELSE  ISNULL(dimchk.container_group, '') END		--PCB 2021.12.20
					--AND cg.group_name = CASE WHEN ISNULL(dimchk.container_group, '') = '' THEN cg.group_name ELSE  ISNULL(dimchk.container_group, '') END	
--Prod No Changes 

			IF @in_debug  > 0 
			BEGIN 
						--UPDATE tmp 
						--SET fits = 
						SELECT	DISTINCT
								(CASE WHEN			--position 1
										(	uom.height <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END)  
										AND uom.length <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END)  
										AND uom.width  <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_width,  0 ) ELSE ISNULL(full_width,  0) END)
										)
										--position 2
									OR (	uom.height <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END)  
										AND uom.length <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_width,  0 ) ELSE ISNULL(full_width,  0) END)   
										AND uom.width  <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END)
										)
										--position 3
									OR (	uom.height <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_width,  0 ) ELSE ISNULL(full_width,  0) END)  
										AND uom.length <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END)  
										AND uom.width  <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END)
										)
										--position 4
									OR (	uom.height <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_width,  0 ) ELSE ISNULL(full_width,  0) END)  
										AND uom.length <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END)  
										AND uom.width  <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END)
										)
										--position 5
									OR (	uom.height <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END)  
										AND uom.length <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_width,  0 ) ELSE ISNULL(full_width,  0) END)  
										AND uom.width  <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END)
										)
										--position 6
									OR (	uom.height <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_length, 0 ) ELSE ISNULL(full_length, 0) END)  
										AND uom.length <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_height, 0 ) ELSE ISNULL(full_height, 0) END)  
										AND uom.width  <= (CASE WHEN tmp.prot_pkg_flag = 'Y' THEN ISNULL(ct.internal_width,  0 ) ELSE ISNULL(full_width,  0) END)
										)
								THEN 'Yes' -- 1 leave as fits
								ELSE 'NO'  -- 0 does not fit
								END) containerfits
							, ct.container_type
							, cg.group_name
				FROM #unloaded_items tmp 
				INNER JOIN t_item_uom uom WITH(NOLOCK)
					ON uom.item_number = tmp.item
					AND uom.uom = tmp.uom
				JOIN t_container_group cg WITH(NOLOCK)
					ON cg.wh_id = uom.wh_id
				JOIN t_container_group_detail cd WITH(NOLOCK)
					ON cg.wh_id = cd.wh_id
					AND cg.group_name = cd.group_name
				JOIN t_container ct WITH(NOLOCK)
					ON cd.wh_id = ct.wh_id
					AND cd.container_type = ct.container_type
				WHERE uom.wh_id = 'RE' -- @local_wh_id
					AND ct.container_type IN (SELECT T.C.value('@containerid', 'NVARCHAR(60)') FROM @local_xml.nodes('(/cubeiq/containers/container)') AS T(C))
					--AND cg.group_name = (SELECT CASE WHEN ISNULL(uom.container_group, '') = '' THEN 'Default' ELSE  ISNULL(uom.container_group, '') END)		--PCB 2021.12.20			
					AND cg.group_name = CASE WHEN ISNULL(uom.container_group, '') = '' THEN cg.group_name ELSE  ISNULL(uom.container_group, '') END		--BMV 2025.03.03
				ORDER BY cg.group_name
		END 

SELECT * FROM #unloaded_items

