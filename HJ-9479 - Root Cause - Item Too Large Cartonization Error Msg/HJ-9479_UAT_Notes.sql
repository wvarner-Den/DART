DECLARE @wh NVARCHAR(10) = N'RE'
    , @item NVARCHAR(30) = N''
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
	, @uniqueid BIGINT = 6378020
	;
/************* Show our Order *************************************************************/
--11329247	RW	83881572.01
--6378020 Unique_ID 

	SELECT * FROM t_message_log_cartonization 
	WHERE order_number = @order

	-- search 'Error in%not loaded'
	-- Error in usp_cartonize_order: Products not loaded
	SELECT * 
	FROM t_order 
	WHERE order_number = @order 

	SELECT * FROM t_message_log_cartonization WITH(NOLOCK)
	WHERE 1= 1 
		AND wh_id = @wh
		AND order_number = @order
		AND unique_id = @uniqueid
	ORDER BY date_processed DESC

/********** Create and Load Temp Tables **************************************************/
BEGIN TRAN

	DECLARE @out_xml XML  --Table Var 
		,	@parcel_flag INT			--PCB 2024.02.12
		,	@nat_package_override	INT --PCB 2024.02.12
		,   @local_wh_id    NVARCHAR(10) = @wh
		,   @local_xml     XML 
		,   @out_message   VARCHAR(100)
		,   @cart_result   VARCHAR(100) = ''

 
	DROP TABLE IF EXISTS #unloaded_items -- Using Temp Table for troubleshooting

 	CREATE TABLE #unloaded_items 
	(		
		item NVARCHAR(60),
		uom NVARCHAR(20),
		prot_pkg_flag NVARCHAR(1),
		fits INT
	)

	
	DROP TABLE IF EXISTS #containers

	CREATE TABLE #containers 
	( 		
		container_type NVARCHAR(60) 
	)


	SELECT @local_xml = xml_request
	FROM t_message_log_cartonization
	WHERE 1=1
	AND order_number = @order
	AND unique_id = @uniqueid

	SELECT @local_xml AS "Request"


	SELECT @out_xml = xml_response
	FROM t_message_log_cartonization
	WHERE 1=1
	AND order_number = @order
	AND unique_id = @uniqueid 
    
	--SELECT @out_xml
	SELECT @out_xml AS "Response"

	-- Insert out reponse into unloaded_items
	INSERT INTO #unloaded_items --@unloaded_items
	SELECT SUBSTRING(CAST(T.C.query('.') AS NVARCHAR(MAX)), CHARINDEX('"', CAST(T.C.query('.') AS NVARCHAR(MAX)))+1, CHARINDEX('|', CAST(T.C.query('.') AS NVARCHAR(MAX)))-22), 	--unloaded item
			SUBSTRING(CAST(T.C.query('.') AS NVARCHAR(MAX)), CHARINDEX('|', CAST(T.C.query('.') AS NVARCHAR(MAX)))+1, 2),
			N'N', 1
	FROM @out_xml.nodes('(/cubeiq/unloadedproducts/unloadedproduct)') AS T(C)							
	WHERE ISNULL(T.C.value('@loadableinownbox', 'nvarchar(10)'),'') <> 'true' 
		
	-- Insert out reponse into containers
	INSERT INTO #containers(container_type) 
	SELECT T.C.value('@containerid', 'NVARCHAR(60)') AS "Containers"
	FROM @local_xml.nodes('(/cubeiq/containers/container)') AS T(C)

	IF @debug > 0
	BEGIN 
		SELECT '' AS "container_group_name", cg.group_name, uom.container_group AS "UOM ContainerGroup", ct.container_type, [full_length],[full_width],[full_height], [ct.internal_length],[ct.internal_width],[ct.internal_height]
		FROM	#unloaded_items	tmp
		INNER JOIN t_item_uom uom WITH (NOLOCK)
			ON uom.item_number = tmp.item
				AND	uom.uom = tmp.uom
		JOIN t_container_group cg WITH (NOLOCK)
			ON cg.wh_id = uom.wh_id
		JOIN t_container_group_detail cd WITH (NOLOCK)
			ON cg.wh_id = cd.wh_id
				AND	cg.group_name = cd.group_name
		JOIN t_container ct WITH (NOLOCK)
			ON cd.wh_id = ct.wh_id
				AND	cd.container_type = ct.container_type
		WHERE	uom.wh_id = @local_wh_id
			AND ct.container_type IN (SELECT container_type FROM #containers)
			AND cg.group_name = CASE WHEN ISNULL(cg.group_name, 'Default') = 'Default' THEN cg.group_name ELSE  ISNULL(uom.container_group, '') END

		SELECT cg.wh_id, cg.group_name, t.container_type, t.description,uom.item_number, tmp.prot_pkg_flag,[length], [width],[height], [full_length],[full_width],[full_height]
			,ISNULL([ct.internal_length],0),ISNULL([ct.internal_width],0),ISNULL([ct.internal_height],0)
		FROM	#unloaded_items	tmp WITH (NOLOCK)
		INNER JOIN t_item_uom uom WITH (NOLOCK)
			ON uom.item_number = tmp.item
				AND	uom.uom = tmp.uom
		JOIN t_container_group cg WITH (NOLOCK)
			ON cg.wh_id = uom.wh_id
		JOIN t_container_group_detail cd WITH (NOLOCK)
			ON cg.wh_id = cd.wh_id
				AND	cg.group_name = cd.group_name
		JOIN t_container t 
			ON t.wh_id = cd.wh_id
		WHERE cg.wh_id LIKE @wh
		AND cg.group_name LIKE 'Amazon Mars'
		AND t.container_type IN (SELECT container_type FROM #containers)
	END 

	--NES25121 25	25	25	24	16	18
	-- Prod  L9.6	W5.3	H4.5
	-- Lrg box 22	14	16
	
	--Reset to regular size 
	UPDATE t_item_uom
	SET length	 =  9.6 -- 25
		, width	 =  5.3 -- 25
		, height =  4.5 -- 25  
	WHERE item_number LIKE 'NES25121' AND uom LIKE 'CS' AND item_uom_id LIKE '89302'

	UPDATE t_item_uom
	SET length	 =  25
		, width	 =  25
		, height =  25  
	WHERE item_number LIKE 'NES25121' AND uom LIKE 'CS' AND item_uom_id LIKE '89302'


	-- SELECT  top 100 * from t_item_uom where item_number like 'NES25121' and uom LIKE 'CS' AND item_uom_id like '89302'

	SELECT container_type FROM #containers
	
	SELECT '' AS "Unloaded Items",  * FROM #unloaded_items

	UPDATE #unloaded_items
		SET fits = 
		(CASE WHEN 
				--position 1
				(		uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_height, 0) ELSE ISNULL(t.full_height, 0) END)
					AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_length, 0) ELSE ISNULL(t.full_length, 0) END)
					AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_width, 0)  ELSE ISNULL(t.full_width,  0) END)
				) 
			--position 2
			OR	(		uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_height, 0) ELSE ISNULL(t.full_height, 0) END)
					AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_width,  0) ELSE ISNULL(t.full_width,  0) END)
					AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_length, 0) ELSE ISNULL(t.full_length, 0) END)
				)
			--position 3
			OR	(		uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_width,  0) ELSE ISNULL(t.full_width,  0) END)
					AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_height, 0) ELSE ISNULL(t.full_height, 0) END)
					AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_length, 0) ELSE ISNULL(t.full_length, 0) END)
				)
			--position 4
			OR	(		uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_width,  0) ELSE ISNULL(t.full_width,  0) END)
					AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_length, 0) ELSE ISNULL(t.full_length, 0) END)
					AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_height, 0) ELSE ISNULL(t.full_height, 0) END)
				)
			--position 5
			OR	(		uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_length, 0) ELSE ISNULL(t.full_length, 0) END)
					AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_width,  0) ELSE ISNULL(t.full_width,  0) END)
					AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_height, 0) ELSE ISNULL(t.full_height, 0) END)
				)	
			--position 6
			OR	(		uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_length, 0) ELSE ISNULL(t.full_length, 0) END)
					AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_height, 0) ELSE ISNULL(t.full_height, 0) END)
					AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(t.ct.internal_width,  0) ELSE ISNULL(t.full_width,  0) END)
				)
		THEN 1 --leave as fits
		ELSE 0 --does not fit
		END)
	FROM	#unloaded_items	tmp WITH (NOLOCK)
	INNER JOIN t_item_uom uom WITH (NOLOCK)
		ON uom.item_number = tmp.item
			AND	uom.uom = tmp.uom
	JOIN t_container_group cg WITH (NOLOCK)
		ON cg.wh_id = uom.wh_id
	JOIN t_container_group_detail cd WITH (NOLOCK)
		ON cg.wh_id = cd.wh_id
			AND	cg.group_name = cd.group_name
	JOIN t_container t 
		ON t.wh_id = cd.wh_id
	WHERE cg.wh_id LIKE @local_wh_id
		--AND cg.group_name LIKE 'Amazon Mars'
		AND t.container_type IN (SELECT T.C.value('@containerid', 'NVARCHAR(60)') AS "Containers"
								 FROM @local_xml.nodes('(/cubeiq/containers/container)') AS T(C))

			-- Does it fit? 
			UPDATE	#unloaded_items
					SET fits = 
					(CASE WHEN 
							--position 1
							(	 uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.ct.internal_height, 0) ELSE ISNULL(ct.full_height, 0) END)
							 AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.ct.internal_length, 0) ELSE ISNULL(ct.full_length, 0) END)
							 AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.ct.internal_width,  0) ELSE ISNULL(ct.full_width,  0) END)
							)
							--position 2
						OR	(	uom.height  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.ct.internal_height, 0) ELSE ISNULL(ct.full_height, 0) END)
							AND uom.length  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.ct.internal_width,  0) ELSE ISNULL(ct.full_width,  0) END)
							AND uom.width   <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.ct.internal_length, 0) ELSE ISNULL(ct.full_length, 0) END)
							)
							--position 3
						OR	(	uom.height  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.ct.internal_width,  0) ELSE ISNULL(ct.full_width,  0) END)
							AND uom.length  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.ct.internal_height, 0) ELSE ISNULL(ct.full_height, 0) END)
							AND uom.width   <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y' THEN ISNULL(ct.ct.internal_length, 0) ELSE ISNULL(ct.full_length, 0) END)
							)
							--position 4
						OR	(	uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y'  THEN ISNULL(ct.ct.internal_width,  0) ELSE ISNULL(ct.full_width,  0) END)
							AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y'  THEN ISNULL(ct.ct.internal_length, 0) ELSE ISNULL(ct.full_length, 0) END)
							AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y'  THEN ISNULL(ct.ct.internal_height, 0) ELSE ISNULL(ct.full_height, 0) END)
							)														    
							--position 5											    
						OR	(	uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y'  THEN ISNULL(ct.ct.internal_length, 0) ELSE ISNULL(ct.full_length, 0) END)
							AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y'  THEN ISNULL(ct.ct.internal_width,  0) ELSE ISNULL(ct.full_width,  0) END)
							AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y'  THEN ISNULL(ct.ct.internal_height, 0) ELSE ISNULL(ct.full_height, 0) END)
							)														    
							--position 6											    
						OR	(	uom.height <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y'  THEN ISNULL(ct.ct.internal_length, 0) ELSE ISNULL(ct.full_length, 0) END)
							AND uom.length <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y'  THEN ISNULL(ct.ct.internal_height, 0) ELSE ISNULL(ct.full_height, 0) END)
							AND uom.width  <= (CASE WHEN 'N'/*tmp.prot_pkg_flag*/ = 'Y'  THEN ISNULL(ct.ct.internal_width,  0) ELSE ISNULL(ct.full_width,  0) END)
							) 
						THEN 1 --leave as fits
						ELSE 0 --does not fit
						END	
					)
					FROM	#unloaded_items	tmp
						INNER JOIN t_item_uom uom WITH (NOLOCK)
							ON uom.item_number = tmp.item
							   AND	uom.uom = tmp.uom
						JOIN t_container_group cg WITH (NOLOCK)
							ON cg.wh_id = uom.wh_id
						JOIN t_container_group_detail cd WITH (NOLOCK)
							ON cg.wh_id = cd.wh_id
							   AND	cg.group_name = cd.group_name
						JOIN t_container ct WITH (NOLOCK)
							ON cd.wh_id = ct.wh_id
							   AND	cd.container_type = ct.container_type
					WHERE	uom.wh_id = @local_wh_id
							AND ct.container_type IN -- (SELECT container_type FROM #containers)
													 (	SELECT T.C.value('@containerid', 'NVARCHAR(60)')
														FROM @local_xml.nodes('(/cubeiq/containers/container)') AS T(C)
													 )
							--AND cg.group_name = CASE WHEN ISNULL(uom.container_group, '') = '' THEN 'Default' ELSE  ISNULL(uom.container_group, '') END		--PCB 2021.12.20
							AND cg.group_name = CASE	WHEN ISNULL(uom.container_group, '') = '' THEN cg.group_name ELSE ISNULL(uom.container_group, '') END;	--BMV 2021.12.20
				
				IF EXISTS ( SELECT 8 FROM #unloaded_items
							WHERE fits = 0
				)
				BEGIN
					if @debug > 0
					SELECT 'Dimensions of ' +  
						STUFF((	
							SELECT DISTINCT (', ' + tmp.item + ' (' + tmp.uom + ')')
							FROM #unloaded_items tmp
							WHERE tmp.fits = 0 
							FOR XML PATH('')
						),1,1,'')   
						+ ' too large to fit into available containers.'

					SELECT @cart_result = 'Dimensions of ' +  
						STUFF((	
							SELECT DISTINCT (', ' + tmp.item + ' (' + tmp.uom + ')')
							FROM #unloaded_items tmp
							WHERE tmp.fits = 0 
							FOR XML PATH('')
						),1,1,'')   
						+ ' too large to fit into available containers.'									   
					SELECT @out_message = @cart_result  

					GOTO EXITLABEL
				END

				--PCB 2021.12.06 Leaving this in, if this error is set after migration of HJ-2735/HJ-4668 then there are more scenarios to cover with user friendly error messages
				SELECT @cart_result = 'Products not loaded'        
				SELECT @out_message = @cart_result   
    
			GOTO EXITLABEL     
EXITLABEL:
SELECT @out_message = @cart_result   
SELECT @out_message "OutMessage"

ROLLBACK TRAN     

