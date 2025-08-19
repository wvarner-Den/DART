

BEGIN TRAN

USE AAD

EXEC sp_WhoIsActive

-- Active deadlocks
EXEC sp_who2

search 'search1', 'search2', '...'

geterror 'RFOnly'

geterror 'Jobs'


DECLARE @wh_id			NVARCHAR(10)	= 'RE'
	,	@order_number	NVARCHAR(50)	= ''
	,	@wave_id		NVARCHAR(50)	= ''
	,	@load_number	NVARCHAR(50)	= ''
	,	@item_number	NVARCHAR(50)	= ''
	,	@employee_id	NVARCHAR(50)	= ''
	,	@hu_id			NVARCHAR(50)	= ''
	,	@location_id	NVARCHAR(50)	= ''
	,	@tran_log_id	NVARCHAR(50)	= ''

--SEARCH OUTBOUND LOADS
SELECT *
FROM t_outbound_load ol (NOLOCK)
JOIN t_outbound_load_shipments ols (NOLOCK)
	ON  ols.wh_id = ol.wh_id
	AND ols.load_number = ol.load_number
JOIN t_outbound_shipment_orders oso (NOLOCK)
	ON  oso.wh_id = ols.wh_id
	AND oso.shipment_number = ols.shipment_number
JOIN t_order orm (NOLOCK)
	ON  orm.wh_id = oso.wh_id
	AND orm.order_number = oso.order_number
WHERE	ol.wh_id = 'RE'  --@wh_id
	AND ol.load_number = 'TTRE02267'


--PICKS PER LOAD
SELECT ol.load_number, pkd.* FROM t_pick_detail pkd WITH(NOLOCK) 
INNER JOIN t_order orm WITH(NOLOCK)	
	ON orm.wh_id = pkd.wh_id
	AND orm.order_number = pkd.order_number
INNER JOIN t_outbound_shipment_orders oso (NOLOCK)
	ON  oso.wh_id = orm.wh_id
	AND oso.order_number = orm.order_number
INNER JOIN t_outbound_load_shipments ols (NOLOCK)
	ON  ols.wh_id = oso.wh_id
	AND ols.shipment_number = oso.shipment_number
INNER JOIN t_outbound_load ol WITH(NOLOCK)
	ON ol.wh_id = ols.wh_id
	AND ol.load_number = ols.load_number
WHERE orm.wh_id = '' AND orm.order_number = ''

--SEARCH ORDERS
SELECT *
FROM t_order orm (NOLOCK)
WHERE	orm.wh_id = @wh_id
	AND orm.order_number = @order_number

--SEARCH ORDERS
SELECT *
FROM t_order_detail ord (NOLOCK)
WHERE	ord.wh_id = @wh_id
	AND ord.order_number = @order_number
	AND ord.item_number = @item_number

--SEARCH PICKS
SELECT *
FROM t_pick_detail pkd (NOLOCK)
WHERE	pkd.wh_id = @wh_id
	AND pkd.order_number = @order_number
	AND pkd.item_number = @item_number
	AND pkd.container_id = @hu_id

--SEARCH PICKS
SELECT *
FROM t_pick_detail pkd (NOLOCK)
WHERE	pkd.wh_id = @wh_id
	AND pkd.order_number = @order_number
	AND pkd.item_number = @item_number
	AND pkd.container_id = @hu_id

--SEARCH INVENTORY
SELECT *
FROM t_stored_item sto (NOLOCK)
WHERE	sto.wh_id = @wh_id
	AND sto.item_number = @item_number
	AND sto.location_id = @location_id
	AND ISNULL(sto.hu_id, '') = ISNULL(@hu_id, '')

--SEARCH WES CARTON DESTINATION
SELECT wq.*
FROM t_wes_carton_destination_queue wq (NOLOCK)
WHERE	wq.wh_id = @wh_id
	AND wq.hu_id = @hu_id
ORDER BY wq.id DESC

--SEARCH WES CARTON LABEL QUEUE (PANDA)
SELECT wq.*
FROM t_wes_carton_label_queue wq (NOLOCK)
WHERE	wq.wh_id = @wh_id
	AND wq.hu_id = @hu_id
ORDER BY wq.id DESC

--SEARCH TRANSACTION LOG
SELECT tl.*
FROM t_tran_log tl (NOLOCK)
WHERE	tl.wh_id = @wh_id
	AND tl.outbound_order_number = @order_number
	AND tl.item_number = @item_number
	AND	(tl.destination_hu_id = @hu_id OR tl.source_hu_id = @hu_id)
	AND (tl.destination_location_id = @location_id OR tl.source_location_id = @location_id)
ORDER BY tl.tran_log_id DESC

SELECT ml.*
FROM t_message_log_export ml (NOLOCK)
WHERE ml.wh_id = @wh_id
	AND ml.tran_log_id = @tran_log_id
ORDER BY ml.id DESC

--SEARCH GTP OUTBOUND MESSAGES
SELECT gtpQ.*
FROM t_gtp_line_queue gtpQ WITH(NOLOCK)
WHERE gtpQ.conskey = @hu_id
ORDER BY id DESC

--SEARCH GTP INBOUND MESSAGES
SELECT gtpImport.*
FROM t_gtp_import_linecnf_log gtpImport WITH(NOLOCK)
WHERE gtpImport.scan = @hu_id
ORDER BY id DESC

EXEC sp_WhoIsActive

SELECT wait.session_id --Unique DB Session Value
       , jbs.name as JobName -- SQL Agent Job Name, If not populated, view SQL Text
       , sessn.login_time -- Date/Time the job started.  Many jobs are in continuous loops and this sorts by when the job started.  Long running jobs will float higher up.
       , wait.wait_duration_ms -- How long has the job been waiting for something else.
       , wait.wait_type -- The type of waiting the job is performing
       , wait.blocking_session_id -- Is there a session it has to wait to complete before performing.
       , sessn.program_name -- Uniqu ID of the Job
       , sessn.waitresource
       , sessn.lastwaittype
       , sessn.cmd
       , sessn.loginame -- Who is running the job, i.e system or user
       , sessn.sql_handle
       , sessn.open_tran -- any open transactions not committed in the db
       , dm_exec_sql_text.text -- text of the query being executed
       , SUBSTRING(sessn.program_name, 30, 34) as prgrm -- unique job id
FROM sys.dm_os_waiting_tasks wait
       JOIN sys.sysprocesses sessn 
              ON (wait.session_id = sessn.spid)
       CROSS APPLY sys.dm_exec_sql_text( sessn.sql_handle)
       LEFT OUTER JOIN msdb..sysjobs jbs 
              ON CONVERT(VARCHAR(34), CONVERT(VARBINARY(32), jbs.job_id), 1) = SUBSTRING(sessn.program_name, 30, 34)
WHERE session_id >50
       AND cmd <> 'KILLED/ROLLBACK'
ORDER BY sessn.login_time


--This SQL list the RF users with open transactions on their device. 
SELECT emp.name, emp.device, emp.wh_id, COUNT(sto.item_number) FROM AAD..t_employee emp JOIN AAD..t_location loc
    ON emp.wh_id = loc.wh_id AND emp.id = loc.c1
LEFT OUTER JOIN AAD..t_stored_item sto
    ON loc.wh_id = sto.wh_id AND loc.location_id = sto.location_id
WHERE emp.device IS NOT NULL
GROUP BY emp.name, emp.device, emp.wh_id
HAVING COUNT(sto.item_number) > 0


ROLLBACK TRAN