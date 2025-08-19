/*
Setup imports with the following:
1. Missing Ship info - usp_alr_process_recbreak_sales_order line 1947
2. Missing Item master - usp_alr_process_recbreak_sales_order Line 2182
3. Order released in Gemini - usp_alr_process_recbreak_sales_order -- 
4. No matching order in t_order to update - usp_alr_process_recbreak_sales_order_header
5. No PO in t_po_master to update - usp_alr_process_recbreak_po_header 
6. Invalid reason code (Sales Order and PO) -
7. Duplicate vendor code - usp_alr_process_master_vendor

*/

SET QUOTED_IDENTIFIER ON;  

select top 10 * from t_import_message where reason_code like 'ORDRLS' order by import_date desc

select * from t_import_message where import_msg_id ='39542'
--BEGIN TRAN
USE AAD 
Select top 100 * 
from t_import_message
where error_msg <> ''
AND reason_code in 
('RCPRVS', 'RCPCNL', 'EXRCDT', 'RCPVOC','RCPCER')
AND 


--Select top 100 * 
--from t_vendor v
--WHERE v.vendor_code like '179210' 


DECLARE @wh NVARCHAR(10) = N'DE'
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
    , @debug INT = 1
BEGIN TRAN
	-- Original  '{"GeminiInterface":{"InterfaceName":"MSTSUP","TargetSystem":"Highjump","ReasonCode":"Master","InsUpdDel":"Update"},"PRSUPL":{"SUPID":"    179210","SUPNMDS":"BAY VALLEY FOODS LLC","SUPADRNB":"0","SUPARMNB":"1","SUPSTSCD":"ATV","PRNGINFL":"","PROVRCFL":"","SUEDMTCD":"","SULTMTCD":"","SUEDVLFL":"","SULTVLFL":"","SUQTVLFL":""}}'

	DECLARE @json NVARCHAR(MAX) = '{"GeminiInterface":{"InterfaceName":"MSTSUP","TargetSystem":"Highjump","ReasonCode":"Master","InsUpdDel":"Insert"},"PRSUPL":{"SUPID":"    179210","SUPNMDS":"BAY VALLEY FOODS LLC","SUPADRNB":"0","SUPARMNB":"1","SUPSTSCD":"ATV","PRNGINFL":"","PROVRCFL":"","SUEDMTCD":"","SULTMTCD":"","SUEDVLFL":"","SULTVLFL":"","SUQTVLFL":""}}'

	EXEC [usp_alr_process_master_vendor]
			@in_import_id = 1
		,	@in_json = @json
		,	@in_debug = 1

Select [import_msg_id], [status], [import_message], [error_msg], * 
from t_import_message
where 1=1
AND status = 'E'
AND error_msg <> ''
--AND import_message like '%88891114%'
ORDER BY import_date DESC

Select * 
from t_import_message
where 1=1
AND status = 'E'
AND error_msg Like  'Order already Released (REL) from Gemini'
--AND import_message like '%88891114%'
ORDER BY import_date DESC

search 'Order already Released'


ROLLBACK TRAN

--BEGIN TRAN
--	DECLARE @json NVARCHAR(MAX) = '{
--										"wh_id" : "01"
--									 }'

--	EXEC [usp_alr_process_recbreak_po_header]
--			@in_import_id = 1
--		,	@in_json = @json
--		,	@in_debug = 1

--ROLLBACK TRAN

SELECT * 
FROM t_import_message
where import_message like '%02409489%'

reason_code in 
('RCPRVS', 'RCPCNL', 'EXRCDT', 'RCPVOC','RCPCER')

Select * 
from t_import_message
where 1=1
AND [status] = 'E'
--AND reason_code in ('RCPRVS', 'RCPCNL', 'EXRCDT', 'RCPVOC','RCPCER')
--AND import_msg_id = 113093288 
AND import_date >= '2024-11-01'
AND error_msg like 'released'
ORDER BY import_date DESC

BEGIN TRAN
	--DECLARE @json NVARCHAR(MAX) = '{"GeminiInterface":{"FuncId":"XS003E8","SndSys":"Gemini","SndRcv":"SND","InterfaceName":"SNDRCP","Reason":"RCPRVS","TrnKey":70663489,"Files":[{"FileName":"RCPHDR","Fields":[{"FieldName":"RCPID","FieldValue":"88912286","RecBreak":"S"},{"FieldName":"RCPSQNB","FieldValue":"00","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"KC","RecBreak":" "},{"FieldName":"RCTTYP","FieldValue":"P","RecBreak":" "},{"FieldName":"RCPSTS","FieldValue":"R","RecBreak":" "},{"FieldName":"ORIGID","FieldValue":"  541520","RecBreak":" "},{"FieldName":"SVIACD","FieldValue":"PPD","RecBreak":" "},{"FieldName":"CRTDT","FieldValue":"20241206","RecBreak":" "},{"FieldName":"EXPRCDT","FieldValue":"20241220","RecBreak":" "},{"FieldName":"ICOPOFL","FieldValue":"Y","RecBreak":" "},{"FieldName":"VOCFL","FieldValue":"","RecBreak":" "},{"FieldName":"XRPOID","FieldValue":"","RecBreak":"E"}]}]}}'

	select Distinct  * from t_import_message where error_msg LIKE 'Order already%'order by import_date desc
	
	--reason_code like 'RCPRVS' and import_msg_id = '113093288' order by import_date desc
	--
	INSERT INTO t_import_message ([status],[import_message], [import_date], [host_group_id], [message_type], [reason_code])
	Values( N'N'
	, N'{"GeminiInterface":{"FuncId":"XS005E8   ","SndSys":"Gemini","SndRcv":"SND","InterfaceName":"SNDSOU","Reason":"ORDCMP","TrnKey":70662933,"Files":[{"FileName":"ORDSHP","Fields":[{"FieldName":"SLSORDID","FieldValue":"88903203","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"DE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"ORDDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"PRMSHPDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"RTEID","FieldValue":"8888888888","RecBreak":" "},{"FieldName":"RTEDS","FieldValue":"Will Call Customers","RecBreak":" "},{"FieldName":"STOPNB","FieldValue":"1","RecBreak":" "},{"FieldName":"SHPSTS","FieldValue":"OPN","RecBreak":" "},{"FieldName":"CTMSHIID","FieldValue":"123","RecBreak":" "},{"FieldName":"CRTDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"CTMPOID","FieldValue":"test","RecBreak":" "},{"FieldName":"CLSRTEFL","FieldValue":"N","RecBreak":" "},{"FieldName":"DVYDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"EARDVYTM","FieldValue":"00:00","RecBreak":" "},{"FieldName":"LATDVYTM","FieldValue":"00:00","RecBreak":" "},{"FieldName":"ARTRMCD","FieldValue":"015","RecBreak":" "},{"FieldName":"ARTRMDS","FieldValue":"Net 31 Days","RecBreak":" "},{"FieldName":"SHPSORCD","FieldValue":"PHO","RecBreak":" "},{"FieldName":"ASNRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"EOEXORID","FieldValue":"","RecBreak":" "},{"FieldName":"FRTCHGFL","FieldValue":"","RecBreak":" "},{"FieldName":"PROMOID1","FieldValue":"0","RecBreak":" "},{"FieldName":"PROMOID2","FieldValue":"0","RecBreak":" "},{"FieldName":"PROMOID3","FieldValue":"0","RecBreak":" "},{"FieldName":"SHPPRVCD","FieldValue":"UPS","RecBreak":" "},{"FieldName":"SHPSRVCD","FieldValue":"GND","RecBreak":" "},{"FieldName":"SHPPCKCD","FieldValue":"CP","RecBreak":" "},{"FieldName":"SHPPAYCD","FieldValue":"SHP","RecBreak":" "},{"FieldName":"SHPRESFL","FieldValue":"","RecBreak":" "},{"FieldName":"SHPSIGFL","FieldValue":"","RecBreak":" "},{"FieldName":"SHPACTID","FieldValue":"","RecBreak":" "},{"FieldName":"TPCMNMDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSACNDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD1DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD2DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD3DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPCTRYCD","FieldValue":"","RecBreak":" "},{"FieldName":"TPCTYDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSTCD","FieldValue":"","RecBreak":" "},{"FieldName":"TPZPDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSPSAPH","FieldValue":"0000000000","RecBreak":" "},{"FieldName":"TPFXPH","FieldValue":"","RecBreak":" "},{"FieldName":"OVSHFMDS","FieldValue":"Nassau Candy","RecBreak":" "},{"FieldName":"FSHPRTAID","FieldValue":"VISTAR","RecBreak":" "},{"FieldName":"CSGBLFL","FieldValue":"","RecBreak":" "},{"FieldName":"CSGBLCD","FieldValue":"","RecBreak":" "},{"FieldName":"CGADRDS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD1DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD2DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD3DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTYDS","FieldValue":"","RecBreak":" "},{"FieldName":"CSGSTCD","FieldValue":"","RecBreak":" "},{"FieldName":"CSGZPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTRYCD","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTRYDS","FieldValue":"","RecBreak":" "},{"FieldName":"EOSDSTDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"EOSDENDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"EOSDDTCD","FieldValue":"DVY","RecBreak":" "},{"FieldName":"EOSDRMCD","FieldValue":"FWD","RecBreak":" "},{"FieldName":"IGSHINFFL","FieldValue":"N","RecBreak":" "},{"FieldName":"TOTLINORD","FieldValue":"0000","RecBreak":" "},{"FieldName":"TOTLINACP","FieldValue":"0000","RecBreak":" "},{"FieldName":"TOTQTYORD","FieldValue":"00000000000","RecBreak":" "},{"FieldName":"TOTQTYACP","FieldValue":"00000000000","RecBreak":" "},{"FieldName":"IVCTOTAM","FieldValue":"000035473","RecBreak":" "},{"FieldName":"SHTAXAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SHPTOATTN","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTONM","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOAD1","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOAD2","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOAD3","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOCTY","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOST","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOZP","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOCN","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOPH","FieldValue":"0000000000","RecBreak":" "},{"FieldName":"CMRQCNDT","FieldValue":"00000000","RecBreak":" "},{"FieldName":"CMRQDVDT","FieldValue":"00000000","RecBreak":"E"}]},{"FileName":"DELADR","Fields":[{"FieldName":"SLSORDID","FieldValue":"88903203","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"DE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"CTMNAM","FieldValue":"CANTEEN\/COLO SPGS\/5056","RecBreak":" "},{"FieldName":"ADRNUM","FieldValue":"6721","RecBreak":" "},{"FieldName":"ADRLN1","FieldValue":"York St","RecBreak":" "},{"FieldName":"ADRLN2","FieldValue":"","RecBreak":" "},{"FieldName":"ADRLN3","FieldValue":"","RecBreak":" "},{"FieldName":"CITY","FieldValue":"Denver","RecBreak":" "},{"FieldName":"STCD","FieldValue":"CO","RecBreak":" "},{"FieldName":"ZIPCD","FieldValue":"80229","RecBreak":" "},{"FieldName":"COUNTRY","FieldValue":"USA","RecBreak":"E"}]},{"FileName":"ORDLIN","Fields":[{"FieldName":"SLSORDID","FieldValue":"88903203","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"DE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"OPN","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0001","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"MMM01162","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"0000360","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000360","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"CS","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"01162","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"040000001621","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"354.73","RecBreak":" "},{"FieldName":"OPETPRAM","FieldValue":"354.73","RecBreak":"E"}]}]}}'
	, Getdate()
	, NewID()
	, N'SNDSOU'	
	, N'ORDCMP'
	)
	UPDATE  t_import_message 
	SET status = 'N'


	--{"GeminiInterface":{"FuncId":"XS005E8   ","SndSys":"Gemini","SndRcv":"SND","InterfaceName":"SNDSOU","Reason":"ORDCMP","TrnKey":70662933,"Files":[{"FileName":"ORDSHP","Fields":[{"FieldName":"SLSORDID","FieldValue":"88903203","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"DE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"ORDDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"PRMSHPDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"RTEID","FieldValue":"8888888888","RecBreak":" "},{"FieldName":"RTEDS","FieldValue":"Will Call Customers","RecBreak":" "},{"FieldName":"STOPNB","FieldValue":"1","RecBreak":" "},{"FieldName":"SHPSTS","FieldValue":"OPN","RecBreak":" "},{"FieldName":"CTMSHIID","FieldValue":"123","RecBreak":" "},{"FieldName":"CRTDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"CTMPOID","FieldValue":"test","RecBreak":" "},{"FieldName":"CLSRTEFL","FieldValue":"N","RecBreak":" "},{"FieldName":"DVYDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"EARDVYTM","FieldValue":"00:00","RecBreak":" "},{"FieldName":"LATDVYTM","FieldValue":"00:00","RecBreak":" "},{"FieldName":"ARTRMCD","FieldValue":"015","RecBreak":" "},{"FieldName":"ARTRMDS","FieldValue":"Net 31 Days","RecBreak":" "},{"FieldName":"SHPSORCD","FieldValue":"PHO","RecBreak":" "},{"FieldName":"ASNRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"EOEXORID","FieldValue":"","RecBreak":" "},{"FieldName":"FRTCHGFL","FieldValue":"","RecBreak":" "},{"FieldName":"PROMOID1","FieldValue":"0","RecBreak":" "},{"FieldName":"PROMOID2","FieldValue":"0","RecBreak":" "},{"FieldName":"PROMOID3","FieldValue":"0","RecBreak":" "},{"FieldName":"SHPPRVCD","FieldValue":"UPS","RecBreak":" "},{"FieldName":"SHPSRVCD","FieldValue":"GND","RecBreak":" "},{"FieldName":"SHPPCKCD","FieldValue":"CP","RecBreak":" "},{"FieldName":"SHPPAYCD","FieldValue":"SHP","RecBreak":" "},{"FieldName":"SHPRESFL","FieldValue":"","RecBreak":" "},{"FieldName":"SHPSIGFL","FieldValue":"","RecBreak":" "},{"FieldName":"SHPACTID","FieldValue":"","RecBreak":" "},{"FieldName":"TPCMNMDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSACNDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD1DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD2DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD3DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPCTRYCD","FieldValue":"","RecBreak":" "},{"FieldName":"TPCTYDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSTCD","FieldValue":"","RecBreak":" "},{"FieldName":"TPZPDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSPSAPH","FieldValue":"0000000000","RecBreak":" "},{"FieldName":"TPFXPH","FieldValue":"","RecBreak":" "},{"FieldName":"OVSHFMDS","FieldValue":"Nassau Candy","RecBreak":" "},{"FieldName":"FSHPRTAID","FieldValue":"VISTAR","RecBreak":" "},{"FieldName":"CSGBLFL","FieldValue":"","RecBreak":" "},{"FieldName":"CSGBLCD","FieldValue":"","RecBreak":" "},{"FieldName":"CGADRDS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD1DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD2DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD3DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTYDS","FieldValue":"","RecBreak":" "},{"FieldName":"CSGSTCD","FieldValue":"","RecBreak":" "},{"FieldName":"CSGZPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTRYCD","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTRYDS","FieldValue":"","RecBreak":" "},{"FieldName":"EOSDSTDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"EOSDENDT","FieldValue":"20231006","RecBreak":" "},{"FieldName":"EOSDDTCD","FieldValue":"DVY","RecBreak":" "},{"FieldName":"EOSDRMCD","FieldValue":"FWD","RecBreak":" "},{"FieldName":"IGSHINFFL","FieldValue":"N","RecBreak":" "},{"FieldName":"TOTLINORD","FieldValue":"0000","RecBreak":" "},{"FieldName":"TOTLINACP","FieldValue":"0000","RecBreak":" "},{"FieldName":"TOTQTYORD","FieldValue":"00000000000","RecBreak":" "},{"FieldName":"TOTQTYACP","FieldValue":"00000000000","RecBreak":" "},{"FieldName":"IVCTOTAM","FieldValue":"000035473","RecBreak":" "},{"FieldName":"SHTAXAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SHPTOATTN","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTONM","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOAD1","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOAD2","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOAD3","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOCTY","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOST","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOZP","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOCN","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOPH","FieldValue":"0000000000","RecBreak":" "},{"FieldName":"CMRQCNDT","FieldValue":"00000000","RecBreak":" "},{"FieldName":"CMRQDVDT","FieldValue":"00000000","RecBreak":"E"}]},{"FileName":"DELADR","Fields":[{"FieldName":"SLSORDID","FieldValue":"88903203","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"DE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"CTMNAM","FieldValue":"CANTEEN\/COLO SPGS\/5056","RecBreak":" "},{"FieldName":"ADRNUM","FieldValue":"6721","RecBreak":" "},{"FieldName":"ADRLN1","FieldValue":"York St","RecBreak":" "},{"FieldName":"ADRLN2","FieldValue":"","RecBreak":" "},{"FieldName":"ADRLN3","FieldValue":"","RecBreak":" "},{"FieldName":"CITY","FieldValue":"Denver","RecBreak":" "},{"FieldName":"STCD","FieldValue":"CO","RecBreak":" "},{"FieldName":"ZIPCD","FieldValue":"80229","RecBreak":" "},{"FieldName":"COUNTRY","FieldValue":"USA","RecBreak":"E"}]},{"FileName":"ORDLIN","Fields":[{"FieldName":"SLSORDID","FieldValue":"88903203","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"DE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"OPN","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0001","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"MMM01162","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"0000360","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000360","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"CS","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"01162","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"040000001621","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"354.73","RecBreak":" "},{"FieldName":"OPETPRAM","FieldValue":"354.73","RecBreak":"E"}]}]}}

	EXEC [usp_alr_process_import_message]

	SELECT * FROM t_import_message
	SELECT * FROM t_al_host_order_master
	SELECT * FROM t_al_host_order_detail
ROLLBACK TRAN



--BEGIN TRAN
--DECLARE @json NVARCHAR(MAX) = '{"GeminiInterface":{"FuncId":"XS003E8","SndSys":"Gemini","SndRcv":"SND","InterfaceName":"SNDRCP","Reason":"RCPRVS","TrnKey":70663489,"Files":[{"FileName":"RCPHDR","Fields":[{"FieldName":"RCPID","FieldValue":"88912286","RecBreak":"S"},{"FieldName":"RCPSQNB","FieldValue":"00","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"KC","RecBreak":" "},{"FieldName":"RCTTYP","FieldValue":"P","RecBreak":" "},{"FieldName":"RCPSTS","FieldValue":"R","RecBreak":" "},{"FieldName":"ORIGID","FieldValue":"  541520","RecBreak":" "},{"FieldName":"SVIACD","FieldValue":"PPD","RecBreak":" "},{"FieldName":"CRTDT","FieldValue":"20241206","RecBreak":" "},{"FieldName":"EXPRCDT","FieldValue":"20241220","RecBreak":" "},{"FieldName":"ICOPOFL","FieldValue":"Y","RecBreak":" "},{"FieldName":"VOCFL","FieldValue":"","RecBreak":" "},{"FieldName":"XRPOID","FieldValue":"","RecBreak":"E"}]}]}}'

--	EXEC [usp_alr_process_recbreak_po_header]
--			@in_import_id = 1
--		,	@in_json = @json
--		,	@in_debug = 1

--ROLLBACK TRAN

SELECT * 
from t_import_message 
--WHERE error_msg like 'Order already%'
where import_message like '%SLSORDID%' ORDER by import_date DESC

BEGIN TRAN
	DECLARE @json NVARCHAR(MAX) = '{
										"wh_id" : "01"
	--SLSORDID								 }'
--{"GeminiInterface":{"FuncId":"XS005E1   ","SndSys":"Gemini","SndRcv":"SND","Interface":"SNDSO ","Reason":"ORDCMP","TrnKey":301781,"Files":[{"FileName":"ORDSHP    ","Fields":[{"FieldName":"SLSORDID","FieldValue":"02409489","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"DE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"ORDDT","FieldValue":"20191112","RecBreak":" "},{"FieldName":"PRMSHPDT","FieldValue":"20191113","RecBreak":" "},{"FieldName":"RTEID","FieldValue":"900402","RecBreak":" "},{"FieldName":"RTEDS","FieldValue":"DENVER\/LAKEWOOD","RecBreak":" "},{"FieldName":"STOPNB","FieldValue":"0","RecBreak":" "},{"FieldName":"SHPSTS","FieldValue":"OPN","RecBreak":" "},{"FieldName":"CTMSHIID","FieldValue":"123","RecBreak":" "},{"FieldName":"CRTDT","FieldValue":"20191112","RecBreak":" "},{"FieldName":"CTMPOID","FieldValue":"TEST","RecBreak":" "},{"FieldName":"CLSRTEFL","FieldValue":"N","RecBreak":" "},{"FieldName":"DVYDT","FieldValue":"20191113","RecBreak":" "},{"FieldName":"EARDVYTM","FieldValue":"06:00","RecBreak":" "},{"FieldName":"LATDVYTM","FieldValue":"23:00","RecBreak":"E"}]},{"FileName":"DELADR    ","Fields":[{"FieldName":"SLSORDID","FieldValue":"02409489","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"DE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"CTMNAM","FieldValue":"Canteen\/Colo Spgs\/5056C","RecBreak":" "},{"FieldName":"ADRNUM","FieldValue":"50141","RecBreak":" "},{"FieldName":"ADRLN1","FieldValue":"Daniel St","RecBreak":" "},{"FieldName":"ADRLN2","FieldValue":"Laurel","RecBreak":" "},{"FieldName":"ADRLN3","FieldValue":"","RecBreak":" "},{"FieldName":"CITY","FieldValue":"Denver","RecBreak":" "},{"FieldName":"STCD","FieldValue":"CO","RecBreak":" "},{"FieldName":"ZIPCD","FieldValue":"80200","RecBreak":" "},{"FieldName":"COUNTRY","FieldValue":"USA","RecBreak":"E"}]},{"FileName":"ORDLIN    ","Fields":[{"FieldName":"SLSORDID","FieldValue":"02409489","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"DE","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0001","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"MMM01162","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00360","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000360","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"CS","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"01162","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":"E"}]}]}}
	EXEC [usp_alr_process_recbreak_sales_order]
			@in_import_id = 1
		,	@in_json = @json
		,	@in_debug = 1

ROLLBACK TRAN

--UAT
--BEGIN TRAN
--	select * from t_import_message WHERE import_msg_id = '113093223'
--	UPDATE t_import_message SET status = 'N', error_msg = NULL WHERE import_msg_id = '113093223'
--	select * from t_import_message WHERE import_msg_id = '113093223'
	
--	EXEC usp_alr_process_import_message 1

--	select * from t_import_message WHERE import_msg_id = '113093223'

--	SELECT * FROM t_order WITH (NOLOCK) WHERE wh_id = 'DE' AND order_number = '88903203.01'--'02409204'
--	SELECT * FROM t_order_detail WITH (NOLOCK) WHERE wh_id = 'DE' AND order_number =  '88903203.01'--'02409204'

--ROLLBACK TRAN


BEGIN TRAN
	--161783322
	--select * from t_import_message 
	--WHERE 1=1 
	--AND reason_code LIKE 'ORDRLS'
	--AND import_msg_id = '113093782'
	--AND import_date > 2024-12-01
	--ORDER BY import_date DESC
	--AND error_msg like '%already Released%'
	
	UPDATE t_import_message SET status = 'N'
	, error_msg = NULL
	, processed_time = ''
	, start_process_time = '' 
	WHERE import_msg_id = '113093782'
	
	select * from t_import_message WHERE import_msg_id = '113093782'
	
	EXEC usp_alr_process_import_message 1

	select * from t_import_message WHERE import_msg_id = '113093782'

	SELECT * FROM t_order WITH (NOLOCK) WHERE wh_id = 'DE' AND order_number = '88912744.01'--'02409204'
	SELECT * FROM t_order_detail WITH (NOLOCK) WHERE wh_id = 'DE' AND order_number = '88912744.01' --'02409204'

ROLLBACK TRAN

----40996
BEGIN TRAN
	select * from t_import_message WHERE import_msg_id = '40996'

	UPDATE t_import_message SET status = 'N'
	, import_date = GetDate()
	, error_msg = NULL
	, processed_time = ''
	, start_process_time = '' 
	WHERE import_msg_id = '40996'
	
	select * from t_import_message WHERE import_msg_id = '40996'
	
	EXEC usp_alr_process_import_message 1

	select * from t_import_message WHERE import_msg_id = '40996'

	SELECT * FROM t_order WITH (NOLOCK) WHERE wh_id = 'DE' AND order_number = '02409520.01'--'02409204'
	SELECT * FROM t_order_detail WITH (NOLOCK) WHERE wh_id = 'DE' AND order_number = '02409520.01' --'02409204'

ROLLBACK TRAN


SELECT 'MSTCTM'
SELECT TOP 5 *
FROM t_import_message WITH (NOLOCK)
WHERE message_type = 'MSTCTM'	-- , 'SNDRCP', 'MSTCTM', 'MSTITM', 'MSTSUP', 'SNDINV')
	AND import_date >= '2025-01-03'
ORDER BY import_date DESC

SELECT 'MSTITM'
SELECT TOP 5 *
FROM t_import_message WITH (NOLOCK)
WHERE message_type = 'MSTITM'	-- , 'SNDRCP', 'MSTCTM', 'MSTITM', 'MSTSUP', 'SNDINV')
	AND import_date >= '2025-01-03'
ORDER BY import_date DESC

SELECT 'MSTSUP'
SELECT TOP 5 *
FROM t_import_message WITH (NOLOCK)
WHERE message_type = 'MSTSUP'	-- , 'SNDRCP', 'MSTCTM', 'MSTITM', 'MSTSUP', 'SNDINV')
	AND import_date >= '2025-01-03'
ORDER BY import_date DESC

SELECT 'SNDSOU'
SELECT TOP 20 *
FROM t_import_message WITH (NOLOCK)
WHERE message_type = 'SNDSOU'	-- , 'SNDRCP', 'MSTCTM', 'MSTITM', 'MSTSUP', 'SNDINV')
	AND import_date >= '2025-01-03'
ORDER BY import_date DESC

SELECT 'SNDRCP'
SELECT TOP 20 *
FROM t_import_message WITH (NOLOCK)
WHERE message_type = 'SNDRCP'	-- , 'SNDRCP', 'MSTCTM', 'MSTITM', 'MSTSUP', 'SNDINV')
	AND import_date >= '2025-01-03'
ORDER BY import_date DESC

SELECT 'SNDRFA'
SELECT TOP 5 *
FROM t_import_message WITH (NOLOCK)
WHERE message_type = 'SNDRFA'	-- , 'SNDRCP', 'MSTCTM', 'MSTITM', 'MSTSUP', 'SNDINV')
	AND import_date >= '2025-01-03'
ORDER BY import_date DESC





BEGIN TRAN
	DECLARE @json NVARCHAR(MAX) = '{"GeminiInterface":{"FuncId":"XS005E8   ","SndSys":"Gemini","SndRcv":"SND","InterfaceName":"SNDSOU","Reason":"ORDCMP","TrnKey":104172080,"Files":[{"FileName":"ORDSHP","Fields":[{"FieldName":"SLSORDID","FieldValue":"82998627","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"ORDDT","FieldValue":"20241114","RecBreak":" "},{"FieldName":"PRMSHPDT","FieldValue":"20241114","RecBreak":" "},{"FieldName":"RTEID","FieldValue":"300","RecBreak":" "},{"FieldName":"RTEDS","FieldValue":"FedEx Ground","RecBreak":" "},{"FieldName":"STOPNB","FieldValue":"0","RecBreak":" "},{"FieldName":"SHPSTS","FieldValue":"OPN","RecBreak":" "},{"FieldName":"CTMSHIID","FieldValue":"10424384","RecBreak":" "},{"FieldName":"CRTDT","FieldValue":"20241114","RecBreak":" "},{"FieldName":"CTMPOID","FieldValue":"VW-000044937 123 1234","RecBreak":" "},{"FieldName":"CLSRTEFL","FieldValue":"N","RecBreak":" "},{"FieldName":"DVYDT","FieldValue":"20241114","RecBreak":" "},{"FieldName":"EARDVYTM","FieldValue":"00:09","RecBreak":" "},{"FieldName":"LATDVYTM","FieldValue":"00:17","RecBreak":" "},{"FieldName":"ARTRMCD","FieldValue":"F02","RecBreak":" "},{"FieldName":"ARTRMDS","FieldValue":"COD","RecBreak":" "},{"FieldName":"SHPSORCD","FieldValue":"B2C","RecBreak":" "},{"FieldName":"ASNRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"EOEXORID","FieldValue":"VW-000044937","RecBreak":" "},{"FieldName":"FRTCHGFL","FieldValue":"","RecBreak":" "},{"FieldName":"PROMOID1","FieldValue":"0","RecBreak":" "},{"FieldName":"PROMOID2","FieldValue":"0","RecBreak":" "},{"FieldName":"PROMOID3","FieldValue":"0","RecBreak":" "},{"FieldName":"SHPPRVCD","FieldValue":"","RecBreak":" "},{"FieldName":"SHPSRVCD","FieldValue":"","RecBreak":" "},{"FieldName":"SHPPCKCD","FieldValue":"","RecBreak":" "},{"FieldName":"SHPPAYCD","FieldValue":"","RecBreak":" "},{"FieldName":"SHPRESFL","FieldValue":"","RecBreak":" "},{"FieldName":"SHPSIGFL","FieldValue":"","RecBreak":" "},{"FieldName":"SHPACTID","FieldValue":"","RecBreak":" "},{"FieldName":"TPCMNMDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSACNDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD1DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD2DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD3DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPCTRYCD","FieldValue":"","RecBreak":" "},{"FieldName":"TPCTYDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSTCD","FieldValue":"","RecBreak":" "},{"FieldName":"TPZPDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSPSAPH","FieldValue":"0000000000","RecBreak":" "},{"FieldName":"TPFXPH","FieldValue":"","RecBreak":" "},{"FieldName":"OVSHFMDS","FieldValue":"","RecBreak":" "},{"FieldName":"FSHPRTAID","FieldValue":"","RecBreak":" "},{"FieldName":"CSGBLFL","FieldValue":"","RecBreak":" "},{"FieldName":"CSGBLCD","FieldValue":"","RecBreak":" "},{"FieldName":"CGADRDS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD1DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD2DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD3DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTYDS","FieldValue":"","RecBreak":" "},{"FieldName":"CSGSTCD","FieldValue":"","RecBreak":" "},{"FieldName":"CSGZPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTRYCD","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTRYDS","FieldValue":"","RecBreak":" "},{"FieldName":"EOSDSTDT","FieldValue":"20241114","RecBreak":" "},{"FieldName":"EOSDENDT","FieldValue":"20241118","RecBreak":" "},{"FieldName":"EOSDDTCD","FieldValue":"DVY","RecBreak":" "},{"FieldName":"EOSDRMCD","FieldValue":"FWD","RecBreak":" "},{"FieldName":"IGSHINFFL","FieldValue":"N","RecBreak":" "},{"FieldName":"TOTLINORD","FieldValue":"0002","RecBreak":" "},{"FieldName":"TOTLINACP","FieldValue":"0002","RecBreak":" "},{"FieldName":"TOTQTYORD","FieldValue":"00000000002","RecBreak":" "},{"FieldName":"TOTQTYACP","FieldValue":"00000000002","RecBreak":" "},{"FieldName":"IVCTOTAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SHTAXAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SHPTOATTN","FieldValue":"Kelly Hughes","RecBreak":" "},{"FieldName":"RTNTONM","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOAD1","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOAD2","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOAD3","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOCTY","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOST","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOZP","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOCN","FieldValue":"","RecBreak":" "},{"FieldName":"RTNTOPH","FieldValue":"0000000000","RecBreak":" "},{"FieldName":"CMRQCNDT","FieldValue":"00000000","RecBreak":" "},{"FieldName":"CMRQDVDT","FieldValue":"00000000","RecBreak":"E"}]},{"FileName":"DELADR","Fields":[{"FieldName":"SLSORDID","FieldValue":"82998627","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"CTMNAM","FieldValue":"Kelly Hughes","RecBreak":" "},{"FieldName":"ADRNUM","FieldValue":"","RecBreak":" "},{"FieldName":"ADRLN1","FieldValue":"1701 Northeast Oakridge Drive","RecBreak":" "},{"FieldName":"ADRLN2","FieldValue":"","RecBreak":" "},{"FieldName":"ADRLN3","FieldValue":"","RecBreak":" "},{"FieldName":"CITY","FieldValue":"Claremore","RecBreak":" "},{"FieldName":"STCD","FieldValue":"OK","RecBreak":" "},{"FieldName":"ZIPCD","FieldValue":"74017","RecBreak":" "},{"FieldName":"COUNTRY","FieldValue":"USA","RecBreak":"E"}]},{"FileName":"ORDLIN","Fields":[{"FieldName":"SLSORDID","FieldValue":"82998627","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"OPN","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0001","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"TOO87000","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"CS","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"TOO87000","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"071720870006","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"2466684","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"0","RecBreak":" "},{"FieldName":"OPETPRAM","FieldValue":"0","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"82998627","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"OPN","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0002","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"JUS49531","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"CS","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"JUS49531","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"070970475313","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"2466687","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"0","RecBreak":" "},{"FieldName":"OPETPRAM","FieldValue":"0","RecBreak":"E"}]}]}}'
	
	--select * from t_import_message where [status] like 'E' and error_msg like '%already%'
	--select * from t_import_message where import_msg_id = 157699762
	
	EXEC [usp_alr_process_recbreak_sales_order]
			@in_import_id = 157699762
		,	@in_json = @json
		,	@in_debug = 1

ROLLBACK TRAN

BEGIN TRAN

	UPDATE t_import_message 
	SET status = 'N'
	, error_msg = NULL 
	select * 
	from t_import_message 
	WHERE import_msg_id = 157699762 --between 2000000 and 3000000 --2296532
	Order by import_msg_id asc;


	EXEC usp_alr_process_import_message 1

	SELECT TOP 100 * 
	FROM t_import_message WITH (NOLOCK) 
	WHERE 1=1
		AND import_msg_id = '113093250'
	ORDER BY import_msg_id DESC

	SELECT * FROM t_order WITH (NOLOCK) WHERE wh_id = 'DE' AND order_number = '88903203.01'
	SELECT * FROM t_order_detail WITH (NOLOCK) WHERE wh_id = 'DE' AND order_number = '88903203.01'

ROLLBACK TRAN


		SELECT * 
		from t_whse_route wr WITH (NOLOCK)
		WHERE  1=1
			AND wr.src_wh_id = 'RE'
			--AND wr.route_id = '300'
			AND wr.route_type = 'STD'
			--AND route_description LIKE 'test'


BEGIN TRAN
	DECLARE @json NVARCHAR(MAX) = '{
										"wh_id" : "01"
									 }'

	EXEC [usp_alr_process_recbreak_sales_order_header]
			@in_import_id = 1
		,	@in_json = @json
		,	@in_deadlock_flag = 0
		,	@in_debug = 1

ROLLBACK TRAN


BEGIN TRAN
	-- 
		--SELECT * 
		--FROM t_import_message 
		--WHERE 1=1 
		--AND [status] like 'E' 
		--AND error_msg like 'Master with missing ship info%'
	-- 
	-- select * from t_import_message where import_msg_id = 157699762

	--DECLARE @json_in NVARCHAR(MAX) 
	
	-- select Replace(import_message,'MMM32252','MMM32252BMV') from t_import_message where import_msg_id = 14514574
	--SET  @json_in = (select Replace(import_message,'MMM32252','MMM32252BMV') from t_import_message where import_msg_id = 14514574)

	Update t_import_message
	SET [status] = 'N' -- P
	--, import_message = @json_in
	, error_msg = NULL
	WHERE import_msg_id = 113093250


	EXEC usp_alr_process_import_message 1 

	
	--set @json_in = '{"GeminiInterface":{"FuncId":"XS005E8   ","SndSys":"Gemini","SndRcv":"SND","InterfaceName":"SNDSOU","Reason":"ORDRLS","TrnKey":789963,"Files":[{"FileName":"ORDSHP","Fields":[{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"ORDDT","FieldValue":"20210108","RecBreak":" "},{"FieldName":"PRMSHPDT","FieldValue":"20210108","RecBreak":" "},{"FieldName":"RTEID","FieldValue":"100","RecBreak":" "},{"FieldName":"RTEDS","FieldValue":"BESTWAY PARCEL","RecBreak":" "},{"FieldName":"STOPNB","FieldValue":"1","RecBreak":" "},{"FieldName":"SHPSTS","FieldValue":"REL","RecBreak":" "},{"FieldName":"CTMSHIID","FieldValue":"10334625","RecBreak":" "},{"FieldName":"CRTDT","FieldValue":"20210108","RecBreak":" "},{"FieldName":"CTMPOID","FieldValue":"162585002","RecBreak":" "},{"FieldName":"HDRMISC1","FieldValue":"11","RecBreak":" "},{"FieldName":"HDRMISC2","FieldValue":"HDWR","RecBreak":" "},{"FieldName":"CLSRTEFL","FieldValue":"N","RecBreak":" "},{"FieldName":"DVYDT","FieldValue":"20210108","RecBreak":" "},{"FieldName":"EARDVYTM","FieldValue":"08:00","RecBreak":" "},{"FieldName":"LATDVYTM","FieldValue":"16:00","RecBreak":" "},{"FieldName":"ARTRMCD","FieldValue":"N10","RecBreak":" "},{"FieldName":"ARTRMDS","FieldValue":"Net 105 Days","RecBreak":" "},{"FieldName":"SHPSORCD","FieldValue":"EDI","RecBreak":" "},{"FieldName":"ASNRQFL","FieldValue":"Y","RecBreak":" "},{"FieldName":"EOEXORID","FieldValue":"","RecBreak":" "},{"FieldName":"FRTCHGFL","FieldValue":"","RecBreak":" "},{"FieldName":"PROMOID1","FieldValue":"10017964","RecBreak":" "},{"FieldName":"PROMOID2","FieldValue":"0","RecBreak":" "},{"FieldName":"PROMOID3","FieldValue":"0","RecBreak":" "},{"FieldName":"SHPPRVCD","FieldValue":"","RecBreak":" "},{"FieldName":"SHPSRVCD","FieldValue":"","RecBreak":" "},{"FieldName":"SHPPCKCD","FieldValue":"","RecBreak":" "},{"FieldName":"SHPPAYCD","FieldValue":"","RecBreak":" "},{"FieldName":"SHPRESFL","FieldValue":"","RecBreak":" "},{"FieldName":"SHPSIGFL","FieldValue":"","RecBreak":" "},{"FieldName":"SHPACTID","FieldValue":"","RecBreak":" "},{"FieldName":"TPCMNMDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSACNDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD1DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD2DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPAD3DS","FieldValue":"","RecBreak":" "},{"FieldName":"TPCTRYCD","FieldValue":"","RecBreak":" "},{"FieldName":"TPCTYDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSTCD","FieldValue":"","RecBreak":" "},{"FieldName":"TPZPDS","FieldValue":"","RecBreak":" "},{"FieldName":"TPSPSAPH","FieldValue":"0000000000","RecBreak":" "},{"FieldName":"TPFXPH","FieldValue":"","RecBreak":" "},{"FieldName":"OVSHFMDS","FieldValue":"","RecBreak":" "},{"FieldName":"FSHPRTAID","FieldValue":"","RecBreak":" "},{"FieldName":"CSGBLFL","FieldValue":"","RecBreak":" "},{"FieldName":"CSGBLCD","FieldValue":"","RecBreak":" "},{"FieldName":"CGADRDS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD1DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD2DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGAD3DS","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTYDS","FieldValue":"","RecBreak":" "},{"FieldName":"CSGSTCD","FieldValue":"","RecBreak":" "},{"FieldName":"CSGZPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTRYCD","FieldValue":"","RecBreak":" "},{"FieldName":"CGCTRYDS","FieldValue":"","RecBreak":" "},{"FieldName":"EOSDSTDT","FieldValue":"20210115","RecBreak":" "},{"FieldName":"EOSDENDT","FieldValue":"20210115","RecBreak":" "},{"FieldName":"EOSDDTCD","FieldValue":"DVY","RecBreak":" "},{"FieldName":"EOSDRMCD","FieldValue":"BCK","RecBreak":" "},{"FieldName":"IGSHINFFL","FieldValue":"N","RecBreak":"E"}]},{"FileName":"DELADR","Fields":[{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"DVYADRNB","FieldValue":"01","RecBreak":" "},{"FieldName":"CTMNAM","FieldValue":"Lowes Brunswick 2536","RecBreak":" "},{"FieldName":"ADRNUM","FieldValue":"250","RecBreak":" "},{"FieldName":"ADRLN1","FieldValue":"Bath Rd","RecBreak":" "},{"FieldName":"ADRLN2","FieldValue":"","RecBreak":" "},{"FieldName":"ADRLN3","FieldValue":"","RecBreak":" "},{"FieldName":"CITY","FieldValue":"Brunswick","RecBreak":" "},{"FieldName":"STCD","FieldValue":"ME","RecBreak":" "},{"FieldName":"ZIPCD","FieldValue":"04011-2611","RecBreak":" "},{"FieldName":"COUNTRY","FieldValue":"USA","RecBreak":"E"}]},{"FileName":"ORDLIN","Fields":[{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0001","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"MMM32252","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00024","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000024","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"BX","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"355264","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"040000002635","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"31.68","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0002","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"NFG08342","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00012","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"CS","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"355735","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"019000083425","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"16.68","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0003","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"MMM01160","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00036","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000036","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"BX","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"361892","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"040000001607","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"26.64","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0004","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"KAR8237","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00012","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"BX","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"395781","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"077034012378","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"5.16","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0005","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"HEC20200","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00024","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000024","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"BX","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"564893","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"0034000002030","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"31.44","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0006","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"PBR30146","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00006","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000006","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"CS","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"747860","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"720495902350","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"4.44","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0007","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"HEC44142","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00024","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000024","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"BX","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"827249","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"034000441433","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"16.8","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0008","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"KAR08003","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00012","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"BX","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"1021271","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"077034012033","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"5.16","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0009","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"FLO48055131","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00006","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000006","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"BX","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"1021277","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"072250008204","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"4.14","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0010","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"FLO00723","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00012","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"BX","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"1021278","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"072250007238","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000002","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"4.14","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0011","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"FLO03062","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00012","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"BX","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"1021279","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"072250030625","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"8.28","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"ORLNSTCD","FieldValue":"REL","RecBreak":" "},{"FieldName":"LINNUM","FieldValue":"0012","RecBreak":" "},{"FieldName":"ITEMID","FieldValue":"KEE16668","RecBreak":" "},{"FieldName":"ORDQTY","FieldValue":"00012","RecBreak":" "},{"FieldName":"RSVQTY","FieldValue":"0000012","RecBreak":" "},{"FieldName":"ORDUOM","FieldValue":"CS","RecBreak":" "},{"FieldName":"CTMITMID","FieldValue":"1021281","RecBreak":" "},{"FieldName":"QTYMLTPY","FieldValue":"000","RecBreak":" "},{"FieldName":"CMLNPODS","FieldValue":"","RecBreak":" "},{"FieldName":"EOUOMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"SUGRTLAM","FieldValue":"000000000","RecBreak":" "},{"FieldName":"SRNBRQFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMRQTIQT","FieldValue":"0000","RecBreak":" "},{"FieldName":"CMIMSUFL","FieldValue":"N","RecBreak":" "},{"FieldName":"CMSPIGCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOPVUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDOBUMCD","FieldValue":"","RecBreak":" "},{"FieldName":"EDUMRPDS","FieldValue":"","RecBreak":" "},{"FieldName":"CMIMRFDS","FieldValue":"","RecBreak":" "},{"FieldName":"ITMUPECD","FieldValue":"038000845246","RecBreak":" "},{"FieldName":"KITITMFL","FieldValue":"N","RecBreak":" "},{"FieldName":"KITSUBFL","FieldValue":"N","RecBreak":" "},{"FieldName":"RLSQTA","FieldValue":"0000001","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"OLUPOUAM","FieldValue":"9.96","RecBreak":"E"}]},{"FileName":"EOASNH","Fields":[{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EDIGRPID","FieldValue":"LOWES","RecBreak":" "},{"FieldName":"EDISHPID","FieldValue":"","RecBreak":" "},{"FieldName":"EOEXORID","FieldValue":"","RecBreak":" "},{"FieldName":"EOINCMDS","FieldValue":"LOWE'S OF BRUNSWICK, ME","RecBreak":" "},{"FieldName":"EOINCMID","FieldValue":"2536","RecBreak":" "},{"FieldName":"EOINDCID","FieldValue":"","RecBreak":" "},{"FieldName":"EOINVNID","FieldValue":"83451","RecBreak":"E"}]},{"FileName":"EOASND","Fields":[{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0001","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00001","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00024","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0002","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00002","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00012","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0003","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00003","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00036","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0004","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00004","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00012","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0005","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00005","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00024","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0006","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00006","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00006","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0007","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00007","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00024","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0008","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00008","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00012","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0009","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00009","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00006","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0010","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00010","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00006","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0011","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00011","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00012","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"OPORLNNB","FieldValue":"0012","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"EOPOLNNB","FieldValue":"00012","RecBreak":" "},{"FieldName":"EOMFIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOGNIMID","FieldValue":"","RecBreak":" "},{"FieldName":"EOUPCCD","FieldValue":"","RecBreak":" "},{"FieldName":"EOINUMCD","FieldValue":"EA","RecBreak":" "},{"FieldName":"RABSNRQT","FieldValue":"00012","RecBreak":"E"}]},{"FileName":"RPHDMG","Fields":[{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"MSGNB","FieldValue":"0001","RecBreak":" "},{"FieldName":"MGSBNB","FieldValue":"0001","RecBreak":" "},{"FieldName":"MSGCD","FieldValue":"POD","RecBreak":" "},{"FieldName":"MSGDS","FieldValue":"20210108","RecBreak":" "},{"FieldName":"SNMGRTFL","FieldValue":"Y","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"MSGNB","FieldValue":"0004","RecBreak":" "},{"FieldName":"MGSBNB","FieldValue":"0001","RecBreak":" "},{"FieldName":"MSGCD","FieldValue":"DPI","RecBreak":" "},{"FieldName":"MSGDS","FieldValue":"11","RecBreak":" "},{"FieldName":"SNMGRTFL","FieldValue":"N","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"MSGNB","FieldValue":"0004","RecBreak":" "},{"FieldName":"MGSBNB","FieldValue":"0002","RecBreak":" "},{"FieldName":"MSGCD","FieldValue":"DPD","RecBreak":" "},{"FieldName":"MSGDS","FieldValue":"HDWR","RecBreak":" "},{"FieldName":"SNMGRTFL","FieldValue":"N","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"MSGNB","FieldValue":"0005","RecBreak":" "},{"FieldName":"MGSBNB","FieldValue":"0001","RecBreak":" "},{"FieldName":"MSGCD","FieldValue":"DT4","RecBreak":" "},{"FieldName":"MSGDS","FieldValue":"20210115","RecBreak":" "},{"FieldName":"SNMGRTFL","FieldValue":"Y","RecBreak":"E"},{"FieldName":"SLSORDID","FieldValue":"66426714","RecBreak":"S"},{"FieldName":"ORDSHMID","FieldValue":"01","RecBreak":" "},{"FieldName":"WHSID","FieldValue":"RE","RecBreak":" "},{"FieldName":"MSGNB","FieldValue":"0006","RecBreak":" "},{"FieldName":"MGSBNB","FieldValue":"0001","RecBreak":" "},{"FieldName":"MSGCD","FieldValue":"DT1","RecBreak":" "},{"FieldName":"MSGDS","FieldValue":"20210115","RecBreak":" "},{"FieldName":"SNMGRTFL","FieldValue":"Y","RecBreak":"E"}]}]}}'
	
	
	--SELECT TOP 100 * 
	--FROM t_import_message WITH (NOLOCK) 
	--WHERE 1=1
	-- AND [status] = 'E'
	--ORDER BY import_msg_id DESC

	--SELECT * FROM t_order WITH (NOLOCK) WHERE wh_id = 'RE' AND order_number = '83652301%'
	--SELECT * FROM t_order_detail WITH (NOLOCK) WHERE wh_id = 'RE' AND order_number = '83652301%'

ROLLBACK TRAN


