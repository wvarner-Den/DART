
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

--search 'ASN'

--search 'C:\STO_CSV'
--search 'CreateFolder'


--search 'OACreate' 


USE master;
GO 
SET NOCOUNT ON

-- 1 - Variable declaration
DECLARE @DBName sysname
DECLARE @DataPath nvarchar(500)
DECLARE @LogPath nvarchar(500)
DECLARE @DirTree TABLE (subdirectory nvarchar(255), depth INT)


BEGIN TRAN
-- 2 - Initialize variables
SET @DBName = 'Foo\BAR\BAZ'
SET @DataPath = 'C:\Test1\' + @DBName
SET @LogPath = 'C:\Test2\' + @DBName

-- 3 - @DataPath values
	INSERT INTO @DirTree(subdirectory, depth)
		EXEC master.sys.xp_dirtree @DataPath

	-- 4 - Create the @DataPath directory
	IF NOT EXISTS (SELECT 1 FROM @DirTree WHERE subdirectory = @DBName)
		EXEC master.dbo.xp_create_subdir @DataPath

	-- 5 - Remove all records from @DirTree
	DELETE FROM @DirTree

	-- 6 - @LogPath values
	INSERT INTO @DirTree(subdirectory, depth)
		EXEC master.sys.xp_dirtree @LogPath

	-- 7 - Create the @LogPath directory
	IF NOT EXISTS (SELECT 1 FROM @DirTree WHERE subdirectory = @DBName)
		EXEC master.dbo.xp_create_subdir @LogPath


SET NOCOUNT OFF
GO


USE AAD
GO 
search 'folder_create_date'



-- Commit TRAN
ROLLBACK TRAN