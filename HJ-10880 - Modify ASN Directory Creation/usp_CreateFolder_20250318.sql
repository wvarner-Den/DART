USE [AAD]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/***********************************************************************************************************************        
-- Proc Name: CreateFolder        
-- Database: AAD
-- Tables: None
-- Programmer: Bill Varner 
-- Description: If disabled enables xp_cmdshell then uses it to create a folder, locally or via UNC if it is not present
-- up to ten deep in one pass then and then disables xp_cmdshell if it wasn't previously enabled.
-- Only users with the sysadmin fixed server role can enable or disable xp_cmdshell 
-- *********************************************************************************************************************        
-- Example Code:
--      EXEC CreateFolder @newfolder = 'C:\STO_CSV\Foo\Bar\Baz\Bang'
--		EXEC CreateFolder @newfolder = '\\AZVIHJMSQLWU01\c$\STO_CSV\Foo\Bar\Baz\Bang'
--     
-- *********************************************************************************************************************        
-- Changelog (User / Date / Comments): 
--     ???		20250301	Initial Creation Unknown 
--     BMV		20250319	OLE Automation Issue switching to xp_cmdShell (HJ-10880)	
************************************************************************************************************************/
CREATE OR ALTER   PROCEDURE [dbo].[CreateFolder]( 
	   @newfolder VARCHAR(4000)
	 , @in_debug INT = 0 
	)
AS

SET NOCOUNT ON;
BEGIN
	-- Query to check if xp_cmdshell is enabled
	--
	DECLARE @value_in_use sql_variant = 0
		, @SrvAdminRole VARCHAR(100) = NULL
		, @DBName sysname  
		, @depth INT = 10
	
	-- Verify xp_cmdshell is enabled 1 = enabled 0 not enabled 
	SELECT @value_in_use = (SELECT value_in_use
							FROM sys.configurations
							WHERE name = 'xp_cmdshell')
	IF @in_debug > 0 
	BEGIN 
		SELECT 'xp_cmdShell is ' + CASE @value_in_use WHEN 1 THEN 'Enabled' ELSE 'Disabled' END 
	END 
	-- Not Enabled let's attempt to enable it assuming the job is being run by someone with sysadmin permissions
	-- 1 = sysadmin, 0 not sysadmin, NULL isn't valid or you have no permissions to view roles
	
	SELECT @SrvAdminRole = (SELECT IS_SRVROLEMEMBER ('sysadmin'))
	IF @in_debug > 0 
		BEGIN 
			SELECT 'SrvAdminRole is ' + CASE @value_in_use WHEN 1 THEN 'sysadmin' ELSE 'Not sysadmin or null' END 
		END 
	-- No Reboot necessary
	IF IS_SRVROLEMEMBER ('sysadmin') = 1  AND @value_in_use = 0 
		BEGIN
		-- Allow advanced options to be changed
			EXEC sp_configure 'show advanced options', 1;
			RECONFIGURE;
			-- Enable xp_cmdshell
			EXEC sp_configure 'xp_cmdshell', 1;
			RECONFIGURE
		END
	ELSE IF	IS_SRVROLEMEMBER ('sysadmin') <> 1  AND @value_in_use = 0 
		BEGIN
			PRINT 'xp_cmdShell not Enabled and the current user can not enable it'  
			RETURN 1
		END

		--****************************************************
		-- After everything is setup and ready to go 
		-- Create a Table variable to hold the directory variable 

		DECLARE @DirTree TABLE(
			Id int identity(1,1),
			SubDirectory nvarchar(255),
			Depth smallint,
			FileFlag bit,
			ParentDirectoryID int
		)

		SET @DBName = CAST(@newfolder AS sysname)

		INSERT INTO @DirTree(SubDirectory, Depth, FileFlag)
			EXEC master.sys.xp_dirtree @newfolder, @depth, 1

		-- Create the subdirectory if it doesn't exist, up to 10 deep, otherwise just complete with no error
		IF NOT EXISTS (SELECT 1 FROM @DirTree WHERE SubDirectory = @DBName)
			EXEC master.dbo.xp_create_subdir @newfolder 

		DELETE FROM @DirTree

		SET NOCOUNT OFF;
		  
		--****************************************************
		-- If xp_cmdShell was diabled at the beginning disable it again 
		IF IS_SRVROLEMEMBER ('sysadmin') = 1  AND @value_in_use = 0 
		BEGIN
			-- Allow advanced options to be changed
			EXEC sp_configure 'show advanced options', 1;
			RECONFIGURE;
			-- Disable xp_cmdshell
			EXEC sp_configure 'xp_cmdshell', 0;
			RECONFIGURE;
		END 
		RETURN 0 
END