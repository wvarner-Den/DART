USE [AAD]
GO
/****** Object:  StoredProcedure [dbo].[usp_update_location_in_out]    Script Date: 4/21/2025 5:43:52 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




ALTER PROCEDURE [dbo].[usp_update_location_in_out]
	@in_wh_id			NVARCHAR(10),
	@out_sys_shortmsg	NVARCHAR(20)	OUTPUT,
	@out_deadlock_flag	INT				OUTPUT,
	/*END OF COMMON INPUTS*/
	@in_source_location	NVARCHAR(50)	= NULL,
	@in_dest_location	NVARCHAR(50)	= NULL,
	@in_debug			INT = 0

/****************************************************************************************************************************************************************************************  
TAT 20190801 Created  
  
 Updates fields specific to t_location that are changed upon inventory movement
  
*****************************************************************************************************************************************************************************************  
Changelog (User / Date / Comments):  
	TAT	2019.11.13	- Update status calculation based on cube.
	TAT 2019.11.14	- Fix Pickface calculation.
	TAT 2019.11.22	- Update to never set staging locations to F, updated source location to match dest logic.
	LVC 2019.11.26	- Update source location qty to empty if pickface is empty
	PTO 2020.01.03	- Added default loc status for unexpected forward pick item
	TAT 2020.04.02	- Update logic for JIT locations
	LVC 2020.05.20	- Use ISNULL when setting loc subtype variables so comparisons work
	MJM 20200601	- Only update if status is not NULL
	JEB 2020.08.10	- Account for multiple items slotted to one location, prevent Full updates to GTP locations

*****************************************************************************************************************************************************************************************/  
  

AS
BEGIN 
	SET NOCOUNT ON;

DECLARE 
	@error_num					INT
	,@error_msg					NVARCHAR(250)
	,@calling_process			NVARCHAR(100) = OBJECT_NAME(@@PROCID)
	,@source_loc_type			NVARCHAR(1)
	,@source_loc_subtype		NVARCHAR(20)
	,@dest_loc_type				NVARCHAR(1)
	,@dest_loc_subtype			NVARCHAR(20)
	,@source_loc_qty			INT = 0
	,@dest_loc_qty				INT = 0
	,@capacity_volume			FLOAT
	,@item_volume				FLOAT
	,@max_replen_qty			INT
	,@source_loc_status			NVARCHAR(2)
	,@dest_loc_status			NVARCHAR(2)
	,@loc_capacity_percent		FLOAT			--LVC 202020109

BEGIN TRY
	
	--Source Location Status
	BEGIN
		
		--find the type of the location. 
		SELECT @source_loc_type = type 
				,@source_loc_subtype = ISNULL(subtype, '')	--LVC 20200520 Use ISNULL
		FROM t_location WITH (NOLOCK)
		WHERE location_id = @in_source_location
		  AND wh_id = @in_wh_id
		
		--FIND total qty in for item in location. 
		SELECT @source_loc_qty = SUM(actual_qty) 
		FROM t_stored_item WITH (NOLOCK)
		WHERE location_id = @in_source_location
		  AND wh_id = @in_wh_id

		IF @in_debug > 0
		BEGIN
			SELECT '' AS before_source_updates, @in_source_location AS source_location, @source_loc_type AS source_loc_type, 
				@source_loc_qty AS source_loc_qty
		END

		--Update fwd pick locations
		IF @source_loc_type = 'P' AND @source_loc_subtype <> 'PR'
		BEGIN

			IF ISNULL(@source_loc_qty, 0) = 0		--LVC 20191126 Set status to E if empty
			BEGIN
				SET @source_loc_status = 'E'
			END
			ELSE
			BEGIN
				SET @source_loc_status = 'P' --PTO 2019.01.03 Default for exception scenario where item was not assigned to loc
			END
			
			SELECT @max_replen_qty = SUM(fpk.maximum_replenishment_qty)		--JEB 2020.08.10 - sum qty for accurate comparison to sto qty
			FROM t_fwd_pick fpk WITH (NOLOCK)
			--INNER JOIN t_item_uom uom WITH (NOLOCK)
			--	ON uom.wh_id = fpk.wh_id 
			--	AND uom.item_number = fpk.item_number 
			--	AND uom.uom = fpk.uom
			WHERE fpk.location_id = @in_source_location
				AND fpk.wh_id = @in_wh_id
			
			IF @@ROWCOUNT > 0 
			BEGIN 
				IF @source_loc_qty >= @max_replen_qty 
				AND @source_loc_subtype <> 'GTP'				--JEB 2020.08.10 - prevent F updates on GTP locs
				BEGIN
					SET @source_loc_status = 'F'
				END
				
				IF @source_loc_qty > 0 AND @source_loc_qty < @max_replen_qty		--LVC 20191126 only set to partial if location is not empty
				BEGIN
					SET @source_loc_status = 'P'
				END

			END

			IF @in_debug > 0
			BEGIN
				SELECT '' AS source_type_p_update, @source_loc_status AS source_loc_status, @source_loc_qty AS source_loc_qty, 
					@max_replen_qty AS max_replen_qty
			END

			--Update location to partial if actual qty < max replen qty
			UPDATE t_location 
				SET status = @source_loc_status
			WHERE location_id = @in_source_location
				AND wh_id = @in_wh_id
				AND status <> 'I'
		END

		ELSE IF @source_loc_type IN ('S', 'F') OR @source_loc_subtype <> 'PR'
		BEGIN
			IF EXISTS (	  SELECT (8)
						  FROM t_stored_item WITH (NOLOCK)
						  WHERE wh_id = @in_wh_id
							AND location_id = @in_source_location)
			BEGIN
				SET @source_loc_status = 'P'
			END
			ELSE
			BEGIN
				SET @source_loc_status = 'E'
			END

			IF @in_debug > 0
			BEGIN
				SELECT '' AS source_type_s_or_f_update, @source_loc_status AS source_loc_status
			END

			UPDATE t_location 
			SET status = @source_loc_status
			WHERE location_id = @in_source_location
				AND wh_id = @in_wh_id
				AND status <> 'I'

		END

		ELSE 
		BEGIN
			
			IF @in_debug > 0
			BEGIN
				SELECT '' AS source_cube_update, (SUM(actual_qty) / conversion_factor) as cs_qty, 
					(SUM(actual_qty) / conversion_factor) * (uom.length * uom.width * uom.height) as cube, location_id
				FROM t_stored_item sto WITH (NOLOCK)
					INNER JOIN t_item_uom uom WITH (NOLOCK)
						 ON sto.wh_id = uom.wh_id
						AND sto.item_number = uom.item_number
						AND uom.uom = N'CS'
				WHERE sto.location_id = @in_source_location
				  and sto.wh_id = @in_wh_id
				GROUP BY uom.conversion_factor
						,uom.length
						,uom. width
						,uom.height
						,sto.location_id
			END

			;WITH CTE (cs_qty, cube, location_id) AS
			(
			SELECT (SUM(actual_qty) / conversion_factor) as cs_qty, (SUM(actual_qty) / conversion_factor) * (uom.length * uom.width * uom.height) as cube, location_id
			FROM t_stored_item sto WITH (NOLOCK)
				INNER JOIN t_item_uom uom WITH (NOLOCK)
					 ON sto.wh_id = uom.wh_id
					AND sto.item_number = uom.item_number
					AND uom.uom = N'CS'
			WHERE sto.location_id = @in_source_location
			  and sto.wh_id = @in_wh_id
			GROUP BY uom.conversion_factor
					,uom.length
					,uom. width
					,uom.height
					,sto.location_id
			),
			 CALC (vol, location) as
			(
			SELECT SUM(cube) as vol, l.location_id
			FROM CTE c
				inner join t_location l WITH (NOLOCK)
					on c.location_id = l.location_id
			group by l.location_id
					,l.capacity_volume
			)
			UPDATE l
			SET status = CASE 
						 WHEN c.vol >= l.capacity_volume 
							AND @source_loc_subtype <> 'GTP' THEN 'F'			--JEB 2020.08.10 - prevent F updates for GTP locs
						 WHEN c.vol <= 0 THEN 'E'
						 WHEN c.vol <  l.capacity_volume THEN 'P'
						 ELSE 'P'												--JEB 2020.08.10 - Fallback for non-empty GTP locs
						 END
			FROM CALC c
				INNER JOIN t_location l WITH (NOLOCK)
					ON c.location = l.location_id

		END
	END
	
	DEST:

	--Dest Location Status
	BEGIN

		--find the type of the location. 
		SELECT @dest_loc_type = [type]
				,@dest_loc_subtype = ISNULL(subtype, '')	--LVC 20200520 Use ISNULL
		FROM t_location WITH (NOLOCK)
		WHERE location_id = @in_dest_location
		  AND wh_id = @in_wh_id
		
		--FIND total qty in for item in location. 
		SELECT @dest_loc_qty = SUM(actual_qty) 
		FROM t_stored_item WITH (NOLOCK)
		WHERE location_id = @in_dest_location
		 AND wh_id = @in_wh_id


		-- Now only for destination location
		--Update location to E if is empty. 
		IF ISNULL(@dest_loc_qty,0) <= 0
		BEGIN 
			UPDATE t_location
				SET status = 'E'
			FROM t_location
			WHERE wh_id = @in_wh_id
			  AND location_id = @in_dest_location
			  AND status <> 'I'

			GOTO EXITLABEL
		END 

		--Update fwd pick locations
		IF @dest_loc_type = 'P' AND @dest_loc_subtype <> 'PR'
		BEGIN
		
			SELECT @max_replen_qty = SUM(fpk.maximum_replenishment_qty)		--JEB 2020.08.10 - sum qty for accurate comparison to sto qty
			FROM t_fwd_pick fpk WITH (NOLOCK)
			--INNER JOIN t_item_uom uom WITH (NOLOCK)
			--	ON uom.wh_id = fpk.wh_id 
			--	AND uom.item_number = fpk.item_number 
			--	AND uom.uom = fpk.uom
			WHERE fpk.location_id = @in_dest_location
				AND fpk.wh_id = @in_wh_id
			
			IF @@ROWCOUNT > 0 
			BEGIN 
				IF @dest_loc_qty > = ISNULL(@max_replen_qty,@dest_loc_qty) 
				AND @dest_loc_subtype <> 'GTP'								--JEB 2020.08.10 - prevent F updates on GTP locs
				BEGIN
					SET @dest_loc_status = 'F'	
				END
				
				IF @dest_loc_qty < ISNULL(@max_replen_qty,@dest_loc_qty)
				BEGIN
					SET @dest_loc_status = 'P'
				END

			END 

			IF ISNULL(@dest_loc_status,'') <> ''					--MJM 20200601 - Only update if status is not NULL
			BEGIN
				--Update location to partial if actual qty < max replen qty
				UPDATE t_location 
					SET status = @dest_loc_status
				WHERE location_id = @in_dest_location
					AND wh_id = @in_wh_id
					AND status <> 'I'
			END
		END
		ELSE IF @dest_loc_type IN ('S', 'F') OR @dest_loc_subtype = 'PR'
		BEGIN
			IF EXISTS (	  SELECT (8)
						  FROM t_stored_item WITH (NOLOCK)
						  WHERE wh_id = @in_wh_id
							AND location_id = @in_dest_location)
			BEGIN
				SET @dest_loc_status = 'P'
			END
			ELSE
			BEGIN
				SET @dest_loc_status = 'E'
			END

			UPDATE t_location 
			SET status = @dest_loc_status
			WHERE location_id = @in_dest_location
				AND wh_id = @in_wh_id
				AND status <> 'I'

		END
		--LVC 20200109 Set 
		ELSE IF @dest_loc_type = N'M'
		BEGIN
			
			SELECT @loc_capacity_percent = f1
			FROM t_whse_control WITH (NOLOCK)
			WHERE wh_id = @in_wh_id
				AND control_type = N'LOC_CAP_PERCENT'

			IF @@ROWCOUNT = 0
			BEGIN
				SET @loc_capacity_percent = 0.9

				INSERT INTO t_whse_control (wh_id, control_type, [description], config_display, allow_edit, f1)
				VALUES (@in_wh_id, 'LOC_CAP_PERCENT', 'Location Capacity Percentage', 'SHOW_VA', '1', @loc_capacity_percent)
			END
				
			;WITH CTE (cs_qty, cube, location_id) AS
			(
			SELECT (SUM(actual_qty) / conversion_factor) as cs_qty, (SUM(actual_qty) / conversion_factor) * (uom.length * uom.width * uom.height) as cube, location_id
			FROM t_stored_item sto WITH (NOLOCK)
				INNER JOIN t_item_uom uom WITH (NOLOCK)
					 ON sto.wh_id = uom.wh_id
					AND sto.item_number = uom.item_number
					AND uom.uom = N'CS'
			WHERE sto.location_id = @in_dest_location
			  and sto.wh_id = @in_wh_id
			GROUP BY uom.conversion_factor
					,uom.length
					,uom. width
					,uom.height
					,sto.location_id
			),
			 CALC (vol, location) as
			(
			SELECT SUM(cube) as vol, l.location_id
			FROM CTE c
				inner join t_location l WITH (NOLOCK)
					on c.location_id = l.location_id
			group by l.location_id
					,l.capacity_volume
			)
			UPDATE l
			SET status = CASE 
						 WHEN c.vol >= (l.capacity_volume * @loc_capacity_percent) 
							AND @dest_loc_subtype <> 'GTP' THEN 'F'					--JEB 2020.08.10 - prevent F updates on GTP locs
						 WHEN c.vol <= 0 THEN 'E'
						 WHEN c.vol <  l.capacity_volume THEN 'P'
						 ELSE 'P'													--JEB 2020.08.10 - default for non-empty GTP locs
						 END
			FROM CALC c
				INNER JOIN t_location l WITH (NOLOCK)
					ON c.location = l.location_id
		END
		ELSE 
		BEGIN
			
			;WITH CTE (cs_qty, cube, location_id) AS
			(
			SELECT (SUM(actual_qty) / conversion_factor) as cs_qty, (SUM(actual_qty) / conversion_factor) * (uom.length * uom.width * uom.height) as cube, location_id
			FROM t_stored_item sto WITH (NOLOCK)
				INNER JOIN t_item_uom uom WITH (NOLOCK)
					 ON sto.wh_id = uom.wh_id
					AND sto.item_number = uom.item_number
					AND uom.uom = N'CS'
			WHERE sto.location_id = @in_dest_location
			  and sto.wh_id = @in_wh_id
			GROUP BY uom.conversion_factor
					,uom.length
					,uom. width
					,uom.height
					,sto.location_id
			),
			 CALC (vol, location) as
			(
			SELECT SUM(cube) as vol, l.location_id
			FROM CTE c
				inner join t_location l WITH (NOLOCK)
					on c.location_id = l.location_id
			group by l.location_id
					,l.capacity_volume
			)
			UPDATE l
			SET status = CASE 
						 WHEN c.vol >= l.capacity_volume 
							AND @dest_loc_subtype <> 'GTP' THEN 'F'					--JEB 2020.08.10 - prevent F updates on GTP locs
						 WHEN c.vol <= 0 THEN 'E'
						 WHEN c.vol <  l.capacity_volume THEN 'P'
						 ELSE 'P'													--JEB 2020.08.10 - default for non-empty GTP locs
						 END
			FROM CALC c
				INNER JOIN t_location l WITH (NOLOCK)
					ON c.location = l.location_id

		END
	END
		GOTO EXITLABEL

END TRY
BEGIN CATCH
	SELECT
		@error_num = ERROR_NUMBER(),
		@error_msg = CONVERT(NVARCHAR, ERROR_NUMBER()) + ' ' + ERROR_MESSAGE()
			
	IF @@TRANCOUNT > 0
		ROLLBACK TRANSACTION			
			
	IF @error_num = 1205
	BEGIN
		SET @out_deadlock_flag = 1
		RETURN
	END
	ELSE
	BEGIN
		RAISERROR(@error_msg,18,1)
		RETURN
	END
END CATCH

EXITLABEL:
	RETURN
END



