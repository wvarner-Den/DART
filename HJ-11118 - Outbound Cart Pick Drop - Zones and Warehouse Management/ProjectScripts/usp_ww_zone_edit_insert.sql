USE [AAD]
GO
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_ww_zone_edit_insert](
		  @in_wh_id							NVARCHAR (10) 
		, @in_zone							NVARCHAR (10) 
		, @in_description					NVARCHAR (50) = NULL
		, @in_overflow_zone					NVARCHAR (10) = NULL
		, @in_zone_type						NVARCHAR (20) = NULL
		, @in_picking_drop_loc				NVARCHAR (50) = NULL
		, @in_parent_zone					NVARCHAR (10) = NULL
		, @in_conveyable					INT			  = NULL
		, @in_shipper_drop_loc				NVARCHAR (50) = NULL
		, @in_shipper_drop_hospital_l		NVARCHAR (50) = NULL
		, @in_tote_drop_loc					NVARCHAR (50) = NULL
		, @in_tote_drop_hospital_loc		NVARCHAR (50) = NULL
		, @in_debug							INT = 0 
)
AS 
BEGIN 
SET NOCOUNT ON

/***********************************************************************************************************************        
-- Proc Name: usp_ww_zone_edit_insert        
-- Database: AAD
-- Tables: t_zone
-- Programmer: Bill Varner 
-- Description: Inserts new zones into t_zone via the web        
--
************************************************************************************************************************        
-- Example Code: How to Run it and parameters passed in
-- BEGIN TRAN
-- 	
-- 	EXEC usp_ww_zone_edit_insert(
-- 	  @in_wh_id						= 'DE'
-- 	, @in_zone						= 'HOSP'
-- 	, @in_description				= 'Hospital Location'
-- 	, @in_overflow_zone				= ''
-- 	, @in_zone_type					= 'H'
-- 	, @in_picking_drop_loc			= 'PACKSTG01'
-- 	, @in_parent_zone				= ''
-- 	, @in_conveyable				= '1'
-- 	, @in_shipper_drop_loc			= NULL
-- 	, @in_shipper_drop_hospital_l	= NULL
-- 	, @in_tote_drop_loc				= NULL
-- 	, @in_tote_drop_hospital_loc	= NULL
-- 	, @in_debug						= '1'
-- 
-- ROLLBACK TRAN 
-- 
***********************************************************************************************************************        
-- Changelog (User / Date / Comments):      
--	BMV		20250407	Initial Creation  
***********************************************************************************************************************/

DECLARE 
	  @local_wh_id						NVARCHAR(10) = @in_wh_id						
	, @local_zone						NVARCHAR(10) = @in_zone						
	, @local_description				NVARCHAR(50) = @in_description				
	, @local_overflow_zone				NVARCHAR(10) = @in_overflow_zone				
	, @local_zone_type					NVARCHAR(20) = @in_zone_type					
	, @local_picking_drop_loc			NVARCHAR(50) = @in_picking_drop_loc			
	, @local_parent_zone				NVARCHAR(10) = @in_parent_zone				
	, @local_conveyable					INT 		 = @in_conveyable				
	, @local_shipper_drop_loc			NVARCHAR(50) = @in_shipper_drop_loc			
	, @local_shipper_drop_hospital_loc	NVARCHAR(50) = @in_shipper_drop_hospital_l	
	, @local_tote_drop_loc				NVARCHAR(50) = @in_tote_drop_loc				
	, @local_tote_drop_hospital_loc		NVARCHAR(50) = @in_tote_drop_hospital_loc	
	, @local_debug						INT			 = @in_debug						
	-- End Standard Inputs
	-- Error Vars 
	, @ErrorMessage						NVARCHAR(4000) 	= NULL
    , @ErrorSeverity					INT				= NULL
    , @ErrorState						INT				= NULL	

BEGIN TRY 
	 --If Wh_id blank 
	 IF ISNULL(@local_wh_id, '') = '' 
	 BEGIN 
		IF @local_debug > 0 
			BEGIN
				PRINT 'Warehouse ID Must not be blank'
			END 
		RAISERROR ('Warehouse ID must not be blank', 18, 1)
		GOTO EXITLABEL 
    END 
	-- If the zone is blank
	IF ISNULL(@local_zone, '') = '' 
	 BEGIN 
		IF @local_debug > 0 
			BEGIN
				PRINT 'Zone Must not be blank'
			END 
		RAISERROR ('Zone must not be blank', 18, 1)
		GOTO EXITLABEL 
    END 

	-- If wh_id and zone already exist 
	IF EXISTS (
		 SELECT 1 
		 FROM t_zone z
		 WHERE z.wh_id = @local_wh_id
		 AND z.zone =  @local_zone
	 )
	 BEGIN 
		IF @local_debug > 0 
			BEGIN
				PRINT 'Warehouse and Zone Already Exist. Try an update.'
			END 
		RAISERROR ('Warehouse and Zone Already Exist. Try an update.', 18, 1)
		GOTO EXITLABEL 
    END 
	
	-- Insert after everything is checked 
	INSERT INTO [dbo].[t_zone]
		([wh_id]
		,[zone]
		,[description]
		,[overflow_zone]
		,[zone_type]
		,[picking_drop_loc]
		,[parent_zone]
		,[conveyable]
		,[shipper_drop_loc]
		,[shipper_drop_hospital_loc]
		,[tote_drop_loc]
		,[tote_drop_hospital_loc])
	VALUES
		(  @local_wh_id
		 , @local_zone
		 , @local_description
		 , @local_overflow_zone
		 , @local_zone_type
		 , @local_picking_drop_loc
		 , @local_parent_zone
		 , @local_conveyable
		 , @local_shipper_drop_loc
		 , @local_shipper_drop_hospital_loc
		 , @local_tote_drop_loc
		 , @local_tote_drop_hospital_loc
		)
END TRY

BEGIN CATCH

	--Rollback tran if failed
	IF @@TRANCOUNT > 0
		ROLLBACK TRAN
		
    SELECT 
        @ErrorMessage = ERROR_MESSAGE(),
        @ErrorSeverity = ERROR_SEVERITY(),
        @ErrorState = ERROR_STATE();

    -- Use RAISERROR inside the CATCH block to return error
    -- information about the original error that caused
    -- execution to jump to the CATCH block.
    RAISERROR (@ErrorMessage, -- Message text.
               @ErrorSeverity, -- Severity.
               @ErrorState -- State.
               );
END CATCH

EXITLABEL:

END



