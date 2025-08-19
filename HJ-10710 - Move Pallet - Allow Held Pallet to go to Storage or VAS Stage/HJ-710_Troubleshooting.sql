DECLARE @wh NVARCHAR(10) = N''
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


BEGIN TRANSACTION
       DECLARE   
        @error_num			INT,  
        @error_msg			NVARCHAR(MAX),  
        @temp_location		NVARCHAR(50),
		@loc_count			INT
	,	@temp_loc			NVARCHAR(50)
	,	@short_loc_id		NVARCHAR(50)
	--location validation values			--JEB 2020.10.05
	,	@loc_type			NVARCHAR(1)
	,	@dynamic_loc		INT
	,	@item_hu_indicator	NVARCHAR(1)		--LVC 20201028
	--PCB 2024.07.30 parameter sniffing
	,	@local_employee_id				NVARCHAR(30)	= @in_employee_id		
	,	@local_device_id				NVARCHAR(30)	= @in_device_id		
	,	@local_wh_id					NVARCHAR(30)	= @in_wh_id			
	,	@local_fork_id					NVARCHAR(50)	= @in_fork_id			
	,	@local_tran_type				NVARCHAR(3)     = @in_tran_type		 
    ,	@local_pallet_id				NVARCHAR(22)    = @in_pallet_id		 
    ,	@local_putaway_location			NVARCHAR(50)	= @in_putaway_location
	,	@local_location					NVARCHAR(50)	= @in_location        

SELECT top 100 * 
FROM t_location loc 
JOIN (	SELECT DISTINCT type
	FROM dbo.t_location loc WITH (NOLOCK)
)foo 
ON loc.type = foo.type
WHERE loc.type = 'S' 

wh_id = N'DE'
@local_pallet_id = N''
@loc_type


	--JEB 2021.01.05
	--VERIFY NOT MOVING VAS TO NON-STAGING LOC
	IF @loc_type NOT IN ('S')
	AND EXISTS(
		SELECT 1
		FROM t_hu_master WITH (NOLOCK)
		WHERE wh_id = @local_wh_id
		  AND hu_id = @local_pallet_id
		  AND (	ISNULL(disposition,'') = 'VAS'
				OR ISNULL(vas_pending_flag,0) = 1
			)


SELECT hum.disposition, location_id, * 
FROM dbo.t_hu_master hum WITH (NOLOCK) 
WHERE 1=1 
AND hum.status LIKE 'A' 
AND hum.disposition LIKE 'VAS'
AND type IN ('RC','IV')

		--VALIDATE LOCATION
		SELECT * --@temp_loc = tl.location_id   
		FROM t_location tl WITH (NOLOCK)
		WHERE tl.type IN ('S', 'M', 'I', 'P', 'K')		--JEB 2020.10.05 - P added		--BCD 2020.10.19 - K added 
		  --AND tl.item_hu_indicator IN ('P','H')		--JEB 2020.10.05 - Pick locations allowed  
			AND tl.wh_id = 'RE' -- @local_wh_id   
			AND tl.type <> 'F'  
			AND location_id = @out_location

SELECT TOP (100) * FROM  dbo.t_vas_activity WITH (NOLOCK)
SELECT TOP (100) * FROM [dbo].[t_whse] WITH (NOLOCK)


-- ALL EMPTY SELECT TOP (100) * FROM [dbo].[t_vas_audit_log] WITH (NOLOCK)
-- ALL EMPTY SELECT TOP (100) * FROM [dbo].[t_vas_location_type]
-- ALL EMPTY SELECT TOP (100) * FROM [dbo].[t_vas_location_type_loca]

SELECT DISTINCT HUM.disposition FROM dbo.t_hu_master HUM WITH (NOLOCK)


ROLLBACK TRANSACTION 
--COMMIT TRANSACTION 