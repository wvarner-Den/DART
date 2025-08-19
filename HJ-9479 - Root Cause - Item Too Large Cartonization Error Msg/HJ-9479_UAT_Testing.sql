
DECLARE	  @wh		NVARCHAR(10) = N'RE'
		, @item		NVARCHAR(30) = N'MMM01160'
		, @uom		NVARCHAR(20) = N''
		, @order	NVARCHAR(60) = N'88910017.01'
		, @cart_profile		NVARCHAR(30) = N'STANDARD'
		, @force_strict		VARCHAR(10) = N'N'
		, @xml_request		XML = N'<cubeiq><containers><container containerid="BOXLARGERE" useonlyifrequired="false" depth="24.00" width="16.00" height="18.00" maxweight="48.00" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="BOXSMALLRE" useonlyifrequired="false" depth="16.00" width="13.00" height="14.00" maxweight="48.00" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="BXMEDIUMRE" useonlyifrequired="false" depth="16.00" width="16.00" height="18.00" maxweight="48.00" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="ECOM2" useonlyifrequired="false" depth="12.00" width="10.00" height="8.00" maxweight="48.00" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="M1ENVELOPE" useonlyifrequired="false" depth="8.00" width="4.75" height="2.50" maxweight="3.50" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /><container containerid="M2ENVELOPE" useonlyifrequired="false" depth="10.00" width="4.50" height="2.25" maxweight="3.50" settingsid="Carton" type="Rectangular" volumecapperc="95.00" treatblankasmatchingcode="false" /></containers><settings><setting settingsid="Carton" maxruntime="5" maxnonimproveiters="75" minsupportrequired="0.1" maxsupportheightdiff="5.0" sequencemixok="false" keepitemsinonecontainer="false" neversplitboxes="false" loadproducttogether="false" loadproductsconsecutively="true" /></settings><products><product productid="MMM01160|CS|218988546|" length="20.75" width="12.00" height="13.50" weight="57.00" turnable="true" flatok="true" sideupok="true" endupok="true" bottomonly="false" toponly="false" maxinlayer="90" nofitems="1" type="Box" useorientations="false" loadableinownbox="false" deletewithload="true" defaultgroup="1" /><product productid="MMM01160|CS|218988548|" length="20.75" width="12.00" height="13.50" weight="57.00" turnable="true" flatok="true" sideupok="true" endupok="true" bottomonly="false" toponly="false" maxinlayer="90" nofitems="1" type="Box" useorientations="false" loadableinownbox="false" deletewithload="true" defaultgroup="1" /></products><loads><load loadid="6BE13AC2-A883-4AFB-8E72-47DADA53B082" date="2025-02-06T02:00:48.430" groupsplitting="onlyiftoolarge" containerselectionrule="3" uservalue1="15" /></loads><containerstoload><containertoload loadid="6BE13AC2-A883-4AFB-8E72-47DADA53B082" containerid="BOXLARGERE" containernum="999" sequence="1" /><containertoload loadid="6BE13AC2-A883-4AFB-8E72-47DADA53B082" containerid="BOXSMALLRE" containernum="999" sequence="1" /><containertoload loadid="6BE13AC2-A883-4AFB-8E72-47DADA53B082" containerid="BXMEDIUMRE" containernum="999" sequence="1" /><containertoload loadid="6BE13AC2-A883-4AFB-8E72-47DADA53B082" containerid="ECOM2" containernum="999" sequence="1" /><containertoload loadid="6BE13AC2-A883-4AFB-8E72-47DADA53B082" containerid="M1ENVELOPE" containernum="999" sequence="1" /><containertoload loadid="6BE13AC2-A883-4AFB-8E72-47DADA53B082" containerid="M2ENVELOPE" containernum="999" sequence="1" /></containerstoload><productstoload><producttoload loadid="6BE13AC2-A883-4AFB-8E72-47DADA53B082" productid="MMM01160|CS|218988546|" batch="1" quantity="2" groupindex="3" /><producttoload loadid="6BE13AC2-A883-4AFB-8E72-47DADA53B082" productid="MMM01160|CS|218988548|" batch="1" quantity="3" groupindex="3" /></productstoload></cubeiq>'
		, @po		NVARCHAR(60) = N''
		, @load		NVARCHAR(8) = N''
		, @wave		NVARCHAR(40) = N''
		, @hu		NVARCHAR(44) = N''
		, @location NVARCHAR(100) = N''
		, @fork		NVARCHAR(100) = N''
		, @zone		NVARCHAR(20) = N''
		, @pick_area NVARCHAR(20) = N''
		, @employee NVARCHAR(20) = N''
		, @debug	INT = 1
		--
		, @out_xml	XML
		, @out_message		NVARCHAR(100)
BEGIN TRAN


	EXEC [dbo].[usp_cartonize_order_request_bmv] 
		 @in_wh_id			=	@wh       
		,@in_order_number	=	@order   
		,@in_cart_batch_id	=	N''      
		,@in_cart_profile	=	@cart_profile        
		,@in_force_strict	=	@force_strict  
		,@in_xml			=	@xml_request
		,@in_max_wait		=	N''       
		,@out_xml			=	@out_xml		OUTPUT
		,@out_message		=	@out_message	OUTPUT
		,@in_debug			=	@debug 

		SELECT 
				@out_xml		AS	out_xml
			,   @out_message	AS	out_message 

-- Adjust the size to too Large
	--UPDATE t_item_uom
	--SET length	 = 25   --9.6 -- 
	--	, width	 = 25   --5.3 -- 
	--	, height = 25   --4.5 --   
	--WHERE item_number LIKE 'NES25121' AND uom LIKE 'CS' AND item_uom_id LIKE '89302'


-- Adjust THE SIZE TO NORMAL 
	--UPDATE t_item_uom
	--SET length =  9.6 -- 25
	--	, width	 =  5.3 -- 25
	--	, height =  4.5 -- 25  
	--WHERE item_number LIKE 'NES25121' AND uom LIKE 'CS' AND item_uom_id LIKE '89302'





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