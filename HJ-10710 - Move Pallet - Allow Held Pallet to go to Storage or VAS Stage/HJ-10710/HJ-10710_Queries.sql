DECLARE @wh NVARCHAR(10) = N'DE'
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


--SELECT * FROM t_location WITH (NOLOCK) WHERE wh_id = 'DE' AND location_id LIKE 'BILLV' AND status  LIKE 'H' 

--SELECT * FROM dbo.t_hu_master WITH (NOLOCK) WHERE wh_id = 'DE' AND status LIKE 'H'

--SELECT * FROM dbo.t_outbound_load_shipments WITH (NOLOCK) WHERE wh_id = 'DE'
--SELECT * FROM dbo.t_outbound_load WITH (NOLOCK) WHERE wh_id = 'DE'


BEGIN TRANSACTION

DECLARE @out_sysshort			NVARCHAR(20)
	,@out_deadlock_flag			INT			
	,@out_location              NVARCHAR(50)
	,@out_partial_loc			INT			
	,@out_short_loc				NVARCHAR(50)

EXEC [dbo].[usp_mvp_validate_location_BMV]   
--Standard Parameters  
	@out_sysshort			= @out_sysshort			OUTPUT  
	,@out_deadlock_flag		= @out_deadlock_flag	OUTPUT  
	,@in_employee_id		= 'BILLV'	
	,@in_device_id			= ''	
	,@in_wh_id				= 'DE'	
	,@in_fork_id			= 'RT01'	
	,@in_tran_type			= '204'	
--Specific Parameters     
	,@in_pallet_id			= '24091702'	
	,@in_putaway_location	= 'STGVAS1'	
	,@in_location           = 'STGVAS1'	
	,@out_location          = @out_location		OUTPUT    
	,@out_partial_loc		= @out_partial_loc	OUTPUT		       
	,@out_short_loc			= @out_short_loc	OUTPUT           
	,@in_debug			= 1


SELECT @out_sysshort
	,@out_deadlock_flag	
	,@out_location      
	,@out_partial_loc	
	,@out_short_loc	


ROLLBACK TRANSACTION 
--COMMIT TRANSACTION 


BEGIN TRANSACTION

DECLARE @out_sysshort			NVARCHAR(20)
	,@out_deadlock_flag			INT			
	,@out_location              NVARCHAR(50)
	,@out_partial_loc			INT			
	,@out_short_loc				NVARCHAR(50)

EXEC [dbo].[usp_mvp_validate_location_lvl_BMV]   
--Standard Parameters  
	@out_sysshort			= @out_sysshort			OUTPUT  
	,@out_deadlock_flag		= @out_deadlock_flag	OUTPUT  
	,@in_employee_id		= 'BILLV'	
	,@in_device_id			= ''	
	,@in_wh_id				= 'DE'	
	,@in_fork_id			= 'RT01'	
	,@in_tran_type			= '204'	
--Specific Parameters     
	,@in_pallet_id			= '24091702'	
	,@in_putaway_location	= 'STGVAS1'	
	,@in_location           = 'STGVAS1'	
	,@out_location          = @out_location		OUTPUT    
	,@out_partial_loc		= @out_partial_loc	OUTPUT		       
	,@out_short_loc			= @out_short_loc	OUTPUT           
	,@in_debug			= 1


SELECT @out_sysshort
	,@out_deadlock_flag	
	,@out_location      
	,@out_partial_loc	
	,@out_short_loc	


ROLLBACK TRANSACTION 
--COMMIT TRANSACTION 