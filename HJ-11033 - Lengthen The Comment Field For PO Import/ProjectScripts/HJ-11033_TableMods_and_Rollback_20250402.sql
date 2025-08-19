USE AAD 
GO 

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

	ALTER TABLE t_po_comment 
	ALTER COLUMN comment_text NVARCHAR(100) NOT NULL
	GO
	ALTER TABLE t_po_detail_comment 
	ALTER COLUMN comment_text NVARCHAR(100) NOT NULL
	GO
	ALTER TABLE t_po_detail 
	ALTER COLUMN line_comments NVARCHAR(100) NULL

	GO
	USE AAD
	GO 
	ALTER TABLE [dbo].[t_stored_item] 
	ADD original_hu_id NVARCHAR(22) NULL 
	
	USE AAD
	GO 
	ALTER TABLE [dbo].[t_stored_item] 
	DROP COLUMN  original_hu_id 



USE ARCH
GO

	ALTER TABLE [AADUtilUser].[t_po_comment_HIST]
	ALTER COLUMN comment_text NVARCHAR(100) NOT NULL
	GO
	ALTER TABLE [AADUtilUser].[t_po_detail_comment_HIST]
	ALTER COLUMN comment_text NVARCHAR(100) NOT NULL
	GO
	ALTER TABLE [AADUtilUser].[t_po_detail_HIST]
	ALTER COLUMN line_comments NVARCHAR(100) NULL

--- COMPLETE ---

/************** ROLLBACK **************************/
--	USE AAD 
--	GO 
--		ALTER TABLE t_po_comment 
--		ALTER COLUMN comment_text NVARCHAR(70) NOT NULL
--		GO
--		ALTER TABLE t_po_detail_comment 
--		ALTER COLUMN comment_text NVARCHAR(70) NOT NULL
--		GO
--		ALTER TABLE t_po_detail 
--		ALTER COLUMN line_comments NVARCHAR(50) NULL
--		GO

--	USE ARCH 
--	GO 
--		ALTER TABLE [AADUtilUser].[t_po_comment_HIST]
--		ALTER COLUMN comment_text NVARCHAR(70) NOT NULL
--		GO
--		ALTER TABLE [AADUtilUser].[t_po_detail_comment_HIST] 
--		ALTER COLUMN comment_text NVARCHAR(70) NOT NULL
--		GO
--		ALTER TABLE [AADUtilUser].[t_po_detail_HIST]
--		ALTER COLUMN line_comments NVARCHAR(50) NULL
/************** END ROLLBACK ************************/