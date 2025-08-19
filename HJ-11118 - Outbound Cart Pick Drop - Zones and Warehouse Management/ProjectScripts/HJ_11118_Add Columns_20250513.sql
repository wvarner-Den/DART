/***********************************************************************************************************************        
Proc Name: Alter Table         
Database: AAD
Tables: t_zone, t_whse
Programmer: Bill Varner 
Description: Expand t_zone to include
    tote_drop_loc
    tote_drop_hospital_loc
    shipper_drop_loc
    shipper_drop_hospital_loc   
	
Expand t_whse to include
	conveyor_count 

************************************************************************************************************************        
Example Code: Run this in SSMS as a stand alone SQL Statement 
	

************************************************************************************************************************        
Changelog (User / Date / Comments):      
	BMV		20250106	Initial Creation  
************************************************************************************************************************/        
USE AAD
GO

	ALTER TABLE t_zone 
	ADD tote_drop_loc NVARCHAR(50) NULL
	GO
	ALTER TABLE t_zone 
	ADD tote_drop_hospital_loc NVARCHAR(50) NULL
	GO
	ALTER TABLE t_zone 
	ADD shipper_drop_loc NVARCHAR(50) NULL
	GO
	ALTER TABLE t_zone 
	ADD shipper_drop_hospital_loc NVARCHAR(50) NULL
	GO

	ALTER TABLE dbo.t_whse
	ADD conveyor_count INT NULL
	GO
