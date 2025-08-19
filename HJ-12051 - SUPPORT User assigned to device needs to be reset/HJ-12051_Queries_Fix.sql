BEGIN TRAN
	
	SELECT device,  *
	FROM t_employee WITH (NOLOCK)
	WHERE id = 'VPJFORTE'

	SELECT employee_id, device_id, *
	FROM t_device WITH (NOLOCK)
	WHERE device_id = 'VPH030'
	
	SELECT *
	FROM t_pick_detail WITH (NOLOCK)
	WHERE user_assigned = 'VPJFORTE'

	UPDATE t_employee 
	SET device = NULL	
	WHERE id = 'VPJFORTE'

	UPDATE t_device 
	SET   employee_id = NULL 
	WHERE device_id = 'VPH030'

	SELECT device,  *
	FROM t_employee WITH (NOLOCK)
	WHERE id = 'VPJFORTE'

	SELECT employee_id, device_id, *
	FROM t_device WITH (NOLOCK)
	WHERE device_id = 'VPH030'
	

-- ROLLBACK TRAN
COMMIT TRAN