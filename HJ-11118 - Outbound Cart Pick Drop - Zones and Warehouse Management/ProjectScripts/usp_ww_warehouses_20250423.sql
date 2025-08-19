USE AAD
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*********************************************************************************
	2025.04.23	BMV	Created
	Report page for warehouses
*********************************************************************************
Example Call:

	EXEC [usp_ww_warehouses]
		 @in_wh_id			= 'DE'
		,@in_state			= 'CO'
		,@in_zip			= '80229'

	EXEC [usp_ww_warehouses]
		 @in_wh_id			= 'DE'
		,@in_zip			= '80229'

	EXEC [usp_ww_warehouses]
		 @in_wh_id			= 'DE'

**********************************************************************************	
Changelog (User / Date / Comments):
**********************************************************************************
	BMV	- 2025.04.23 - Created (HJ-11118)
**********************************************************************************/
CREATE OR ALTER PROCEDURE [dbo].[usp_ww_warehouses]
		@in_wh_id			NVARCHAR(10)
	,	@in_state			NVARCHAR(3) = '%'
	,	@in_zip				NVARCHAR(12) = '%'
AS


BEGIN
	BEGIN TRY 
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
			WHERE wh_id like @in_wh_id
				AND ISNULL(state,'%') LIKE @in_state
				AND ISNULL(zip,'%') like @in_zip
			ORDER BY wh_id
	
	END TRY

	BEGIN CATCH

		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT 
			@ErrorMessage	= ERROR_MESSAGE(),
			@ErrorSeverity	= ERROR_SEVERITY(),
			@ErrorState		= ERROR_STATE();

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

