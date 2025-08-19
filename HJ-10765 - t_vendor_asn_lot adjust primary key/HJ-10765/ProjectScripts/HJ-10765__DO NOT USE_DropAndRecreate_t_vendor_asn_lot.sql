USE [AAD]
GO

DROP TABLE IF EXISTS [dbo].[t_vendor_asn_lot]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[t_vendor_asn_lot](
	[vasnlot_id] [int] IDENTITY(1,1) NOT NULL,
	[po_number] [nvarchar](30) NOT NULL,
	[line_number] [nvarchar](5) NOT NULL,
	[supplier_asn_order_pallet_sq_nb] [int] NULL,
	[supplier_asn_container_sq_nb] [int] NULL,
	[supplier_asn_lot_sq_nb] [int] NULL,
	[lot_status_cd] [nvarchar](3) NULL,
	[item_lot_number] [nvarchar](30) NULL,
	[item_production_date] [nvarchar](10) NULL,
	[item_expiration_date] [nvarchar](10) NULL,
	[item_shelf_life_expiration_date] [nvarchar](10) NULL,
	[supplier_asn_lot_qty] [int] NULL,
	[lot_qty_uom_code] [nvarchar](2) NULL,
	[lot_catch_weight_value] [float] NULL,
	[lot_catch_weight_uom_cd] [nvarchar](2) NULL,
	[elec_order_error_cd] [nvarchar](3) NULL,
	[supplier_asn_tran_id] [int] NULL,
 CONSTRAINT [pk_vendor_asn_lot] PRIMARY KEY CLUSTERED 
(
	[po_number] ASC,
	[line_number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

USE [AAD]
GO

/****** Object:  Table [dbo].[t_vendor_asn_lot]    Script Date: 2/17/2025 11:46:21 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[t_vendor_asn_lot]') AND type in (N'U'))
DROP TABLE [dbo].[t_vendor_asn_lot]
GO

/****** Object:  Table [dbo].[t_vendor_asn_lot]    Script Date: 2/17/2025 11:46:21 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[t_vendor_asn_lot](
	[vasnlot_id] [int] IDENTITY(1,1) NOT NULL,
	[po_number] [nvarchar](30) NOT NULL,
	[line_number] [nvarchar](5) NOT NULL,
	[supplier_asn_order_pallet_sq_nb] [int] NULL,
	[supplier_asn_container_sq_nb] [int] NULL,
	[supplier_asn_lot_sq_nb] [int] NULL,
	[lot_status_cd] [nvarchar](3) NULL,
	[item_lot_number] [nvarchar](30) NULL,
	[item_production_date] [nvarchar](10) NULL,
	[item_expiration_date] [nvarchar](10) NULL,
	[item_shelf_life_expiration_date] [nvarchar](10) NULL,
	[supplier_asn_lot_qty] [int] NULL,
	[lot_qty_uom_code] [nvarchar](2) NULL,
	[lot_catch_weight_value] [float] NULL,
	[lot_catch_weight_uom_cd] [nvarchar](2) NULL,
	[elec_order_error_cd] [nvarchar](3) NULL,
	[supplier_asn_tran_id] [int] NULL,
 CONSTRAINT [pk_vendor_asn_lot] PRIMARY KEY CLUSTERED 
(
	[po_number] ASC,
	[line_number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

select * from [dbo].[t_vendor_asn_lot] where [supplier_asn_order_pallet_sq_nb] IS NULL