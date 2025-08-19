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
-- END Standard Inputs 
	, @humStatus				NCHAR(1)	 = ''
	, @out_sysshort				NVARCHAR(20) = NULL
	, @out_location				NVARCHAR(50) = ''
	, @local_putaway_location	NVARCHAR(50) = ''
	, @in_putaway_location		NVARCHAR(50) = 'STGVAS1' -- '3219A3' --  '3817A5'--'DI14A4' -- DI27C6'
	, @local_location			NVARCHAR(50) = ''
	, @local_wh_id				NVARCHAR(30) = @wh
	, @local_pallet_id			NVARCHAR(22) = '24091702' --, '10183954'  -- '10183955' -- '15102426'--'15733279'



  IF @in_debug > 0 
  BEGIN
	SELECT 
		hum.parent_hu_id, 
		hum.location_id,
		hum.[type],
		hum.subtype,
		loc.subtype
	FROM t_location loc
	INNER JOIN t_hu_master hum
		ON hum.location_id  = loc.location_id
		AND hum.wh_id = loc.wh_id
	WHERE loc.type <> 'F'
		AND loc.wh_id = 'DE' --@in_wh_id
		AND hum.type IN ( 'IV','SO','LO')
		-- AND hum.status = ('A') -- BMV 20250421
		AND hum.status IN ('A', 'H')
		AND hum.parent_hu_id = '24091702' --@in_pallet 


		SELECT 1
		FROM t_stored_item sto WITH (NOLOCK)
		INNER JOIN t_hu_master hum WITH (NOLOCK)
			ON  hum.wh_id = sto.wh_id
			AND hum.hu_id = sto.hu_id
		WHERE hum.wh_id = 'RE' --@in_wh_id
			AND hum.parent_hu_id = '24091702' -- @in_pallet
			AND hum.status = 'A'
			AND (
				sto.type = -1
				OR
				sto.status = 'U'
			)




--SELECT * 
--FROM dbo.t_hu_master hum WITH (NOLOCK) 
--WHERE 
--hum.hu_id 
--IN(	 '15102426'
--	,'15733279'
--	,'15733732'
--)

--SELECT * 
--FROM dbo.t_hu_master hum WITH (NOLOCK) 
--WHERE 
--hum.hu_id 
--IN(	 '14575079'
--	,'14708834'
--	,'14709722'
--)
	--SELECT 
	--	  hum.status
	--	, loc.subtype
	--	, loc.type 
	--FROM t_hu_master hum WITH (NOLOCK)
	--JOIN dbo.t_location loc WITH (NOLOCK)
	--	ON loc.location_id = hum.location_id 
	--	AND loc.wh_id = hum.wh_id
	--WHERE 1= 1 
	--	AND  hum.wh_id = 'DE' -- @local_wh_id
	--	AND  hum.parent_hu_id = '24091702' --@local_pallet_id
	--	AND loc.location_id = 'STGVAS1'  --@local_location 

--SELECT * 
--	FROM t_hu_master hum WITH (NOLOCK)
--	JOIN dbo.t_location loc WITH (NOLOCK)
--		ON loc.location_id = hum.location_id 
--		AND loc.wh_id = hum.wh_id
--WHERE loc.subtype = 'V'
--ORDER BY hum.fifo_date DESC

-- Pallets on Hold
-- 
-- 15102426 DI14A4 H,'', M
-- 15733279 DI27C6 H, H, M
-- 15733732 DH23C7 H, F, M
-- 24091702 STGVAS1  H, V, S 

-- Pallets not on Hold
-- 
-- 14575079   DH18C7  A, F, M          
-- 14708834	  DG34A7  A, F, M      
-- 14709722	  DI13A6  A, H, M     

-- ON PROD WH_id RE
--10489770  3818A2  H	V	S


BEGIN TRAN 
	SET @local_putaway_location	=	@in_putaway_location
	SET @local_location			=	@local_putaway_location	

	SET @humStatus =   (SELECT hum.status  
						FROM dbo.t_hu_master hum WITH (NOLOCK)
						WHERE hum.wh_id = @local_wh_id
						AND  hum.[hu_id] = @local_pallet_id 
						)
	IF @humStatus = 'H'
	BEGIN 
		IF (				
			SELECT COUNT(*) AS "CountOf"  --hum.type, hum.status,loc.type, loc.subtype, *
			FROM t_hu_master hum WITH (NOLOCK)
			JOIN dbo.t_location loc WITH (NOLOCK)
				ON loc.location_id = hum.location_id 
				AND loc.wh_id = hum.wh_id
			WHERE hum.status LIKE 'H'			-- Held
				AND  hum.wh_id = @local_wh_id
				AND  hum.parent_hu_id = @local_pallet_id
				AND ((loc.subtype LIKE 'V' 
					AND loc.type LIKE 'S')  
					OR (loc.type IN ('M','I')
					))
				AND loc.location_id = @local_location 
			) = 0 
		BEGIN
			SELECT @out_sysshort = 'INVALID LOCATION 5' 
			SET @out_location = @local_putaway_location  
			--GOTO EXITLABEL  
		END
	END
ROLLBACK TRAN


--Pick from here 
SELECT hum.status, loc.type, loc.subtype, * -- DISTINCT status, wh_id 
FROM dbo.t_hu_master hum WITH (NOLOCK) 
JOIN dbo.t_location loc WITH (NOLOCK)
	ON loc.location_id = hum.location_id 
	AND loc.wh_id = hum.wh_id
WHERE hum.status LIKE 'H'			-- Held
	AND  hum.wh_id = 'RE' -- @local_wh_id
--  AND loc.type IN ('M') -- I and S but no M 





--SELECT loc.type, loc.subtype, * 
--FROM dbo.t_location loc WITH (NOLOCK)
--WHERE 1=1 
--	AND loc.location_id = 'STGVAS1'
--	AND loc.wh_id = 'DE'
--	AND ((loc.subtype LIKE 'V' AND loc.type LIKE 'S')  
--		OR (loc.type IN ('M','I')
--		))



--SELECT loc.location_id, *
--FROM t_hu_master hum WITH (NOLOCK)
--JOIN dbo.t_location loc WITH (NOLOCK)
--	ON loc.location_id = hum.location_id 
--		AND loc.wh_id = hum.wh_id
--WHERE  hum.wh_id = 'DE' --@local_wh_id
--	AND hum.status = 'H'
--	AND  hum.hu_id = '24091702' --'15733279'  --  @local_pallet_id
--	AND (loc.type IN ('M','I')) 
--		OR (loc.type LIKE 'S' AND loc.subtype LIKE 'V')
--	AND loc.location_id = 'STGVAS1' -- 'DI27C6' @loc.location_id


SELECT TOP 100 * FROM dbo.t_order WITH (NOLOCK) WHERE wh_id LIKE 'RE'

SELECT TOP 100 * FROM [dbo].[t_order_manifest] WITH (NOLOCK)
SELECT TOP 100 * FROM dbo.t_order_detail WITH (NOLOCK)
SELECT TOP 100 * FROM dbo.t_outbound_load WITH (NOLOCK) WHERE wh_id LIKE 'DE'
SELECT TOP 100 * FROM dbo.t_location WITH (NOLOCK) WHERE wh_id LIKE 'DE' AND wnl.location_id LIKE 'DI14A4'

BEGIN TRANSACTION
/*
*/
BEGIN TRAN
	DECLARE @out_sysshort               NVARCHAR(20),
        @out_deadlock_flag              INT,
		@out_pallet_id                  NVARCHAR(22),
        @out_item_number                NVARCHAR(30),
        @out_item_description			NVARCHAR(60),
        @out_pallet_quantity			NVARCHAR(20),
        @out_location_id                NVARCHAR(30)

	EXEC [dbo].[usp_mvp_validate_pallet]
		@out_sysshort                   = @out_sysshort		    OUTPUT,
        @out_deadlock_flag              = @out_deadlock_flag	OUTPUT,
        @in_employee_id                 = 'BILLV',
        @in_device_id                   = 'VT_008',
        @in_wh_id                       = '01',
        @in_fork_id                     = 'BILLV',
        @in_tran_type                   = '203',
--Specific Parameters
        @in_pallet                      = 'LVC102919001',
        @out_pallet_id                  = @out_pallet_id OUTPUT,
        @out_item_number                = @out_item_number OUTPUT,
        @out_item_description			= @out_item_description OUTPUT,
        @out_pallet_quantity			= @out_pallet_quantity OUTPUT,
        @out_location_id                = @out_location_id OUTPUT,
		@in_debug = 1

	SELECT @out_sysshort,
        @out_deadlock_flag,
		@out_pallet_id,
        @out_item_number,
        @out_item_description,
        @out_pallet_quantity,
        @out_location_id
ROLLBACK TRAN

SELECT * 
FROM t_location WHERE wh_id = 'DE'
AND location_id = 'BILLV'


/*
*/

DECLARE @out_sysshort			NVARCHAR(20)
	,@out_deadlock_flag			INT			
	,@out_location              NVARCHAR(50)
	,@out_partial_loc			INT			
	,@out_short_loc				NVARCHAR(50)
BEGIN TRANSACTION

EXEC [dbo].[usp_mvp_validate_location]   
--Standard Parameters  
	@out_sysshort			= @out_sysshort			OUTPUT  
	,@out_deadlock_flag		= @out_deadlock_flag	OUTPUT  
	,@in_employee_id		= 'PAULB'	
	,@in_device_id			= ''	
	,@in_wh_id				= 'DE'	
	,@in_fork_id			= 'RT01'	
	,@in_tran_type			= '204'	
--Specific Parameters     
	,@in_pallet_id			= 'OVG100620001'	
	,@in_putaway_location	= 'DB04A1'	
	,@in_location           = 'DB04A1'	
	,@out_location          = @out_location		OUTPUT    
	,@out_partial_loc		= @out_partial_loc	OUTPUT		       
	,@out_short_loc			= @out_short_loc	OUTPUT           
	,@in_debug				= 1


SELECT @out_sysshort
	,@out_deadlock_flag	
	,@out_location      
	,@out_partial_loc	
	,@out_short_loc	


ROLLBACK TRANSACTION 
--COMMIT TRANSACTION 