
DECLARE	  @wh NVARCHAR(10) = N'RE'
		, @item NVARCHAR(30) = N'HEC43095'
		, @uom NVARCHAR(20) = N''
		, @order NVARCHAR(60) = N'88913959.01'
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
		--
		, @out_xml XML
		, @out_message NVARCHAR(100)
BEGIN TRAN


	EXEC [dbo].[usp_cartonize_order_request_bmv] 
		 @in_wh_id			= 'RE'        
		,@in_order_number	= N'88913959.01'    
		,@in_cart_batch_id	= N''      
		,@in_cart_profile	= N'STANDARD'        
		,@in_force_strict	= N'NO'  
		,@in_xml			= N'<cubeiq><containers><container containerid="1inLrgFoam" useonlyifrequired="true" pckmatchingcode="CHILL" depth="22.00" width="14.00" height="16.00" maxweight="48.00" settingsid="Carton" type="Rectangular" volumecapperc="89.14" treatblankasmatchingcode="false" /><container containerid="1inMedFoam" useonlyifrequired="true" pckmatchingcode="CHILL" depth="14.00" width="14.00" height="16.00" maxweight="48.00" settingsid="Carton" type="Rectangular" volumecapperc="85.79" treatblankasmatchingcode="false" /><container containerid="Ecom 12&quot;" useonlyifrequired="true" pckmatchingcode="CHILL" maxweight="48.00" settingsid="Carton" type="Rectangular" treatblankasmatchingcode="false" /><container containerid="Large - RE" useonlyifrequired="false" depth="24.00" width="16.00" height="18.00" maxweight="48.00" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="M1ENVELOPE" useonlyifrequired="false" depth="8.00" width="4.75" height="2.50" maxweight="3.50" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="M2ENVELOPE" useonlyifrequired="false" depth="10.00" width="4.50" height="2.25" maxweight="3.50" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="Medium RE" useonlyifrequired="false" depth="16.00" width="16.00" height="18.00" maxweight="48.00" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="Small RE" useonlyifrequired="false" depth="16.00" width="13.00" height="14.00" maxweight="48.00" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="ECOM12PROT|CHILLAmazon Mars" useonlyifrequired="true" pckmatchingcode="CHILLAmazon Mars" depth="13.75" width="7.50" height="10.00" maxweight="45.00" settingsid="Carton" type="Rectangular" volumecapperc="67.00" treatblankasmatchingcode="false" /></containers><settings><setting settingsid="Carton" maxruntime="5" maxnonimproveiters="120" minsupportrequired="0.1" maxsupportheightdiff="5.0" sequencemixok="false" keepitemsinonecontainer="false" neversplitboxes="false" loadproducttogether="false" loadproductsconsecutively="true" /></settings><products><product productid="HEC43095|BX|224040035|" length="3.85" width="9.95" height="6.35" weight="3.12" turnable="true" flatok="true" sideupok="true" endupok="true" bottomonly="false" toponly="false" maxinlayer="90" nofitems="1" type="Box" useorientations="false" loadableinownbox="false" deletewithload="true" defaultgroup="1" cntnrmatchingcode="CHILL" /><product productid="NES25121|CS|224040036|" length="25.00" width="25.00" height="25.00" weight="3.79" turnable="true" flatok="true" sideupok="true" endupok="true" bottomonly="false" toponly="false" maxinlayer="90" nofitems="1" type="Box" useorientations="false" loadableinownbox="false" deletewithload="true" defaultgroup="1" cntnrmatchingcode="Amazon Mars" /></products><loads><load loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" date="2025-03-04T08:36:45.597" groupsplitting="onlyiftoolarge" containerselectionrule="3" uservalue1="15" /></loads><containerstoload><containertoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" containerid="1inLrgFoam" containernum="999" sequence="1" /><containertoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" containerid="1inMedFoam" containernum="999" sequence="1" /><containertoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" containerid="Ecom 12&quot;" containernum="999" sequence="1" /><containertoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" containerid="Large - RE" containernum="999" sequence="1" /><containertoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" containerid="M1ENVELOPE" containernum="999" sequence="1" /><containertoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" containerid="M2ENVELOPE" containernum="999" sequence="1" /><containertoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" containerid="Medium RE" containernum="999" sequence="1" /><containertoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" containerid="Small RE" containernum="999" sequence="1" /><containertoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" containerid="ECOM12PROT|CHILLAmazon Mars" containernum="999" sequence="1" /></containerstoload><productstoload><producttoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" productid="HEC43095|BX|224040035|" batch="1" quantity="3" groupindex="3" /><producttoload loadid="266A4EBF-FFCC-4FA7-88F7-32B915955411" productid="NES25121|CS|224040036|" batch="1" quantity="2" groupindex="2" /></productstoload></cubeiq>'
		,@in_max_wait		= N''       
		,@out_xml			= N''      
		,@out_message		= N''
		,@in_debug			= 1 

		--SELECT @out_xml AS out_xml
		--	, @out_message AS out_message 

--SELECT TOP 100 * 
--FROM dbo.t_item_uom uom 
--WHERE 1=1
--AND wh_id = 'RE'
--AND uom.uom = 'CS'
--AND uom.[item_number] LIKE '%HEC43095%'


--SELECT * FROM t_message_log_cartonization WHERE order_number =  N'88913959.01' and date_inserted = '2025-02-20 22:00:20.537'
--DELETE FROM t_message_log_cartonization WHERE order_number =  N'88913957.01' AND unique_id = 6462211
--SELECT * FROM t_message_log_cartonization WHERE order_number =  N'88914129.01' and date_inserted = '2025-02-20 22:00:20.537'

ROLLBACK TRAN