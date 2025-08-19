BEGIN TRAN

	DECLARE @out_sys_shortmsg		NVARCHAR(20),
		@out_deadlock_flag			INT,
		@out_flag_found				INT,
		@out_flag_complete			INT,											
		@out_parent_hu_id			NVARCHAR(22),
		@out_location_id			NVARCHAR(50),
		@out_right_flag				INT,
		@out_assigned_flag			INT,
		@out_customer_name			NVARCHAR(30),
		@out_calculated_cube		NVARCHAR(19) --DECIMAL(16,2)
		

	EXEC [dbo].[usp_ldng_find_pt]
		@in_tran_type				= '',
		@in_wh_id					= 'DE',
		@in_device_id				= 'VT_008',
		@in_employee_id				= 'LILA',
		@in_fork_id					= 'LILA',
		@out_sys_shortmsg			= @out_sys_shortmsg		OUTPUT,
		@out_deadlock_flag			= @out_deadlock_flag	OUTPUT,
		@in_load_id					= '293',
		@out_flag_found				= @out_flag_found		OUTPUT,
		@out_flag_complete			= @out_flag_complete	OUTPUT,											
		@out_parent_hu_id			= @out_parent_hu_id		OUTPUT,
		@out_location_id			= @out_location_id		OUTPUT,
		@out_right_flag				= @out_right_flag		OUTPUT,
		@out_assigned_flag			= @out_assigned_flag	OUTPUT,
		@out_customer_name			= @out_customer_name	OUTPUT,
		@out_calculated_cube		= @out_calculated_cube  OUTPUT,
		@in_debug					= 1 

	SELECT @out_sys_shortmsg		AS out_sys_shortmsg,
		@out_deadlock_flag			AS out_deadlock_flag,
		@out_flag_found				AS out_flag_found,
		@out_flag_complete			AS out_flag_complete,											
		@out_parent_hu_id			AS out_parent_hu_id,
		@out_location_id			AS out_location_id,
		@out_right_flag				AS out_right_flag,
		@out_assigned_flag			AS out_assigned_flag,
		@out_customer_name			AS out_customer_name,
		@out_calculated_cube		AS out_calculated_cube		


ROLLBACK TRAN