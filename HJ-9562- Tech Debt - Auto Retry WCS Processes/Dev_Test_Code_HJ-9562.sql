/***********************************************************************************************************************        
-- Name: Dev Testing         
-- Database: AAD
-- Stored Procs Called: 
--		[dbo].[usp_wcs_client_outbound_update_re_9001]
--		[dbo].[usp_wcs_client_outbound_update_re_9002]
--		[dbo].[usp_wcs_client_outbound_update_rw_9001]
--		[dbo].[usp_wcs_client_outbound_update_rw_9002]
-- Programmer: Bill Varner 
-- Description:  This tests the stored procs to ensure they are incrementing in NAK code just added by HJ-9562       
-- 
************************************************************************************************************************        
-- Changelog (User / Date / Comments):      
-- 	BMV		7/15/2025	Initial Creation  
************************************************************************************************************************/        

-- Example Code: 
 UPDATE cdq
 SET 
	 cdq.status = 'N'
	,cdq.processing_attempts = 9  
	,cdq.wh_id = 'RE' 
FROM t_wes_carton_destination_queue cdq
WHERE cdq.id = 2225
AND cdq.processing_attempts = 0 
AND cdq.wh_id = 'DE'

-- Verify settings
SELECT * FROM  t_wes_carton_destination_queue WITH (NOLOCK) WHERE id = 2225 

-- Run this twice to test incrementing and error thrown 
  EXEC [dbo].[usp_wcs_client_outbound_update_re_9001] 
		@recordID = '2225', 
		@message = 'NAK '
-- Run this after each of the above to verify incrementing and error thrown
SELECT * FROM  t_wes_carton_destination_queue WITH (NOLOCK) WHERE id = 2225 

--Reset values ON completion of 9001  
UPDATE cdq
SET 
	 cdq.status = 'N'
	,cdq.processing_attempts = 9 
	,cdq.wh_id = 'RE' -- or RW currently 'DE'
FROM t_wes_carton_destination_queue cdq
WHERE cdq.id = 2225
 
-- Execute 2 times to verify increment and error thrown 
  EXEC [dbo].[usp_wcs_client_outbound_update_re_9002]
		@recordID = '2225', 
		@message = 'NAK '

-- Execute after each of the above to verify increment and error thrown 
SELECT * FROM  t_wes_carton_destination_queue WITH (NOLOCK) WHERE id = 2225 

--Reset values on completion of 9002  
UPDATE cdq
SET 
	 cdq.status = 'N'
	,cdq.processing_attempts = 9 
	,cdq.wh_id = 'RW' -- or RW currently 'DE'
FROM t_wes_carton_destination_queue cdq
WHERE cdq.id = 2225

-- Execute 2 times to verify incrementing and error thrown
  EXEC [dbo].[usp_wcs_client_outbound_update_rw_9001]
		@recordID = '2225', 
		@message = 'NAK '

-- Execute after each of the above to verify increment and error thrown
SELECT * FROM  t_wes_carton_destination_queue WITH (NOLOCK) WHERE id = 2225 

UPDATE cdq
SET 
	 cdq.status = 'N'
	,cdq.processing_attempts = 9 
	,cdq.wh_id = 'RW' -- or RW currently 'DE'
FROM t_wes_carton_destination_queue cdq
WHERE cdq.id = 2225

-- Execute 2 times to verify incrementing and error thrown
  EXEC [dbo].[usp_wcs_client_outbound_update_rw_9002]
		@recordID = '2225', 
		@message = 'NAK '

-- Execute after each of the above to verify increment and error thrown
SELECT * FROM  t_wes_carton_destination_queue WITH (NOLOCK) WHERE id = 2225 

-- Reset message to original values 
 UPDATE cdq
 SET 
	 cdq.status = 'N'
	,cdq.processing_attempts = 0 
	,cdq.wh_id = 'DE' 
FROM t_wes_carton_destination_queue cdq
WHERE cdq.id = 2225
