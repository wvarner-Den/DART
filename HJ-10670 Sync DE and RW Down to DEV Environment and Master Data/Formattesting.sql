SET NOCOUNT ON 

DECLARE @from_server NVARCHAR(30) = 'AZVIHJMSQLWU01.'

, @table NVARCHAR(30) = N'AAD.dbo.t_vendor'
, @sql NVARCHAR(max) = ''
, @sql_source_verify NVARCHAR(MAX) = ''
, @in_debug BIT = 1 
, @dev_mode BIT = 1 -- 1 to bypass 

BEGIN 
	BEGIN TRY 
		SET @sql =	'INSERT INTO ' + @table + '
					 SELECT vendor_code, vendor_name, account_phone_number, contact_name, contact_phone_number, address_line_1, address_line_2
						, city, state, zip_code, country, inspection_flag, ownership_control, audit_percent, vqm_profile, addr_number, rmt_seq_number
						, status_code, import_date, import_update_date, use_supplier_lot_number, prevent_negative_inventory_flag, prevent_over_receipt_flag
						, supplier_expiry_date_match_code, supplier_lot_id_match_code, supplier_expiration_date_validation_flag, supplier_lot_id_validation_flag
						, supplier_quantity_validation_flag, max_rcv_count, default_pallet_status		
					FROM ' + @from_server + @table + ' t WITH(NOLOCK)
					WHERE NOT EXISTS (SELECT 8 FROM ' + @table + ' t WITH(NOLOCK) WHERE vendor_code = t.vendor_code)'
		IF @in_debug = 1 
			Begin 
				Print @sql
			END 

		IF @dev_mode = 0 --1 bypasses 
			Begin 
				EXEC sys.sp_executesql @sql
			END 

		IF @in_debug = 1
			BEGIN
				SET @sql_source_verify = 'SELECT COUNT(1) as SRC_Not_in_Dest		 
						FROM ' + @from_server + @table + ' t WITH(NOLOCK)
						WHERE NOT EXISTS (SELECT 8 FROM ' + @table + ' t WITH(NOLOCK) WHERE vendor_code = t.vendor_code)'
				--PRINT @sql_source_verify
		
				SET @sql = 'SELECT COUNT(1) AS DestCount FROM ' +  @table  + ' WITH (NOLOCK)'
				--PRINT @sql
			END

		IF @dev_mode = 0 -- 1 Bypasses verification row count 
			BEGIN
				IF @sql_source_verify <> '' 
					EXEC sys.sp_executesql @sql_source_verify
				IF @sql <> '' 
					EXEC sys.sp_executesql @sql
			END

		IF @dev_mode = 0
			IF(SELECT COUNT(1) FROM t_customer WITH(NOLOCK)) <= 0 
			BEGIN
				SELECT 'ERROR: ' + @table + ' empty'
				GOTO COMPLETE_PROCESSING
			END

	COMPLETE_PROCESSING:

		END TRY

		BEGIN CATCH
			IF @in_debug = 1
			BEGIN
				SELECT ERROR_MESSAGE() AS ErrorMessage
			END
			RETURN
		END CATCH

END
