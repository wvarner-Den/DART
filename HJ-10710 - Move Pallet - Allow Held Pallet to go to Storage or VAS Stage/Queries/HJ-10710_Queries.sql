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


BEGIN TRANSACTION

DECLARE @out_sysshort			NVARCHAR(20)
	,@out_deadlock_flag			INT			
	,@out_location              NVARCHAR(50)
	,@out_partial_loc			INT			
	,@out_short_loc				NVARCHAR(50)
	,@employee					NVARCHAR(50) = 'BILLV'

EXEC [dbo].[usp_mvp_validate_location]   
--Standard Parameters  
	@out_sysshort			= @out_sysshort			OUTPUT  
	,@out_deadlock_flag		= @out_deadlock_flag	OUTPUT  
	,@in_employee_id		=  @employee 	
	,@in_device_id			= ''	
	,@in_wh_id				= 'DE'	
	,@in_fork_id			= 'RT01'	
	,@in_tran_type			= '204'	
--Specific Parameters     
	,@in_pallet_id			= '24091702'	
	,@in_putaway_location	= 'DB04A1'	-- DB04A1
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