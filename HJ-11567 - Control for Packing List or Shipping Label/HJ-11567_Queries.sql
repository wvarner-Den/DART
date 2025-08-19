SELECT TOP (1000) *
  FROM [dbo].[t_order_message]
  {"json":{"FuncId":"IIB","SndSys":"HIJUMP","SndRcv":"RCV","Interface":"RCVSOU","Reason":"WMSSTS","TrnKey":"891526453","Files":[{"FileName":"ORDSHP","Fields":[{"FieldName":"SLSORDID","FieldValue":"84589341","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":""},{"FieldName":"ORDSTS","FieldValue":"RAS","RecBreak":""},{"FieldName":"PRMSHPDT","FieldValue":"20250411","RecBreak":""},{"FieldName":"EDTRNID","FieldValue":"","RecBreak":""},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":"E"}]}]}}
  {"SalesOrderResponse":{"Status":"Request received and it is being processed"}}
  https://azapiprod.performance.pfgc.com:9443/pfg/apis/sales-ORDER/submit

SELECT TOP 100 * FROM [dbo].[t_customer_message] WITH (NOLOCK)


SELECT message_type,  * 
FROM [dbo].[t_import_message] WITH (NOLOCK) 
WHERE 1=1 
AND message_type = N'MSTCTM'
AND import_date BETWEEN '2025-06-29' AND '2025-07-01'
AND import_message LIKE '%CMNATL%'
--AND import_message LIKE '%Insert%'
AND import_message LIKE '%GMPLFL%'
	OR import_message LIKE '%"GMSLFL":"Y"'
	OR import_message LIKE '%GMSRCD%'
ORDER BY import_date desc

--{"definitions":{"GeminiInterface":{"InterfaceName":"MSTCTM","TargetSystem":"HighJump","ReasonCode":"NATIONAL","InsUpdDlt":"Insert","CMNATL":{"STEREFDS":"8218","SPNMDS":"Snackshop.com","ORDPRINB":"0","INDCTNFL":"","LBLPCKFL":"","PALTZFL":"","PALPCKFL":"","DOCLSTCD":"","PCKATRCD":"","CTNLSTCD":"","BOLSVACD":"","PIKTYPCD":"","CNRMAXWT":"0.00","UC128FCD":"","PIKSEPFL":"","CMDLSMFL":"","UC128LCD":"","ALMRORFL":"","CMSHCTCD":"","UCAPFMCD":"","PPCFRMCD":"","CPUPONFL":"","OTCNMTFL":"","PKEDRQFL":"N","RTIMRPFL":"","CMDFGPNM":"","MSTFILFL":"","PPOVFL":"","OVRADRFL":"","XIHJCD":""}}}}
SELECT TOP 100 * FROM  [dbo].[t_customer_message] cmsg WITH (NOLOCK) WHERE 1=1 AND type = 'CMNATL'
-- modified
--{"definitions":{"GeminiInterface":{"InterfaceName":"MSTCTM","TargetSystem":"HighJump","ReasonCode":"NATIONAL","InsUpdDlt":"Insert","CMNATL":{"STEREFDS":"","SPNMDS":"","ORDPRINB":"","INDCTNFL":"","LBLPCKFL":"","PALTZFL":"","PALPCKFL":"","DOCLSTCD":"","PCKATRCD":"","CTNLSTCD":"","BOLSVACD":"","PIKTYPCD":"","CNRMAXWT":"","UC128FCD":"","PIKSEPFL":"","CMDLSMFL":"","UC128LCD":"","ALMRORFL":"","CMSHCTCD":"","UCAPFMCD":"","PPCFRMCD":"","CPUPONFL":"","OTCNMTFL":"","PKEDRQFL":"","RTIMRPFL":"","CMDFGPNM":"","MSTFILFL":"","PPOVFL":"","OVRADRFL":"","GMPLFL":"","GMSLFL":"","GMSRCD":"","XIHJCD":""}}}}
-- Actual 


{"GeminiInterface":{"InterfaceName":"MSTCTM","TargetSystem":"HighJump","CMSHIP":[],"CMNATL":[{"messageTimeStamp":"20250630 12:26:48","InsUpdDlt":"Update","STEREFDS":"1008","SPNMDS":"DECA School Contract","ORDPRINB":"0","INDCTNFL":"","LBLPCKFL":"","PALTZFL":"","PALPCKFL":"","DOCLSTCD":"","PCKATRCD":"","CTNLSTCD":"","BOLSVACD":"","PIKTYPCD":"","CNRMAXWT":"0","UC128FCD":"","PIKSEPFL":"","CMDLSMFL":"","UC128LCD":"","ALMRORFL":"","CMSHCTCD":"","UCAPFMCD":"","PPCFRMCD":"","CPUPONFL":"","OTCNMTFL":"","PKEDRQFL":"","RTIMRPFL":"","CMDFGPNM":"","MSTFILFL":"","PPOVFL":"","OVRADRFL":"","XIHJCD":"","PPSCLCD":"","CNCTLVCD":"","PRPKLSFL":"","GMPLFL":"Y","GMSLFL":"N","GMSRCD":"ITM"}]}}
{"GeminiInterface":{"InterfaceName":"MSTCTM","TargetSystem":"HighJump","CMSHIP":[],"CMNATL":[{"messageTimeStamp":"20250630 12:27:59","InsUpdDlt":"Update","STEREFDS":"1009","SPNMDS":"Rose Vending","ORDPRINB":"0","INDCTNFL":"","LBLPCKFL":"","PALTZFL":"","PALPCKFL":"","DOCLSTCD":"","PCKATRCD":"","CTNLSTCD":"","BOLSVACD":"","PIKTYPCD":"","CNRMAXWT":"0","UC128FCD":"","PIKSEPFL":"","CMDLSMFL":"","UC128LCD":"","ALMRORFL":"","CMSHCTCD":"","UCAPFMCD":"","PPCFRMCD":"","CPUPONFL":"","OTCNMTFL":"","PKEDRQFL":"","RTIMRPFL":"","CMDFGPNM":"","MSTFILFL":"","PPOVFL":"","OVRADRFL":"","XIHJCD":"","PPSCLCD":"","CNCTLVCD":"","PRPKLSFL":"","GMPLFL":"","GMSLFL":"Y","GMSRCD":"HDR"}]}}

USE [AAD]
GO

INSERT INTO SELECT FROM [AZEVIHJMSQLWD02].[AAD].[dbo].[t_import_message] WITH (NOLOCK)
           ([status]
           ,[import_message]
           ,[import_date]
           ,[host_group_id]
           ,[error_msg]
           ,[processed_time]
           ,[message_type]
           ,[reason_code]
           ,[start_process_time]
           ,[control_number])
     VALUES
           (<status, nvarchar(1),>
           ,<import_message, nvarchar(max),>
           ,<import_date, datetime,>
           ,<host_group_id, nvarchar(36),>
           ,<error_msg, nvarchar(250),>
           ,<processed_time, datetime,>
           ,<message_type, nvarchar(100),>
           ,<reason_code, nvarchar(100),>
           ,<start_process_time, datetime,>
           ,<control_number, nvarchar(50),>)
GO
-- DEV import_msg_id 
-- 8897905
-- 8897906

SELECT TOP 10 * 
FROM [dbo].[t_import_message] WITH (NOLOCK) 
WHERE 1=1 
--AND status <> 'P' AND status <> 'E'
--DEV
--AND [import_date] BETWEEN  CAST('2025-06-30 10:26:00.000' AS DATETIME2) AND CAST('2025-06-30 10:29:00.000' AS DATETIME2)
--UAT
--AND import_msg_id IN ('116471541','116471542')
--DEV
AND import_msg_id IN ('8897905','8897906')

SELECT TOP 10 * 
FROM [dbo].[t_import_message] WITH (NOLOCK) 
WHERE 1=1 
AND status = 'N' 
AND status <> 'P' AND status <> 'I'

BEGIN TRAN 
UPDATE msg
SET status = 'N'
	, error_msg = NULL
	, msg.processed_time = NULL
	, msg.start_process_time = NULL 

FROM dbo.t_import_message msg WITH (NOLOCK)
WHERE 1=1 
AND import_msg_id IN ('8897905','8897906')

--EXEC usp_alr_process_batch_customer_BMV

--EXEC usp_alr_process_master_customer_BMV


BEGIN TRAN
	DECLARE @json NVARCHAR(MAX) = 
		'{"GeminiInterface":{"InterfaceName":"MSTCTM","TargetSystem":"HighJump","CMSHIP":[],"CMNATL":[{"messageTimeStamp":"20250630 12:26:48","InsUpdDlt":"Update","STEREFDS":"1008","SPNMDS":"DECA School Contract","ORDPRINB":"0","INDCTNFL":"","LBLPCKFL":"","PALTZFL":"","PALPCKFL":"","DOCLSTCD":"","PCKATRCD":"","CTNLSTCD":"","BOLSVACD":"","PIKTYPCD":"","CNRMAXWT":"0","UC128FCD":"","PIKSEPFL":"","CMDLSMFL":"","UC128LCD":"","ALMRORFL":"","CMSHCTCD":"","UCAPFMCD":"","PPCFRMCD":"","CPUPONFL":"","OTCNMTFL":"","PKEDRQFL":"","RTIMRPFL":"","CMDFGPNM":"","MSTFILFL":"","PPOVFL":"","OVRADRFL":"","XIHJCD":"","PPSCLCD":"","CNCTLVCD":"","PRPKLSFL":"","GMPLFL":"Y","GMSLFL":"N","GMSRCD":"ITM"}]}}'

	--'{ "wh_id" : "DE" }'

	EXEC [usp_alr_process_master_customer_BMV]
			@in_import_id = 1
		,	@in_json = @json
		,	@in_debug = 1

ROLLBACK TRAN 

BEGIN TRAN
	DECLARE @json NVARCHAR(MAX) = 
	'{"GeminiInterface":{"InterfaceName":"MSTCTM","TargetSystem":"HighJump","CMSHIP":[],"CMNATL":[{"messageTimeStamp":"20250630 12:26:48","InsUpdDlt":"Update","STEREFDS":"1008","SPNMDS":"DECA School Contract","ORDPRINB":"0","INDCTNFL":"","LBLPCKFL":"","PALTZFL":"","PALPCKFL":"","DOCLSTCD":"","PCKATRCD":"","CTNLSTCD":"","BOLSVACD":"","PIKTYPCD":"","CNRMAXWT":"0","UC128FCD":"","PIKSEPFL":"","CMDLSMFL":"","UC128LCD":"","ALMRORFL":"","CMSHCTCD":"","UCAPFMCD":"","PPCFRMCD":"","CPUPONFL":"","OTCNMTFL":"","PKEDRQFL":"","RTIMRPFL":"","CMDFGPNM":"","MSTFILFL":"","PPOVFL":"","OVRADRFL":"","XIHJCD":"","PPSCLCD":"","CNCTLVCD":"","PRPKLSFL":"","GMPLFL":"Y","GMSLFL":"N","GMSRCD":"ITM"}]}}'

	EXEC [usp_alr_process_batch_customer_BMV]
			@in_import_id = 1
		,	@in_json = @json
		,	@in_debug = 1

ROLLBACK TRAN

ROLLBACK TRAN


ROLLBACK TRAN 
-- COMMIT TRAN 

ALTER TABLE [dbo].[t_customer_national]
ALTER COLUMN [packing_list_gift_message_flag] NVARCHAR(1) NULL
GO

ALTER TABLE [dbo].[t_customer_national]
ALTER COLUMN [shipping_label_gift_message_flag] NVARCHAR(1) NULL