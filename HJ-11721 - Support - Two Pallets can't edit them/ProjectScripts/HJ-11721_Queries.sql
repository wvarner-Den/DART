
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

BEGIN TRAN
    -- SELECT * FROM dbo.t_hu_master WITH (NOLOCK) WHERE hu_id = '10797994' 
    -- control number 84436052.00
    -- Get PO Number 
    -- SELECT * FROM dbo.t_receipt WITH (NOLOCK) WHERE hu_id = '10797994' 
    -- PO Number 84436052.00

    -- GET the stored_item info  
    -- SELECT TOP 100 * FROM dbo.t_stored_item WITH (NOLOCK) WHERE  hu_id = '10797994' 
    -- sto_id 113870736
	-- SELECT *	FROM t_stored_item WITH (NOLOCK) WHERE item_number = 'GOO49614'	AND wh_id = 'TX' AND location_id = 'DM43C8'

	UPDATE t_stored_item
	SET [type] = 0
	WHERE sto_id = 113870736

    -- UPDATE hu master type to IV  
    UPDATE hum
    SET type = 'IV' -- Previously SO
    FROM dbo.t_hu_master hum  WITH (NOLOCK)
    WHERE wh_id = 'TX' 
    AND hu_id = '10797994'

	-- Verify stored item type is set to 0  
	SELECT type, *
	FROM t_stored_item WITH (NOLOCK)
	WHERE item_number = 'GOO49614'
		AND wh_id = 'TX'
		AND location_id = 'DM43C8'

    -- Verify type is set toIV 
    SELECT type, * 
    FROM dbo.t_hu_master hum  WITH (NOLOCK)
    WHERE wh_id = 'TX' 
    AND hu_id = '10797994'

-- COMMIT TRAN 
ROLLBACK TRAN


-- Next LPN
BEGIN TRAN

    -- SELECT * FROM dbo.t_hu_master WITH (NOLOCK) WHERE hu_id = '11108030' 
    -- control number 84597663.00

    -- SELECT * FROM dbo.t_receipt WITH (NOLOCK) WHERE hu_id = '11108030' 
    -- PO NUMBER 84597663.00
    -- SELECT * FROM dbo.t_stored_item WITH (NOLOCK) WHERE  hu_id = '11108030'
    
    -- SELECT type, *	FROM t_stored_item WITH (NOLOCK) WHERE item_number = 'DIX50284'	AND wh_id = 'TX' AND location_id = 'DN79C8'
    -- sto_id = 116180838

	UPDATE t_stored_item
	SET [type] = 0
	WHERE sto_id = 116180838


    UPDATE hum
    SET type = 'IV' -- Previously SO
    FROM dbo.t_hu_master hum  WITH (NOLOCK)
    WHERE wh_id = 'TX' 
    AND hu_id = '11108030' 

    SELECT type, * 
    FROM dbo.t_hu_master hum  WITH (NOLOCK)
    WHERE wh_id = 'TX' 
    AND hu_id = '11108030'

    SELECT type, *	FROM t_stored_item WITH (NOLOCK) WHERE item_number = 'DIX50284'	AND wh_id = 'TX' AND location_id = 'DN79C8'

-- COMMIT TRAN 
ROLLBACK TRAN 
