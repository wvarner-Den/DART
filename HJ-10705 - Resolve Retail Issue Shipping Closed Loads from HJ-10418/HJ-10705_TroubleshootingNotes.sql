



DECLARE @wh NVARCHAR(10) = N'NT'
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
--
	,	@in_ww_username					NVARCHAR(50)
	,	@in_wh_id						NVARCHAR(30) = 'NT' --TEST  
	,	@in_load_id						BIGINT = 37461		--TEST 
		--user set values
	,	@in_carrier_scac				NVARCHAR(50)
	,	@in_cust_load_ref				NVARCHAR(50)
	,	@in_trailer_number				NVARCHAR(50)
	,	@in_pro_number					NVARCHAR(50)
	,	@in_seal_number					NVARCHAR(50)
	,	@in_comments					NVARCHAR(MAX)
	,	@confirmcount					INT					--TEST
	,	@error_msg						NVARCHAR(MAX) 		--TEST

		-- BMV HJ-10705 Resolve Retail Issue Shipping Closed Loads from HJ-10418
	--BMV 2025.01.22 - Do not ship while ship confirms are processing, send back a count of current remaining ship confirms
	DECLARE @confirmcount INT = 0  
			, @error_msg NVARCHAR(MAX) = ''
		
		SELECT  8 
		FROM t_outbound_load ol WITH (NOLOCK)
			JOIN t_outbound_load_shipments ols WITH (NOLOCK)
				ON  ol.wh_id = ols.wh_id
				AND ol.load_number = ols.load_number
			JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
				ON  ols.wh_id = oso.wh_id
				AND ols.shipment_number = oso.shipment_number
			JOIN (	SELECT	wh_id, order_id, order_number, ISNULL(ship_confirm_sent, 0) as ship_confirm_sent 
					FROM	t_order orm WITH (NOLOCK) 
					WHERE wh_id = 'DE' --@in_wh_id
					AND orm.ship_confirm_sent <> 1
				) as orm
				ON oso.wh_id = orm.wh_id
				AND oso.order_number = orm.order_number
		WHERE ols.wh_id = 'DE'--@in_wh_id
			--AND orm.ship_confirm_sent <> 1
			--AND ols.load_number = @in_load_id
		Set @confirmcount = @@ROWCOUNT
		If @confirmcount <> 0 
		BEGIN
			SELECT @error_msg = 'All orders have not finished creating ship confirm. ' + CAST(@confirmcount as NVARCHAR) + ' remaining.'
			RAISERROR(@error_msg, 18, 1) WITH NOWAIT
			--GOTO EXITLABEL
		END



SELECT TOP (100) [status] FROM t_outbound_load ol WITH (NOLOCK) GROUP BY [status] 
--[status]
--LOADED
--OPEN
--LOADING
--STAGING
--CANCELED
--SHIPPED


SELECT Top 1000 * FROM t_outbound_load ol WITH (NOLOCK) WHERE wh_id LIKE 'DE'
--wh_id	load_number	type	status		create_date	create_employee_id	ship_date	door_loc_id	stage_loc_id	customer_code	cust_load_ref	carrier_code	carrier_service	brand_code	routing_code	ship_to_name	ship_to_addr1	ship_to_addr2	ship_to_addr3	ship_to_city	ship_to_state	ship_to_zip	ship_to_country_code	ship_to_country_name	ship_to_phone	shipped_date	seal_number	trailer_number	pro_number	comments	bill_ship_number	cls_parcel_confirmed	cls_parcel_datetime	bol_valid_flag	freight_terms	bill_frght_to_name	bill_frght_to_addr1	bill_frght_to_addr2	bill_frght_to_addr3	bill_frght_to_city	bill_frght_to_state	bill_frght_to_zip	bill_frght_to_country_code	appointment_date	load_priority	stage_priority	bol_location	special_instructions	bill_frght_to_country_name	bill_frght_to_phone	no_loading_until_staged	shipped_by	load_instructions	load_configuration	truck_arrival_date	loading_finished_date	grid_flag	route	trailer_type	carrier_scac	opco_routing_flag	safety_check_ind	error_message	pinwheel_flag	palletize_start	palletize_end	liquid_volume_used	planned_flag	shipped_user	load_plan_user	async_running_flag	async_start_time	async_run_time	async_complete_time	async_event_id	asn_stage_folder_create	trailer_set_early	stage_ref_loc_id	stage_frz_loc_id	custom_pallet_weight
--DE		4158	CONSOL		CANCELED	NULL	NULL	NULL	WCLDOOR	WLCLLSTG	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	B	8888888888	28 LG RF	NULL	1	Y	NULL	NULL	2021-03-22 10:35:47.737	2021-03-22 10:35:48.833	0	1	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL
--DE		4587	CONSOL		CANCELED	NULL	NULL	2021-08-19 00:00:00.000	WCLDOOR	WLCLLSTG	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	0	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	B	8888888888	28 LG RF	VIST	1	Y	NULL	NULL	2021-04-08 06:10:43.067	2021-04-08 06:10:43.917	0	1	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL


SELECT Top 1000 * FROM t_outbound_load_shipments ols WITH (NOLOCK)
--wh_id	load_number	shipment_number
--DE		4158		68074
--DE		4587		76755

SELECT TOP (100) * FROM t_outbound_shipment_orders oso WITH (NOLOCK)
--wh_id	shipment_number	order_number
--DE		68074			67077381.01
--DE		76755			67254521.011

SELECT TOP (100) ISNULL(ship_confirm_sent, 0) as ship_confirm_sent,  * FROM t_order orm WITH (NOLOCK) where wh_id = 'DE' AND order_number IN ('67077381.01','67254521.01')
--ship_confirm_sent	order_id	wh_id	order_number	store_order_number	type_id	customer_id	cust_po_number	customer_name	customer_phone	customer_fax	customer_email	department	load_id	load_seq	bol_number	pro_number	master_bol_number	carrier	carrier_scac	freight_terms	rush	priority	order_date	arrive_date	actual_arrival_date	date_picked	date_expected	promised_date	weight	cubic_volume	containers	backorder	pre_paid	cod_amount	insurance_amount	pip_amount	freight_cost	region	bill_to_code	bill_to_name	bill_to_addr1	bill_to_addr2	bill_to_addr3	bill_to_city	bill_to_state	bill_to_zip	bill_to_country_code	bill_to_country_name	bill_to_phone	ship_to_code	ship_to_name	ship_to_addr1	ship_to_addr2	ship_to_addr3	ship_to_city	ship_to_state	ship_to_zip	ship_to_country_code	ship_to_country_name	ship_to_phone	ship_to_ein	delivery_name	delivery_addr1	delivery_addr2	delivery_addr3	delivery_city	delivery_state	delivery_zip	delivery_country_code	delivery_country_name	delivery_phone	bill_frght_to_code	bill_frght_to_name	bill_frght_to_addr1	bill_frght_to_addr2	bill_frght_to_addr3	bill_frght_to_city	bill_frght_to_state	bill_frght_to_zip	bill_frght_to_country_code	bill_frght_to_country_name	bill_frght_to_phone	return_to_code	return_to_name	return_to_addr1	return_to_addr2	return_to_addr3	return_to_city	return_to_state	return_to_zip	return_to_country_code	return_to_country_name	return_to_phone	appointment_number	appointment_status	scheduled_location	scheduled_start	scheduled_duration	rma_number	rma_expiration_date	carton_label	ver_flag	full_pallets	haz_flag	order_wgt	status	zone	drop_ship	lock_flag	partial_order_flag	earliest_ship_date	latest_ship_date	actual_ship_date	earliest_delivery_date	latest_delivery_date	actual_delivery_date	route	baseline_rate	planning_rate	carrier_id	manifest_carrier_id	ship_via_id	display_order_number	client_code	ship_to_residential_flag	carrier_mode	service_level	ship_to_attention	earliest_appt_time	latest_appt_time	image_entity_item_id	route_description	message_text_1	message_text_2	message_text_3	message_text_4	message_text_5	bol_ship_via_code	sat_delivery_flag	registered_mail_flag	restricted_mail_flag	cod_flag	cod_pay_type	cod_option	insurance_flag	bill_frght_to_attention	wave_id	promo_id	import_date	order_type	est_weight	est_carton_count	est_case_picks	est_mod_cartons	complete_time	est_total_pallet	error_message	stop	pallet_group	est_case_units	est_mod_units	released_datetime	cartonization_batch_id	recartonize_cases	carrier_code	customer_code	cartonization_profile	need_cartonize	estimated_full_cases	estimated_chutes	estimated_carton_count	total_lines	total_units	total_skus	release_status	shipment_id	delivery_add_num	delivery_addrs	ship_status	bill_frght_to_addrs	ship_via	residential_flag	import_update_date	shipped_containers	vas_profile_code	route_closed	forecast_days	forecast_timestamp	forecast_high_dest	forecast_high_start	forecast_gelpacks	invoice_id	host_wms_status	update_host_flag	invoice_net_amount	ship_not_billed_flag	host_order_number	asn_required_flag	forecast_gel_item	ar_trm_cd	ar_trm_des	flagship_processed_flag	asn_sent_date	forecast_gelpack_type	edi_cust_id_number	prepack_flag	planned_ship_date	freight_charge_flag	promo_id_2	promo_id_3	cartonize_date	initial_cartonize_flag	cart_ship_via	manual_carrier_flag	ship_provider	packaging_type	payment_code	signature_flag	tp_account_id	tp_cust_name	tp_att_name	tp_addr1	tp_addr2	tp_addr3	tp_country_code	tp_city	tp_state	tp_zip	tp_phone	tp_fax	override_ship_from_desc	fx_return_addr_id	consignee_bill_flag	consignee_bill_code	forecast_table_days	forecast_table_days_last_get	forecast_flagship_days	forecast_flagship_days_last_get	thread_id	cons_street_num	cons_addr1	cons_addr2	cons_addr3	cons_city	cons_state	cons_zip	cons_country	cons_country_desc	eoe_ship_start_date	eoe_ship_end_date	eoe_ship_date_code	eoe_ship_routing	ignore_ship_info_flag	ignore_flag_user_set	rqst_snt_to_gemini_flag	rqst_snt_to_gemini_date	cart_carrier	cartonization_attempts	user_carrier_code	wh_processing_type	ship_confirm_sent	ship_not_bill_header_error_code	ship_not_bill_header_error_description	sc_act_shp_date	ship_deadline	deliver_deadline	planned_outbound_date
--0					135121		DE		67077381.01		NULL				NULL	148210		3/22/21			NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	99	2021-03-22 00:00:00.000	NULL	1900-01-01 00:00:00.000	1900-01-01 00:00:00.000	2021-03-22 00:00:00.000	2021-03-22 00:00:00.000	172.2	22.6	NULL	A	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	Snack N Smart Vending Solution	York St			Denver	CO	80229	USA	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	1900-01-01 00:00:00.000	NULL	NULL	0	NULL	0	LOADED	NULL	NULL	NULL	N	NULL	NULL	2021-03-22 10:43:01.150	NULL	NULL	1900-01-01 00:00:00.000	8888888888	NULL	NULL	NULL	NULL	NULL	NULL	NULL	N	NULL		NULL	00:00	00:00	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	N	N	N	N	N	N	NULL	5309	0	2021-03-22 09:50:39.090	NULL	NULL	NULL	19	1	0	0.20	NULL	10	PG69606	696	110	2021-03-22 10:37:00.777	F1A2E89C-E233-4ACB-B0C3-1C344E300BE2	NULL	NULL	10350455	NULL	N	18	1	19	21	23	21	NULL	01	6721	02	BLD	NULL	NULL	N	2021-03-22 10:43:48.260	NULL	NULL	NULL	1	2021-03-22 10:34:42.570	42	41	0	60216135	ORDBLD	1	0.00	0	67077381	N	NULL	F02	COD	0	NULL	NULL	NULL	0	NULL	NULL	0	0	2021-03-22 10:34:42.497	2	WCL	NULL															0000000000						1	2021-03-22 10:34:42.570	NULL	NULL	1										20210326	20210326	DVY	FWD	N	NULL	NULL	NULL	NULL	1	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL
--0					158756		DE		67254521.01		NULL				NULL	149327		NULL			NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	99	2021-04-07 00:00:00.000	NULL	1900-01-01 00:00:00.000	1900-01-01 00:00:00.000	2021-04-08 00:00:00.000	2021-04-08 00:00:00.000	91.7	13.52	NULL	A	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	Jamn LLC	York St			Denver	CO	80229	USA	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	1900-01-01 00:00:00.000	NULL	NULL	0	NULL	0	LOADED	NULL	NULL	NULL	N	NULL	NULL	2021-04-08 07:36:51.243	NULL	NULL	1900-01-01 00:00:00.000	8888888888	NULL	NULL	NULL	NULL	NULL	NULL	NULL	N	NULL		NULL	07:00	15:00	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	N	N	N	N	N	N	NULL	5715	0	2021-04-07 20:29:48.370	NULL	NULL	NULL	28	0	0	0.12	NULL	5	PG78286	256	0	2021-04-08 06:11:01.723	NULL	NULL	NULL	10390659	NULL	N	28	0	28	11	28	11	NULL	01	6721	01	BLD	NULL	NULL	N	2021-04-08 07:37:19.090	NULL	NULL	NULL	1	2021-04-08 06:00:51.067	NULL	NULL	NULL	60370596	ORDBLD	1	0.00	0	67254521	N	NULL	022	Net 10 Days	0	NULL	NULL	NULL	0	NULL	NULL	0	0	2021-04-08 06:00:51.000	2	WCL	NULL															0000000000						1	2021-04-08 06:00:51.067	NULL	NULL	7										20210408	20210408	DVY	FWD	N	NULL	NULL	NULL	NULL	1	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL	NULL


