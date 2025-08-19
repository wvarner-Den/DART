
DECLARE @wh NVARCHAR(10) = N'RE'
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

--BEGIN TRAN

--Insert SQL queries here for Testing
	DECLARE   
        @error_num					INT
    ,	@error_msg					NVARCHAR(MAX) 
    ,	@temp_location				NVARCHAR(MAX)
	,	@loc_count					INT
	,	@temp_loc					NVARCHAR(50)
	--location validation values			--JEB 2020.10.05
	,	@loc_type					NVARCHAR(1)
	,	@loc_subtype				NVARCHAR(10)	-- BMV - 2025.04.21
	,	@dynamic_loc				INT
	,	@item_hu_indicator			NVARCHAR(1)		--LVC 20201028
	,	@pallet_status				NCHAR(1) = ''   -- BMV - 2025.04.21 
	,	@local_putaway_location		NVARCHAR(50)
	,	@out_sysshort				NVARCHAR(20)
	,	@out_location				NVARCHAR(50)

	--SELECT DISTINCT status FROM dbo.t_hu_master WITH (NOLOCK)

	--	-- BMV - 2024.04.21 Setting various vars that will used throughout (HJ-10710)
	--SELECT DISTINCT hum.status   -- @pallet_status	
	--	,  loc.type 	-- @loc_type
	--	,  ISNULL(loc.subtype,'') AS subtype  -- @loc_subtype		
	--	--,  hum.hu_id
	--FROM t_hu_master hum WITH (NOLOCK)
	--JOIN dbo.t_location loc WITH (NOLOCK)
	--	ON loc.location_id = hum.location_id 
	--	AND loc.wh_id = hum.wh_id
	--WHERE 1 = 1 
	--	--AND  hum.wh_id = 'RE' --@wh 
	--	AND loc.type IN ('M','I','S' ) 
	--	ORDER BY loc.type -- NOT MIS = hum.status = A multiple subtypes 
		--AND loc.type = 'A'
		--AND hum.status = 'H'
		--AND  hum.parent_hu_id = @local_pallet_id
		--AND loc.location_id = @local_location 




	SET  @pallet_status = N'H'
	SET  @loc_type		= N'S'
	SET  @loc_subtype	= N''

	IF @pallet_status = N'H'								    -- Pallet Held
	BEGIN
		IF @loc_type NOT IN (N'I', N'M', N'S') 					-- Location not staging, single or mixed storage		
			BEGIN 
				SELECT @out_sysshort = 'INVALID LOCATION 1' 
				SET @out_location = @local_putaway_location  
				GOTO EXITLABEL  
			END
		--
		ELSE IF @loc_type = N'S' AND ISNULL(@loc_subtype,'') <> N'V'		-- Location not staging VAS
			BEGIN 
				SELECT @out_sysshort = 'INVALID LOCATION 2' 
				SET @out_location = @local_putaway_location  
				GOTO EXITLABEL  
			END
		--ELSE IF @loc_type = N'S' AND  ISNULL(@loc_subtype,'') = N'V'		-- This is good get me outta here 
		--	BEGIN 
 	--			GOTO VALIDLOC  
		--	END
		--ELSE IF @loc_type IN (N'I', N'M') 					-- This is good 		
		--	BEGIN 
 	--			GOTO VALIDLOC  
		--	END
		--ELSE
		--	BEGIN 
		--			SELECT @out_sysshort = 'PALLET IS HELD'      -- None of our special cases apply but palloet is still held 
		--			SET @out_location = @local_putaway_location  
		--			GOTO EXITLABEL 
		--	END 
	END

VALIDLOC:
PRINT 'VALID DO SOMETHING'

PRINT 'STARTING HERE'

EXITLABEL: 
	PRINT 'Let me outta here ' + @out_sysshort

--dbcc checkdb 

-- Commit TRAN
-- ROLLBACK TRAN