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
		@out_calculated_cube		DECIMAL(15,2)

	EXEC [dbo].[usp_ldng_find_pt]
		@in_tran_type				= '',
		@in_wh_id					= 'DE',
		@in_device_id				= 'VT_008',
		@in_employee_id				= 'LILA',
		@in_fork_id					= 'LILA',
		@out_sys_shortmsg			= @out_sys_shortmsg		OUTPUT,
		@out_deadlock_flag			= @out_deadlock_flag	OUTPUT,
		@in_load_id					= '',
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

SELECT pkd.pick_location, hum.parent_hu_id, pkd.container_id, * 
FROM t_hu_master hum WITH (NOLOCK) 
INNER JOIN t_pick_detail pkd WITH(NOLOCK)
	ON pkd.wh_id = hum.wh_id
	AND pkd.container_id = hum.hu_id
LEFT JOIN t_container con WITH(NOLOCK)		--in case of an overpack
	ON pkd.wh_id = con.wh_id
	AND pkd.container_type = con.container_type
INNER JOIN t_item_uom uom WITH(NOLOCK)
	ON uom.wh_id = pkd.wh_id
	AND uom.item_number = pkd.item_number
	AND uom.uom = pkd.uom
INNER JOIN t_order orm WITH(NOLOCK)
	ON orm.wh_id = pkd.wh_id
	AND orm.order_number = pkd.order_number
INNER JOIN t_customer cus WITH(NOLOCK)
	ON cus.customer_code = orm.customer_code
WHERE 1 =1 
--AND wh_id = 'RE'
AND pkd.pick_location = 'DD02A1'
AND orm.order_number = '88914392.01'
-- AND parent_hu_id = '43676193'
--AND ORDER

search 'load_id'

DECLARE @out_calculated_cube		DECIMAL(15,2)

		;WITH ItemizedCubes
		AS (
			SELECT hum.wh_id, hum.[parent_hu_id],  pkd.container_id
				, con.container_type, con.full_length, con.full_width, con.full_height
				, pkd.planned_quantity, uom.conversion_factor,  uom.length, uom.width, uom.height
				, CAST(MAX((con.full_length/12) * (con.full_width/12) * (con.full_height/12)) AS DECIMAL(15,6)) AS "SingleCube"
				, CAST(SUM((pkd.planned_quantity / uom.conversion_factor) * ((uom.length/12) * (uom.width/12) * (uom.height/12))) AS DECIMAL(15,6)) AS "IndItems"

				, CASE WHEN MAX(con.container_type) IS NOT NULL THEN CAST(MAX((con.full_length/12) * (con.full_width/12) * (con.full_height/12)) AS DECIMAL(15,6))--GET A SINGLE CUBE FOR THE CONTAINER
						ELSE CAST(SUM((pkd.planned_quantity / uom.conversion_factor) * ((uom.length/12) * (uom.width/12) * (uom.height/12))) AS DECIMAL(15,6))--GET THE INDIVIDUAL ITEMS
					END AS ItemsCubed 
			FROM t_hu_master hum WITH (NOLOCK) 
			INNER JOIN t_pick_detail pkd WITH(NOLOCK)
				ON pkd.wh_id = hum.wh_id
				AND pkd.container_id = hum.hu_id
			LEFT JOIN t_container con WITH(NOLOCK)		--in case of an overpack
				ON pkd.wh_id = con.wh_id
				AND pkd.container_type = con.container_type
			INNER JOIN t_item_uom uom WITH(NOLOCK)
				ON uom.wh_id = pkd.wh_id
				AND uom.item_number = pkd.item_number
				AND uom.uom = pkd.uom
			INNER JOIN t_order orm WITH(NOLOCK)
				ON orm.wh_id = pkd.wh_id
				AND orm.order_number = pkd.order_number
			INNER JOIN t_customer cus WITH(NOLOCK)
				ON cus.customer_code = orm.customer_code
			WHERE hum.wh_id = 'DE' --@in_wh_id
				AND hum.parent_hu_id = 'LDCUBE01' --@out_parent_hu_id	
			GROUP BY hum.wh_id, hum.[parent_hu_id], cus.consolidated_customer_number, pkd.container_id, pkd.order_number,con.container_type, con.full_length, con.full_width, con.full_height , pkd.planned_quantity, uom.conversion_factor,  uom.length, uom.width, uom.height
		
		)
		SELECT CAST(SUM(ItemsCubed) AS DECIMAL(15,2) )AS "OUTCalc" FROM ItemizedCubes

