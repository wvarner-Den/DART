
DECLARE @wh_id NVARCHAR(10) = N'DE'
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
    , @employee NVARCHAR(20) = N'HQBVARNE'
    , @debug INT = 0

BEGIN TRAN

SELECT loc.subtype, *
FROM t_location loc WITH (NOLOCK)
WHERE   loc.wh_id = @wh_id
    AND (
        loc.[type] = 'C'
    OR (loc.[type] = 'S' AND loc.subtype = 'C')
    )

EXEC [usp_ww_zones]
		@in_wh_id			= 'RE'
	,	@in_zone			= 'ALL'
	,	@in_user_id			= 'VTRBILL'

SELECT * FROM t_whse wh WITH (NOLOCK) WHERE wh_id LIKE 'DE'

SELECT 
    wh_id,
    code,
    name,
    addr1,
    addr2,
    addr3,
    city,
    state,
    zip,
    phone,
    fax,
    country_code,
    country_name,
    http_address,
    conveyor_count
FROM t_whse WITH (NOLOCK)
WHERE wh_id like N'DE'
    AND ISNULL(state,'%') like N'CO'
    AND ISNULL(zip,'%') like N'80229'
ORDER BY wh_id


--Page 80 inline SQL 
--~~SQLServer~~
--EXEC [usp_ww_zones]
--		@in_wh_id			= '~wh_id~'
--	,	@in_zone			= '~zone~'
--	,	@in_user_id			= '~WW_USERNAME~'

----TAKE this out
--~~Oracle~~
--SELECT wh_id, 
--       zone, 
--       description, 
--       dbo.usf_get_locale_text('Locations', 'constant', '~WW_USERLCID~', 'constant') as loc
--FROM t_zone
--WHERE wh_id like '~wh_id~'
--AND zone like '~zone~'
--ORDER BY wh_id, zone
----
---- ADD SELECT UPDATE and INSERT like 1509
----

----Page 1031 inline SQL
--WHERE zone = N'~Zone~'
--  AND wh_id = N'~WH_ID~'

---- Page 1472 inline SQL 
--WHERE zone = N'~Zone~'
--  AND wh_id = N'~WH_ID~'

---- 1075 Inline SQL 
--~~SQLServer~~
--SELECT 
--    wh_id,
--    code,
--    name,
--    addr1,
--    addr2,
--    addr3,
--    city,
--    state,
--    zip,
--    phone,
--    fax,
--    country_code,
--    country_name,
--    http_address
--FROM t_whse WITH (NOLOCK)
--WHERE wh_id like N'~wh_id~'
--    AND ISNULL(state,'%') like N'~state~'
--    AND ISNULL(zip,'%') like N'~zip~'
--ORDER BY wh_id

--~~Oracle~~
--SELECT 
--    wh_id,
--    code,
--    name,
--    addr1,
--    addr2,
--    addr3,
--    city,
--    state,
--    zip,
--    phone,
--    fax,
--    country_code,
--    country_name,
--    http_address
--FROM t_whse
--WHERE wh_id like '~wh_id~'
--    AND NVL(state,'%') like '~state~'
--    AND NVL(zip,'%') like '~zip~'
--ORDER BY wh_id


---- 1076 Inline SQL 
--WHERE wh_id = N'~WH_ID~'


-- Commit TRAN
ROLLBACK TRAN