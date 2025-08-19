USE [Dart_DS]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


		ALTER   PROCEDURE [dbo].[ERPLocationInventory_Merge] (@ServerExecutionID INT, @PackageName VARCHAR(100))
			/***********************************************************************************************************************

			Description:

				This is type I Slowly Changing Dimension for ERPLocationInventory data that does not keep History. The Merge performs UPSERT
				into dbo.LocationInventory from Dart_TS.ERP.LocationInventory.

	 
				PROCEDURE PSEUDOCODE:

					SET VARIABLES 
					SOURCE MERGE
					MERGE CONDITION: MATCH ON LOCBUSINESSID, BUDGETTYPE AND BUDGETDT
					MATCHING ID'S BUT DIFFERENT CHECKSUMS? THEN UPDATE NON KEY FIELDS
					SOURCE RECORD UNMATCHED ON PK - INSERT NEW RECORD
					INSERT STORED PROCEDURE ERROR INTO DART_AU.DBO.ERRORROWS_XML

			Example Use:	EXEC ERPLocationInventory_Merge 83255, 'ERPLocationInventory - Persist DS'; 

			Development History:

			Date (MM-DD-YYYY)	Author					Change Description
			-------------------------------------------------------------------------------------------------------------------------
			05-31-2019			David Wanjiru			Inital Development
			11-07-2020			Kunal Sharma			IS2-2822 -Load historical Location Inventory data
			07-14-2021			Kunal Sharma			IS2-3329 - Add QtyPicked
			09-10-2021			William Varner			IS2-3364 - Added ManualReplaceCost
			*************************************************************************************************************************/
		AS
		BEGIN

		SET NOCOUNT ON;

		BEGIN TRAN;

		-- **********************************************
		-- SET VARIABLES
		-- **********************************************
			DECLARE 
			@errMessage NVARCHAR(4000) ,
			@errCode INT = 0,
			@runDt  DATETIME = GETDATE(),
			@spname sysname = QUOTENAME(OBJECT_SCHEMA_NAME(@@PROCID))+'.'+QUOTENAME(OBJECT_NAME(@@PROCID))
			;

			BEGIN TRY

		-- **********************************************
		-- SOURCE MERGE
		-- **********************************************

			WITH [source_merge] AS
			(SELECT		 
				 [stgLocInv].[LocBusinessId]
				,[stgLocInv].[ProductBusinessId]
				,COALESCE(ss.[SrcSysBusinessId],-1) AS SrcSysBusinessId
				,[stgLocInv].StartDt
				,CASE WHEN EndDt = '1900-01-01' THEN '9999-12-31' ELSE EndDt END AS EndDt
				,[stgLocInv].[RecordActiveInd]
				,[stgLocInv].[QtyOnHand]
				,[stgLocInv].[QtyOnOrder]
				,[stgLocInv].[QtyCommitted]  
				,[stgLocInv].[QtyPicked]
				,[stgLocInv].[ManualReplaceCost]
				,[stgLocInv].[UnitCost]
				,[stgLocInv].[LastCostSold]
				,[stgLocInv].[MarketCost]
				,[stgLocInv].[RetailSellPrice]			
				,HASHBYTES('SHA1',
					  CAST([stgLocInv].[StartDt] AS VARCHAR(25))										+ '|'
					+ CAST(CASE WHEN EndDt = '1900-01-01' THEN '9999-12-31' ELSE EndDt END AS VARCHAR)	+ '|'
					+ ISNULL(CAST([stgLocInv].[QtyOnOrder] AS VARCHAR(25)), 'NA')						+ '|'
					+ ISNULL(CAST([stgLocInv].[QtyCommitted] AS VARCHAR(25)), 'NA')						+ '|'
					+ ISNULL(CAST([stgLocInv].[QtyPicked] AS VARCHAR(25)), 'NA')						+ '|'
					+ ISNULL(CAST([stgLocInv].[ManualReplaceCost] AS VARCHAR(50)),'NA')					+ '|'
					+ ISNULL(CAST([stgLocInv].[UnitCost] AS VARCHAR(25)), 'NA')							+ '|'
					+ ISNULL(CAST([stgLocInv].[LastCostSold] AS VARCHAR(25)), 'NA')						+ '|'
					+ ISNULL(CAST([stgLocInv].[MarketCost] AS VARCHAR(25)), 'NA')						+ '|'
					+ ISNULL(CAST([stgLocInv].[RetailSellPrice] AS VARCHAR(25)), 'NA')					+ '|' 
					+ ISNULL(CAST([stgLocInv].[QtyOnHand] AS VARCHAR(25)), 'NA')						+ '|'
					+ ISNULL(CAST([stgLocInv].[RecordActiveInd] AS CHAR(1)),'NA')
				) AS Source_SHA1
			FROM DART_TS.ERP.[LocationInventory] stgLocInv
			LEFT JOIN dbo.SourceSystem ss ON stgLocInv.ERPNum = ss.ERPNum 
			WHERE ISNULL(stgLocInv.ProductBusinessId,-1) <> -1 
				AND ISNULL(stgLocInv.LocBusinessId,-1) <> -1
			),
			[target_merge] AS
			(SELECT		 
				 [tgtLocInv].[LocBusinessId]
				,[tgtLocInv].[ProductBusinessId]
				,[tgtLocInv].[SrcSysBusinessId]
				,[tgtLocInv].[StartDt]
				,[tgtLocInv].[EndDt]
				,[tgtLocInv].[QtyOnHand]
				,[tgtLocInv].[QtyOnOrder]
				,[tgtLocInv].[QtyOnOrderHold]
				,[tgtLocInv].[QtyAllocated]
				,[tgtLocInv].[QtyCommitted] 
				,[tgtLocInv].[QtyPicked]
				,[tgtLocInv].[ManualReplaceCost] 
				,[tgtLocInv].[UnitCost]
				,[tgtLocInv].[LastCostSold]
				,[tgtLocInv].[MarketCost]
				,[tgtLocInv].[RetailSellPrice]			
				,[tgtLocInv].[RecordActiveInd]
				,[tgtLocInv].[RecordInsDt]
				,[tgtLocInv].[RecordUpdDt]
				,[tgtLocInv].[InsExecutionId]
				,[tgtLocInv].[UpdExecutionId]
				,HASHBYTES('SHA1',
					  ISNULL(CAST([tgtLocInv].[StartDt] AS VARCHAR(25)), 'NA')				+ '|'
					+ ISNULL(CAST([tgtLocInv].[EndDt] AS VARCHAR(25)), 'NA')				+ '|'
					+ ISNULL(CAST([tgtLocInv].[QtyOnHand] AS VARCHAR(25)), 'NA')		    + '|'
					+ ISNULL(CAST([tgtLocInv].[QtyOnOrder] AS VARCHAR(25)), 'NA')			+ '|'
					+ ISNULL(CAST([tgtLocInv].[QtyCommitted] AS VARCHAR(25)), 'NA')			+ '|'
					+ ISNULL(CAST([tgtLocInv].[QtyPicked] AS VARCHAR(25)), 'NA')			+ '|'
					+ ISNULL(CAST([tgtLocInv].[ManualReplaceCost] AS VARCHAR(25)), 'NA')	+ '|'
					+ ISNULL(CAST([tgtLocInv].[UnitCost] AS VARCHAR(25)), 'NA')		        + '|'
					+ ISNULL(CAST([tgtLocInv].[LastCostSold] AS VARCHAR(25)), 'NA')			+ '|'
					+ ISNULL(CAST([tgtLocInv].[MarketCost] AS VARCHAR(25)), 'NA')		    + '|'
					+ ISNULL(CAST([tgtLocInv].[RetailSellPrice] AS VARCHAR(25)), 'NA')		+ '|' 
					+ ISNULL(CAST([tgtLocInv].[RecordActiveInd] AS CHAR(1)),'NA')
				) AS Target_SHA1
			FROM [dbo].[LocationInventory] tgtLocInv
			WHERE EXISTS 
			(
				SELECT 
					 [source_merge].[LocBusinessId]
					,[source_merge].[ProductBusinessId]
				FROM   [source_merge]
				WHERE  [source_merge].[LocBusinessId]		= tgtLocInv.[LocBusinessId]
					AND [source_merge].[ProductBusinessId]	= tgtLocInv.[ProductBusinessId]
					AND [source_merge].[SrcSysBusinessId]	= tgtLocInv.[SrcSysBusinessId]
					AND [source_merge].[StartDt]			= tgtLocInv.[StartDt]
				)		
			)

		-- *******************************************************************************
		-- MERGE CONDITION: MATCH ON LOCBUSINESSID, PRODUCTBUSINESSID AND SRCSYSBUSINESSID
		-- *******************************************************************************
			MERGE
				[target_merge] t
			USING
				[source_merge] s
			ON
					[s].[LocBusinessId]		= [t].[LocBusinessId]
				AND [s].[ProductBusinessId] = [t].[ProductBusinessId]
				AND [s].[SrcSysBusinessId]	= [t].[SrcSysBusinessId]
				AND [s].[StartDt]			= [t].[StartDt]

    		
		-- ****************************************************************
		-- MATCHING ID'S BUT DIFFERENT CHECKSUMS? THEN UPDATE NON KEY FIELDS
		-- ****************************************************************  
			WHEN MATCHED
				AND [s].[Source_SHA1] <> [t].[Target_SHA1]	
			THEN UPDATE SET
					 [t].[QtyOnHand]			=	[s].[QtyOnHand]
					,[t].[QtyOnOrder]			=	[s].[QtyOnOrder]
					,[t].[QtyCommitted]			=	[s].[QtyCommitted]
					,[t].[QtyPicked]			=	[s].[QtyPicked]
					,[t].[ManualReplaceCost]	=	[s].[ManualReplaceCost]
					,[t].[UnitCost]				=	[s].[UnitCost]
					,[t].[LastCostSold]			=	[s].[LastCostSold]
					,[t].[MarketCost]			=	[s].[MarketCost]
					,[t].[RetailSellPrice]		=	[s].[RetailSellPrice]
					,[t].[RecordActiveInd]		=	[s].[RecordActiveInd]
					,[t].[EndDt]				=	[s].[EndDt]
					,[t].[RecordUpdDt]			=	@runDt
					,[t].[UpdExecutionId]		=	@ServerExecutionID

		-- ****************************************************************
		-- SOURCE RECORD UNMATCHED ON PK - INSERT NEW RECORD
		-- ****************************************************************

			WHEN NOT MATCHED BY TARGET
			THEN
			INSERT(
				 [LocBusinessId]
				,[ProductBusinessId]
				,[SrcSysBusinessId]
				,[StartDt]
				,[EndDt]
				,[QtyOnHand]
				,[QtyOnOrder] 
				,[QtyOnOrderHold]
				,[QtyAllocated]
				,[QtyCommitted]
				,[QtyPicked]
				,[ManualReplaceCost]
				,[UnitCost]
				,[LastCostSold]
				,[MarketCost]
				,[RetailSellPrice]
				,[RecordActiveInd]
				,[RecordInsDt]
				,[RecordUpdDt]
				,[InsExecutionId]
				,[UpdExecutionId])
			VALUES(
				[LocBusinessId]
				,[ProductBusinessId]
				,[SrcSysBusinessId]
				,[StartDt]
				,[EndDt]
				,[QtyOnHand]
				,[QtyOnOrder] 
				,0.00
				,0.00
				,[QtyCommitted]
				,[QtyPicked]
				,[ManualReplaceCost]
				,[UnitCost]
				,[LastCostSold]
				,[MarketCost]
				,[RetailSellPrice]
				,[RecordActiveInd]
				,@runDt --[RecordInsDt]
				,@runDt --[RecordUpdDt]
				,@ServerExecutionID --[InsExecutionId],
				,@ServerExecutionID --[UpdExecutionId]
				);

					------ the end of the merge statement	

			/***********************************************************************************
					Deactive Records for Converted Locations showing Inventory for Online
			***********************************************************************************/

			UPDATE li
			SET RecordActiveInd = 0
			from Dart_DS.dbo.LocationInventory li
			JOIN Dart_DS.dbo.SourceSystem ss on li.SrcSysBusinessId = ss.SrcSysBusinessId
				AND ss.SourceTopic = 'ERP'
			WHERE li.LocBusinessId IN (	select l.LocbusinessId 
										from Dart_DS.dbo.LocationInventory li 
										JOIN Dart_DS.dbo.SourceSystem ss on li.SrcSysBusinessId = ss.SrcSysBusinessId 
											AND ss.SourceTopic = 'ONL'
										JOIN Dart_DS.dbo.Location l on li.LocBusinessId = l.LocBusinessId
											AND l.LocOLConversionDt IS NOT NULL
									  )
				AND li.RecordActiveInd = 1;

			/***********************************************************************************
					Move Historical data to LocationInventoryHist
					where RecordActiveInd = 1
			***********************************************************************************/

			INSERT INTO [dbo].[LocationInventoryHist]
						(
						[LocBusinessId]
						,[ProductBusinessId]
						,[SrcSysBusinessId]
						,[StartDt]
						,[EndDt]
						,[UnitCost]
						,[QtyOnHand]
						,[QtyOnOrder]
						,[QtyOnOrderHold]
						,[QtyAllocated]
						,[RetailSellPrice]
						,[LastCostSold]
						,[MarketCost]
						,[LinePoint]
						,[MinOrderPoint]
						,[MaxOrderPoint]
						,[QtyCommitted]
						,[QtyPicked]
						,[QtyOnWorkOrder]
						,[QtyTransferOut]
						,[QtyTransferIn]
						,[QtyCompOnSO]
						,[QtyCompOnPT]
						,[AutoReplaceCost]
						,[ManualReplaceCost]
						,[ManualReplaceExpDt]
						,[DeplMrkUpPct]
						,[QtyToCost]
						,[LocStat]
						,[ReOrdQty]
						,[EstDt]
						,[LstSalDt]
						,[LstRecDt]
						,[RecordInsDt]
						,[RecordUpdDt]
						,[InsExecutionId]
						,[UpdExecutionId]
						)
					SELECT
						li.[LocBusinessId]
						,li.[ProductBusinessId]
						,li.[SrcSysBusinessId]
						,li.[StartDt]
						,li.[EndDt]
						,li.[UnitCost]
						,li.[QtyOnHand]
						,li.[QtyOnOrder]
						,li.[QtyOnOrderHold]
						,li.[QtyAllocated]
						,li.[RetailSellPrice]
						,li.[LastCostSold]
						,li.[MarketCost]
						,li.[LinePoint]
						,li.[MinOrderPoint]
						,li.[MaxOrderPoint]
						,li.[QtyCommitted]
						,li.[QtyPicked]
						,li.[QtyOnWorkOrder]
						,li.[QtyTransferOut]
						,li.[QtyTransferIn]
						,li.[QtyCompOnSO]
						,li.[QtyCompOnPT]
						,li.[AutoReplaceCost]
						,li.[ManualReplaceCost]
						,li.[ManualReplaceExpDt]
						,li.[DeplMrkUpPct]
						,li.[QtyToCost]
						,li.[LocStat]
						,li.[ReOrdQty]
						,li.[EstDt]
						,li.[LstSalDt]
						,li.[LstRecDt]
						,@runDt
						,@runDt
						,@ServerExecutionID
						,@ServerExecutionID
				FROM dbo.LocationInventory li
				JOIN dbo.SourceSystem ss ON li.SrcSysBusinessId = ss.SrcSysBusinessId
					AND ss.SourceTopic = 'ERP'
				WHERE li.RecordActiveInd = 0;

				DELETE li
				FROM dbo.LocationInventory li
				JOIN dbo.SourceSystem ss ON li.SrcSysBusinessId = ss.SrcSysBusinessId
					AND ss.SourceTopic = 'ERP'
				WHERE li.RecordActiveInd = 0;
			
		END TRY

		BEGIN CATCH  
                
			PRINT ERROR_MESSAGE();
			PRINT 'Unhandled error in stored procedure'

			-- INSERT Stored Proc Error into Dart_AU.dbo.ErrorRows_XML

			IF  LEN(ERROR_MESSAGE()) > 0

			DECLARE @ErrorMessage VARCHAR(1000) = (SELECT  CONCAT(@@ERROR,': ',ERROR_MESSAGE()));

			BEGIN

			EXEC [dbo].[uspMergeErrorInsert] @runDt , @spname, @PackageName, @ErrorMessage

			END

		END CATCH

		-- *************************
		-- BEGIN FINALLY
		-- *************************
			IF (XACT_STATE()) = 1
			BEGIN
				COMMIT TRANSACTION;

			END

			IF (XACT_STATE()) = -1
			BEGIN
				ROLLBACK TRANSACTION;
			END

			SET @errCode = @@ERROR;

			END  -- CREATE PROCEDURE
