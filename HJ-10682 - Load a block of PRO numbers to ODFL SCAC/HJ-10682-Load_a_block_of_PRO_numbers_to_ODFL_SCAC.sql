--
-- HJ-10682 
-- Beginning Pro 09954856955              
-- Ending Pro 09954857954 
-- 
DECLARE @wh NVARCHAR(10) = N''
	, @item NVARCHAR(30) = N''
	, @uom NVARCHAR(20) = N''
	, @order NVARCHAR(60) = N''
	, @load NVARCHAR(8) = N''
	, @wave NVARCHAR(40) = N''
	, @hu NVARCHAR(44) = N''
	, @location NVARCHAR(100) = N''
	, @zone NVARCHAR(20) = N''
	, @pick_area NVARCHAR(20) = N''
	, @employee NVARCHAR(20) = N''
	, @debug INT = 0

BEGIN TRAN

EXEC [dbo].[usp_ww_carrier_pro_number_lookup]
		@in_wh_id					= 'RW'
	,	@in_carrier_code			= 'ODFL'

SELECT *
FROM t_carrier_pro_number_lookup cl WITH (NOLOCK)
JOIN t_carrier_pro_number_range cr WITH (NOLOCK)
	ON	cr.wh_id = cl.wh_id
	AND cr.unique_id = cl.carrier_pro_number_range_id
WHERE	1=1 --
	AND cl.wh_id = 'RW'
	AND cl.carrier_code = 'ODFL'

UPDATE t_carrier_pro_number_range 
set current_pro_number	= '09954856955'
	, pro_number_start	= '09954856955'
	, pro_number_end	= ' 09954857954'
where unique_id = 4

SELECT *
FROM t_carrier_pro_number_lookup cl WITH (NOLOCK)
JOIN t_carrier_pro_number_range cr WITH (NOLOCK)
	ON	cr.wh_id = cl.wh_id
	AND cr.unique_id = cl.carrier_pro_number_range_id
WHERE	cl.wh_id = 'RW'
	AND cl.carrier_code = 'ODFL'

--validate the report will no longer be red
EXEC [dbo].[usp_ww_carrier_pro_number_lookup]
		@in_wh_id					= 'RW'
	,	@in_carrier_code			= 'ODFL'

--SELECT * FROM t_carrier_pro_number_range WITH(NOLOCK)

--search 't_carrier_pro_number_range'
	--no where for users to maintain table
	--HJ-6622 Brett uploaded a range before
	

--search 'pro number'
	--usp_generate_bol
	--usp_job_pro_number_email
	--usp_job_release_wave
	--usp_job_release_wave_PCB
	--usp_job_send_cust_asn
	--usp_ldng_pro_required
	--usp_ldng_val_pro
	--usp_ppsl_get_pro_number
	--usp_ppsl_verify_pro_number
	--usp_pro_number_calculation
	--usp_vistar_print_bol_xml
	--usp_ww_carrier_pro_number_lookup
	--usp_ww_load_mgmt_edit_print_bol
	--usp_ww_load_mgmt_obl
	--usp_ww_load_mgmt_ship_load_ship
	--vistar_print_bol
	--vistar_print_bol_bcd
	--vistar_print_ppsl_label
	--vistar_print_ppsl_label_bcd
	--vistar_print_ppsl_label_shipped

--COMMIT TRAN

ROLLBACK TRAN