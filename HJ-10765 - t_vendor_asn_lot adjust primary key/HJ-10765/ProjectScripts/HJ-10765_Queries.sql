
DECLARE @wh NVARCHAR(10) = N''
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

BEGIN TRAN

/********************** t_vendor_asn_container **************************/
	-- Tested in Prod on 20250307 No records returned 
	-- SELECT [supplier_asn_container_sq_nb], * 
	-- FROM [dbo].[t_vendor_asn_container]
	-- WHERE  [supplier_asn_container_sq_nb] IS NULL;
	-- No records returned so you don't need to run the query below
	-- If records are retrurned run the script below to set the NULLs to 0 
	
	-- UPDATE [dbo].[t_vendor_asn_container]
	-- SET  [supplier_asn_container_sq_nb] = 0
	-- WHERE  [supplier_asn_container_sq_nb] IS NULL;

	ALTER TABLE [dbo].[t_vendor_asn_container]
	ALTER COLUMN [supplier_asn_container_sq_nb] INT NOT NULL;

	--Drop the PK PK's can't be altered only dropped and recreated 
	ALTER TABLE [dbo].[t_vendor_asn_container] DROP CONSTRAINT [pk_vendor_asn_container];

	--Re-Create PK with new field  
	ALTER TABLE [dbo].[t_vendor_asn_container] 
	ADD CONSTRAINT [pk_vendor_asn_container] PRIMARY KEY 
	(
		[po_number] ASC,
		[supplier_asn_container_sq_nb]
	)

/********************** t_vendor_asn_lot ***********************************/
	-- Tested in Prod on 20250307 No records returned 	
	-- SELECT [supplier_asn_container_sq_nb], * 
	-- FROM [dbo].[t_vendor_asn_lot]
	-- WHERE  [supplier_asn_container_sq_nb] IS NULL;
	-- No records returned so you don't need to run the query below
	-- If records are retrurned run the script below to set the NULLs to 0 
	
	-- UPDATE [dbo].[t_vendor_asn_container]
	-- SET  [supplier_asn_container_sq_nb] = 0
	-- WHERE  [supplier_asn_container_sq_nb] IS NULL;

	ALTER TABLE [dbo].[t_vendor_asn_lot]
	ALTER COLUMN [supplier_asn_container_sq_nb] INT NOT NULL;

	--Drop the PK, PK's can't be altered only dropped and recreated 
	ALTER TABLE [dbo].[t_vendor_asn_lot] DROP CONSTRAINT [pk_vendor_asn_lot];

	--Re-Create PK with new field  
	ALTER TABLE [dbo].[t_vendor_asn_lot]
	ADD CONSTRAINT [pk_vendor_asn_lot] PRIMARY KEY 
	(
		[po_number] ASC,
		[line_number] ASC, 
		[supplier_asn_order_pallet_sq_nb] ASC,
		[supplier_asn_container_sq_nb] ASC 
	)

/***********************************************************************/

COMMIT TRAN

--ROLLBACK TRAN

/***********************************************************************/
--UAT Verification 

--select * from t_vendor_asn_container
--where po_number ='88914032.00'
 
--select * from t_vendor_asn_lot
--where po_number ='88914032.00'
 
--select * from t_vendor_asn_item
--where po_number ='88914032.00'

 
----Also the screenshot out of this query..
 
--select * from t_import_message with(nolock)
--where import_message like '%88914032%'

/***********************************************************************/
