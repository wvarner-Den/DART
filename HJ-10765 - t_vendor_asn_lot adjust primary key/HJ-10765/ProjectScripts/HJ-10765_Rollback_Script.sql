USE [AAD]
GO
/****************************************************************************************        
-- HJ-765 Rollback script to roll back the changes made to the primary keys to their original state       
-- Database: AAD
-- Tables: t_vendor_asn_container, t_vendor_asn_lot
-- Programmer: Bill Varner 
-- Description:  Roll back the changes made to the primary keys       
-- 
-- ****************************************************************************************       
-- Example Code: Just execute this on prod and it will roll back the changes made to the primary keys 
-- to their original state
-- 
-- ****************************************************************************************       
-- Changelog (User / Date / Comments):      
-- 	BMV		20250307	Initial Creation  
****************************************************************************************/        

ALTER TABLE [dbo].[t_vendor_asn_container] DROP CONSTRAINT [pk_vendor_asn_container] WITH ( ONLINE = OFF )
GO


ALTER TABLE [dbo].[t_vendor_asn_container] ADD  CONSTRAINT [pk_vendor_asn_container] PRIMARY KEY CLUSTERED 
(
	[po_number] ASC
) ON [PRIMARY]
GO

/****************************************************************************************/



ALTER TABLE [dbo].[t_vendor_asn_lot] DROP CONSTRAINT [pk_vendor_asn_lot] WITH ( ONLINE = OFF )
GO


ALTER TABLE [dbo].[t_vendor_asn_lot] ADD  CONSTRAINT [pk_vendor_asn_lot] PRIMARY KEY CLUSTERED 
(
	[po_number] ASC,
	[line_number] ASC
) ON [PRIMARY]
GO

