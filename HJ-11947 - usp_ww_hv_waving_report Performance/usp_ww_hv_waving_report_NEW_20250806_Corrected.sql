USE [AAD]
GO
/***********************************************************************************************************************        
/******************************************************************/
/****** THIS IS STILL IN DEVELOPMENT AND TESTING DO NOT USE *******/
/******************************************************************/
--
-- Name:  usp_ww_hv_waving_report_BMV       
-- Database: AAD
-- Tables: Tables Called
-- Programmer: Bill Varner 
-- Description: (HJ-11947) First run at fixing this from the original         
--
************************************************************************************************************************        
BEGIN TRAN

	EXEC [dbo].[usp_ww_hv_waving_report_BMV]
		@in_ww_username			= 'VTRBRETT'				
	,	@in_wh_id				= 'DE'						
	,	@in_date_range			= 'EOESTART'				
	,	@in_promise_date_start	= '2025-08-01 00:00:00.000'
	,	@in_promise_date_end	= '2025-08-30 00:00:00.000'
	,	@in_rel_only			= 1						
	,	@in_max_cube			= '3700'					
	,	@in_max_orders			= '3'						
	,	@in_carrier				= ''						
	,	@in_service_level		= ''						
	,	@in_item_number			= ''						
	,	@in_transit_days		= ''						
	,	@in_max_sku_count		= '10'						
	,	@in_customer			= '5105'					
	,	@in_filter				= 'AMZHVGRP'				
	,	@in_load_number			= ''						
	,	@in_max_piece_count		= ''						
	,	@in_pack_stage_loc		= 'AMZHVSTG1'				
	,	@in_ship_today_only		= 0
	,	@in_past_due_only		= 1
	,	@in_vas_req				= 0						
	,	@in_packing_list_req	= 0
	,	@in_debug				= 1

	--debug of 1 to show order temp tables
	

ROLLBACK TRAN	
-- 
************************************************************************************************************************        
-- Changelog (User / Date / Comments):    
ZRB - 2023.08.18 - Created
BCD - 2024.04.05 - Added in_date_range paramter to determine which date ranges to search against. Parameter sniffing. (HJ-8657)
PCB - 2024.05.07 - Show items in wave (HJ-8861)
PCB - 2024.05.13 - Show items correctly on wave (HJ-8917)
PCB - 2024.05.16 - Added item check for groups (HJ-8954)
BCD - 2025.03.15 - Add filters for VAS and packing list. Support multi-SKU recipes. (HJ-10896)
BCD - 2025.04.17 - Adjusted profile grouping logic (HJ-11365)
BCD - 2025.04.28 - Use @order_profile_id in existing check not @profile_id (HJ-11418)
BMV	- 2025.08.04 - Re-written to eliminate cursors and RBAR operations (HJ-11947)
				   Implemented running totals with window functions for group assignment and for running calculations
				   Removed the complex nested cursor logic and replaced with CTEs instead of multiple cursor loops, that handle:
					   Order sequencing
					   Group assignment based on running totals
					   Inventory validation
					   Full case quantity checks
					   Simplified the VAS filtering logic
TODO: 
1) ADD DEBUG CODE
2) Verification 
3) Results Validation
4) Edge Cases 
5) SIDE BY SIDE Validation

************************************************************************************************************************/ 

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_ww_hv_waving_report_BMV]
	@in_ww_username						NVARCHAR(50),
	@in_wh_id							NVARCHAR(30),
	@in_date_range						NVARCHAR(10),
	@in_promise_date_start				NVARCHAR(30),
	@in_promise_date_end				NVARCHAR(30),
	@in_rel_only						INT, 
	@in_max_cube						NVARCHAR(30),
	@in_max_orders						NVARCHAR(30),
	@in_carrier							NVARCHAR(30),
	@in_service_level					NVARCHAR(30),
	@in_item_number						NVARCHAR(30),
	@in_transit_days					NVARCHAR(10),
	@in_max_sku_count					NVARCHAR(30),
	@in_customer						NVARCHAR(30),
	@in_filter							NVARCHAR(30),
	@in_load_number						NVARCHAR(30),
	@in_max_piece_count					NVARCHAR(30),
	@in_pack_stage_loc					NVARCHAR(30) = null,
	@in_ship_today_only					INT,
    @in_past_due_only					INT,					
	@in_vas_req							INT = 0,
    @in_packing_list_req				INT = 0,
	@in_debug							INT = 0,
	@in_debug_group						INT = 0
AS
BEGIN

SET NOCOUNT ON
BEGIN TRY

	/* Parameter validation and setup */
	DECLARE
		@local_ww_username			NVARCHAR(50) = @in_ww_username			
	,	@local_wh_id				NVARCHAR(30) = @in_wh_id				
	,	@local_date_range			NVARCHAR(10) = @in_date_range			
	,	@local_date_start			NVARCHAR(30) = @in_promise_date_start	
	,	@local_date_end				NVARCHAR(30) = @in_promise_date_end		
	,	@local_rel_only				INT 		 = @in_rel_only				
	,	@local_max_cube				NVARCHAR(30) = @in_max_cube				
	,	@local_max_orders			NVARCHAR(30) = @in_max_orders			
	,	@local_carrier				NVARCHAR(30) = @in_carrier				
	,	@local_service_level		NVARCHAR(30) = @in_service_level		
	,	@local_item_number			NVARCHAR(30) = @in_item_number			
	,	@local_transit_days			NVARCHAR(10) = @in_transit_days			
	,	@local_max_sku_count		NVARCHAR(30) = @in_max_sku_count		
	,	@local_customer				NVARCHAR(30) = @in_customer				
	,	@local_filter				NVARCHAR(30) = @in_filter				
	,	@local_load_number			NVARCHAR(30) = @in_load_number			
	,	@local_max_piece_count		NVARCHAR(30) = @in_max_piece_count		
	,	@local_pack_stage_loc		NVARCHAR(30) = @in_pack_stage_loc		
	,	@local_ship_today_only		INT			 = @in_ship_today_only		
	,	@local_past_due_only		INT			 = @in_past_due_only
	,	@local_packing_list_req		INT			 = @in_packing_list_req
	,	@local_vas_req				INT			 = @in_vas_req	
	,	@local_debug				INT			 = @in_debug				
	,	@local_debug_group			INT			 = @in_debug_group

	/* Parameter validation */
	IF TRY_CONVERT(FLOAT, @local_max_cube) IS NULL AND @local_max_cube <> ''
	BEGIN
		RAISERROR('Max Cube is not a valid number.', 16, 1);
		GOTO EXITLABEL
	END

	IF TRY_CONVERT(INT, @local_max_sku_count) IS NULL AND @local_max_sku_count <> ''
	BEGIN
		RAISERROR('Max SKU Count is not a valid number.', 16, 1);
		GOTO EXITLABEL
	END

	IF TRY_CONVERT(INT, @local_max_piece_count) IS NULL AND @local_max_piece_count <> ''
	BEGIN
		RAISERROR('Max Pieces is not a valid number.', 16, 1);
		GOTO EXITLABEL
	END

	IF TRY_CONVERT(INT, @local_transit_days) IS NULL AND @local_transit_days <> ''
	BEGIN
		RAISERROR('Transit Days is not a valid number.', 16, 1);
		GOTO EXITLABEL
	END

	/* Set defaults for empty parameters */
	IF @local_max_orders = '' SET @local_max_orders = '999'
	IF @local_max_piece_count = '' SET @local_max_piece_count = '999'

	/* Clean up previous data */
	DELETE FROM t_ww_hv_group_orders
	WHERE ww_username = @local_ww_username AND wh_id = @local_wh_id

	DELETE FROM t_ww_wave_build_add_to_wave
	WHERE ww_username = @local_ww_username AND wh_id = @local_wh_id

	/* Drop temp tables if they exist */
	DROP TABLE IF EXISTS #ranked_orders
	DROP TABLE IF EXISTS #eligible_orders
	DROP TABLE IF EXISTS #inventory_check
	DROP TABLE IF EXISTS #order_profiles
	DROP TABLE IF EXISTS #profile_groups
	DROP TABLE IF EXISTS #order_aggregates

	/* Create order aggregates table first to calculate window functions */
	CREATE TABLE #order_aggregates (
		  order_number		NVARCHAR(30)
		, order_sku_count		INT
		, order_total_pieces	INT
		INDEX IX_order_aggregates (order_number)
	);

	/* Calculate order-level aggregates separately */
	INSERT INTO #order_aggregates (
			  order_number		
			, order_sku_count		
			, order_total_pieces
			)
	SELECT 
		  ord.order_number
		, COUNT(DISTINCT odd.item_number) as order_sku_count
		, SUM(odd.qty/uom.conversion_factor) as order_total_pieces
	FROM t_order ord WITH (NOLOCK)
	INNER JOIN t_order_detail odd WITH (NOLOCK) 
		ON ord.wh_id = odd.wh_id 
		AND ord.order_number = odd.order_number
	INNER JOIN t_item_uom uom WITH (NOLOCK)
		ON odd.wh_id = uom.wh_id 
		AND odd.item_number = uom.item_number 
		AND odd.order_uom = uom.uom
	LEFT JOIN t_outbound_shipment_orders oso WITH (NOLOCK) 
		ON ord.order_number = oso.order_number 
		AND ord.wh_id = oso.wh_id
	LEFT JOIN t_outbound_load_shipments ols WITH (NOLOCK) 
		ON ols.shipment_number = oso.shipment_number 
		AND ols.wh_id = oso.wh_id
	INNER JOIN t_customer cus WITH (NOLOCK) 
		ON ord.customer_code = cus.customer_code  
	INNER JOIN t_customer_national nat WITH (NOLOCK) 
		ON cus.consolidated_customer_number = nat.customer_code
	LEFT OUTER JOIN t_problem_item pri WITH (NOLOCK)
		ON pri.wh_id = ord.wh_id 
		AND pri.order_number = ord.order_number
	INNER JOIN t_carrier car WITH (NOLOCK)
		ON ord.carrier_code = car.carrier_code
	INNER JOIN t_carrier_sl_matrix slm WITH (NOLOCK)
		ON slm.carrier_code_id = car.carrier_id
	INNER JOIN t_carrier_sl_group slg WITH (NOLOCK)
		ON slg.id = slm.sl_group_id AND slg.wh_id = ord.wh_id
	WHERE ord.wh_id = @local_wh_id
		AND (@local_load_number = '' OR ols.load_number = @local_load_number)
		AND	(
			    @local_date_range = 'NONE'
			OR (@local_date_range = 'PROMISE'		AND CAST(ord.promised_date AS DATE) BETWEEN @local_date_start AND @local_date_end)
			OR (@local_date_range = 'PLANNEDOUT'	AND CAST(ord.planned_outbound_date AS DATE) BETWEEN @local_date_start AND @local_date_end)
			OR (@local_date_range = 'EOESTART'		AND CAST(ord.eoe_ship_start_date AS DATE) BETWEEN @local_date_start AND @local_date_end)	
			OR (@local_date_range = 'EOEEND'		AND CAST(ord.eoe_ship_end_date AS DATE) BETWEEN @local_date_start AND @local_date_end)		
		)
		AND (@local_rel_only = 0 OR ord.ship_status = 'REL')
		AND (@local_carrier = '' OR ord.carrier_code = @local_carrier)
		AND (@local_item_number = '' OR (odd.item_number = @local_item_number))
		AND (@local_service_level = '' OR ord.carrier_code IN (	
			SELECT car2.carrier_code
			FROM t_carrier_sl_matrix slm2 WITH (NOLOCK)
			INNER JOIN t_carrier car2 WITH (NOLOCK) ON slm2.carrier_code_id = car2.carrier_id
			WHERE slm2.sl_group_id = @local_service_level))
		AND (@local_transit_days = '' OR ord.forecast_days = @local_transit_days)
		AND (@local_customer = '' OR nat.customer_code = @local_customer)
		AND ord.status NOT IN ('CANCELED', 'SHIPPED', 'LOADED', 'CRTNERROR', 'RELEASED')
		AND pri.unique_id IS NULL
		AND ord.wave_id IS NULL
		AND (@local_past_due_only = 0 OR (
			ISNULL(TRY_CAST(ord.eoe_ship_end_date AS DATE), '1900-01-01') < CAST(GETDATE() AS DATE) 
			OR ISNULL(TRY_CAST(ord.deliver_deadline AS DATE), '1900-01-01') < CAST(GETDATE() AS DATE)
		))
		AND (@local_ship_today_only = 0 OR (
			ISNULL(TRY_CAST(ord.eoe_ship_end_date AS DATE), '1900-01-01') <= CAST(GETDATE() AS DATE)
		))
		AND (
			(ISNULL(@local_packing_list_req, 0) = 0 AND ISNULL(nat.print_packing_slip_flag, N'') <> N'Y')
			OR (ISNULL(@local_packing_list_req, 0) = 1 AND ISNULL(nat.print_packing_slip_flag, N'') = N'Y')
		)
	GROUP BY ord.order_number

	/* Create initial ranked orders with a better structure */
	CREATE TABLE #ranked_orders (
		  wh_id					NVARCHAR(10)
		, order_number			NVARCHAR(30)
		, item_number			NVARCHAR(30)
		, uom					NVARCHAR(10)
		, cubic_volume			FLOAT
		, quantity				INT
		, pieces				INT
		, customer				NVARCHAR(50)
		, sl_group				NVARCHAR(100)
		, order_sku_count		INT
		, order_total_pieces	INT
		, conversion_factor		INT
		INDEX IX_ranked_orders_main (wh_id, sl_group, item_number, uom, pieces)
	);

	/* Now to populate ranked orders using the pre-calculated aggregates */ 
	INSERT INTO #ranked_orders(
		  wh_id				
		, order_number		
		, item_number		
		, uom				
		, cubic_volume		
		, quantity			
		, pieces			
		, customer			
		, sl_group			
		, order_sku_count	
		, order_total_pieces
		, conversion_factor	)
	SELECT 
		ord.wh_id,
		ord.order_number,
		odd.item_number,
		odd.order_uom,
		ord.cubic_volume,
		SUM(odd.qty) as quantity,
		SUM(odd.qty/uom.conversion_factor) as pieces,
		cus.customer_name,
		slg.sl_group,
		oa.order_sku_count,
		oa.order_total_pieces,
		uom.conversion_factor
	FROM t_order ord WITH (NOLOCK)
	INNER JOIN t_order_detail odd WITH (NOLOCK) 
		ON ord.wh_id = odd.wh_id 
		AND ord.order_number = odd.order_number
	INNER JOIN t_item_uom uom WITH (NOLOCK)
		ON odd.wh_id = uom.wh_id 
		AND odd.item_number = uom.item_number 
		AND odd.order_uom = uom.uom
	INNER JOIN #order_aggregates oa
		ON ord.order_number = oa.order_number
	LEFT JOIN t_outbound_shipment_orders oso WITH (NOLOCK) 
		ON ord.order_number = oso.order_number 
		AND ord.wh_id = oso.wh_id
	LEFT JOIN t_outbound_load_shipments ols WITH (NOLOCK) 
		ON ols.shipment_number = oso.shipment_number 
		AND ols.wh_id = oso.wh_id
	INNER JOIN t_customer cus WITH (NOLOCK) 
		ON ord.customer_code = cus.customer_code  
	INNER JOIN t_customer_national nat WITH (NOLOCK) 
		ON cus.consolidated_customer_number = nat.customer_code
	LEFT OUTER JOIN t_problem_item pri WITH (NOLOCK)
		ON pri.wh_id = ord.wh_id 
		AND pri.order_number = ord.order_number
	INNER JOIN t_carrier car WITH (NOLOCK)
		ON ord.carrier_code = car.carrier_code
	INNER JOIN t_carrier_sl_matrix slm WITH (NOLOCK)
		ON slm.carrier_code_id = car.carrier_id
	INNER JOIN t_carrier_sl_group slg WITH (NOLOCK)
		ON slg.id = slm.sl_group_id 
		AND slg.wh_id = ord.wh_id
	WHERE ord.wh_id = @local_wh_id
		AND (@local_load_number = '' OR ols.load_number = @local_load_number)
		AND	(
			    @local_date_range = 'NONE'
			OR (@local_date_range = 'PROMISE'		AND CAST(ord.promised_date AS DATE) BETWEEN @local_date_start AND @local_date_end)
			OR (@local_date_range = 'PLANNEDOUT'	AND CAST(ord.planned_outbound_date AS DATE) BETWEEN @local_date_start AND @local_date_end)
			OR (@local_date_range = 'EOESTART'		AND CAST(ord.eoe_ship_start_date AS DATE) BETWEEN @local_date_start AND @local_date_end)	
			OR (@local_date_range = 'EOEEND'		AND CAST(ord.eoe_ship_end_date AS DATE) BETWEEN @local_date_start AND @local_date_end)		
		)
		AND (@local_rel_only = 0 OR ord.ship_status = 'REL')
		AND (@local_carrier = '' OR ord.carrier_code = @local_carrier)
		AND (@local_item_number = '' OR (odd.item_number = @local_item_number))
		AND (@local_service_level = '' OR ord.carrier_code IN (	
			SELECT car2.carrier_code
			FROM t_carrier_sl_matrix slm2 WITH (NOLOCK)
			INNER JOIN t_carrier car2 WITH (NOLOCK) ON slm2.carrier_code_id = car2.carrier_id
			WHERE slm2.sl_group_id = @local_service_level))
		AND (@local_transit_days = '' OR ord.forecast_days = @local_transit_days)
		AND (@local_customer = '' OR nat.customer_code = @local_customer)
		AND ord.status NOT IN ('CANCELED', 'SHIPPED', 'LOADED', 'CRTNERROR', 'RELEASED')
		AND pri.unique_id IS NULL
		AND ord.wave_id IS NULL
		AND (@local_past_due_only = 0 OR (
			ISNULL(TRY_CAST(ord.eoe_ship_end_date AS DATE), '1900-01-01') < CAST(GETDATE() AS DATE) 
			OR ISNULL(TRY_CAST(ord.deliver_deadline AS DATE), '1900-01-01') < CAST(GETDATE() AS DATE)
		))
		AND (@local_ship_today_only = 0 OR (
			ISNULL(TRY_CAST(ord.eoe_ship_end_date AS DATE), '1900-01-01') <= CAST(GETDATE() AS DATE)
		))
		AND (
			(ISNULL(@local_packing_list_req, 0) = 0 AND ISNULL(nat.print_packing_slip_flag, N'') <> N'Y')
			OR (ISNULL(@local_packing_list_req, 0) = 1 AND ISNULL(nat.print_packing_slip_flag, N'') = N'Y')
		)
	GROUP BY ord.wh_id, ord.order_number, odd.item_number, odd.order_uom, ord.cubic_volume, 
			 cus.customer_name, slg.sl_group, uom.conversion_factor, oa.order_sku_count, oa.order_total_pieces

	IF @local_debug > 0
	BEGIN
		SELECT '' AS '#ranked_orders', *
		FROM #ranked_orders

		SELECT @local_max_piece_count AS '@local_max_piece_count'

		SELECT '' AS orders_too_many_pieces
			, order_number, SUM(pieces) AS sum_pieces
		FROM #ranked_orders
		GROUP BY order_number
		HAVING SUM(pieces) > @local_max_piece_count
	END

	/* #ranked orders checks via debug */
	IF ISNULL(@local_debug, 0) = 1
	BEGIN
		SELECT DISTINCT	ro.order_number, ovc.*
		FROM #ranked_orders ro WITH (NOLOCK)
		JOIN t_order_vas_code ovc WITH (NOLOCK) 
			ON	ovc.wh_id = ro.wh_id 
			AND ovc.order_number = ro.order_number
		WHERE ro.wh_id = @local_wh_id
	
		SELECT DISTINCT	ro.order_number, odvc.*
		FROM #ranked_orders ro WITH (NOLOCK)
		JOIN t_order_detail_vas_code odvc WITH (NOLOCK) 
			ON	odvc.wh_id = ro.wh_id 
			AND odvc.order_number = ro.order_number
		WHERE ro.wh_id = @local_wh_id

		SELECT DISTINCT	ro.order_number, vs.*
		FROM #ranked_orders ro WITH (NOLOCK)
		INNER JOIN t_order orm WITH (NOLOCK)
			ON	orm.wh_id = ro.wh_id
			AND orm.order_number = ro.order_number
		INNER JOIN t_order_detail ord WITH (NOLOCK)
			ON  orm.wh_id = ord.wh_id
			AND orm.order_number = ord.order_number
			AND ord.ord_qty >= 0
		INNER JOIN t_customer cus WITH (NOLOCK)
			ON  orm.customer_code = cus.customer_code
		LEFT JOIN t_vas_set vs WITH (NOLOCK)
			ON  vs.wh_id = orm.wh_id
			AND (vs.customer_code = '%' OR cus.consolidated_customer_number LIKE vs.customer_code)			
			AND (vs.ship_to = '%' OR orm.customer_code LIKE vs.ship_to)										
			AND (vs.promo_id = '%' OR orm.promo_id LIKE vs.promo_id OR orm.promo_id_2 LIKE vs.promo_id OR orm.promo_id_3 LIKE vs.promo_id)
			AND (vs.item_number = '%' OR ord.item_number LIKE vs.item_number)
			AND (vs.effective_date IS NULL OR vs.effective_date <= orm.promised_date)
			AND (vs.end_date IS NULL OR vs.end_date >= orm.promised_date)
		LEFT JOIN t_whse_control wc WITH (NOLOCK)
			ON	wc.wh_id = ro.wh_id
			AND wc.control_type = 'AUTO_VAS_ASSIGN'	
		WHERE ro.wh_id = @local_wh_id
			AND ISNULL(wc.f1, N'') = '1'
	END

	/* Remove orders that exceed limits */
	DELETE FROM #ranked_orders 
	WHERE order_sku_count > CAST(@local_max_sku_count AS INT)
	   OR order_total_pieces > CAST(@local_max_piece_count AS INT)

	/* Handle VAS filtering in set-based approach */
	IF ISNULL(@local_vas_req, 0) = 0
		BEGIN
			/* Remove orders with VAS when VAS not required */
			DELETE ro FROM #ranked_orders ro
			WHERE EXISTS (
				SELECT 1 
				FROM t_order_vas_code ovc WITH (NOLOCK) 
				WHERE ovc.wh_id = ro.wh_id 
				AND ovc.order_number = ro.order_number
			)
			OR EXISTS (
				SELECT 1 
				FROM t_order_detail_vas_code odvc WITH (NOLOCK) 
				WHERE odvc.wh_id = ro.wh_id 
				AND odvc.order_number = ro.order_number
			)
		END
	ELSE
		BEGIN
			/* Remove orders without VAS when VAS required */
			DELETE ro 
			FROM #ranked_orders ro
			WHERE NOT EXISTS (
				SELECT 1 FROM t_order_vas_code ovc WITH (NOLOCK) 
				WHERE ovc.wh_id = ro.wh_id AND ovc.order_number = ro.order_number
			)
			AND NOT EXISTS (
				SELECT 1 
				FROM t_order_detail_vas_code odvc WITH (NOLOCK) 
				WHERE odvc.wh_id = ro.wh_id 
				AND odvc.order_number = ro.order_number
			)
		END

	/* Create inventory availability table */
	CREATE TABLE #inventory_check (
		  item_number		NVARCHAR(30)
		, available_qty		INT
		INDEX IX_inventory_item (item_number)
	);

	INSERT INTO #inventory_check(
		  item_number	
		, available_qty	)
	SELECT 
		sto.item_number,
		SUM(sto.actual_qty) as available_qty
	FROM t_stored_item sto WITH (NOLOCK)
	INNER JOIN t_location loc WITH (NOLOCK)
		ON sto.wh_id = loc.wh_id 
		AND sto.location_id = loc.location_id
	WHERE sto.wh_id = @local_wh_id
		AND loc.type IN ('I', 'M')
		AND sto.item_number IN (SELECT item_number 
								FROM #ranked_orders)
	GROUP BY sto.item_number

	-- Create order profiles for grouping logic
	CREATE TABLE #order_profiles (
		order_number NVARCHAR(30),
		profile_signature NVARCHAR(4000),
		sl_group NVARCHAR(100),
		sku_count INT,
		cubic_volume FLOAT,
		total_pieces INT,
		INDEX IX_profile_sig (profile_signature, sl_group)
	);

	INSERT INTO #order_profiles(
		  order_number	
		, profile_signature				
		, sl_group		
		, sku_count		
		, cubic_volume	
		, total_pieces)
	SELECT 
		  ro.order_number
		/* Create a signature based on items and UOMs for this order */
		, STRING_AGG(CONCAT(ro.item_number, ':', ro.uom), '|') WITHIN GROUP (ORDER BY ro.item_number, ro.uom) as profile_signature
		, ro.sl_group
		, ro.order_sku_count
		, ro.cubic_volume
		, ro.order_total_pieces
	FROM #ranked_orders ro
	GROUP BY ro.order_number, ro.sl_group, ro.order_sku_count, ro.cubic_volume, ro.order_total_pieces

	/* Create profile groups using window functions instead of cursors */
	CREATE TABLE #profile_groups (
		  group_id				INT IDENTITY(1,1)
		, profile_signature		NVARCHAR(4000)
		, sl_group				NVARCHAR(100)
		, order_count			INT
		, total_cube			FLOAT
		, total_pieces			INT
		, sku_count				INT
	);

	-- Use a CTE to create groups based on running totals
	WITH OrderSequence AS (
		SELECT 
			  op.order_number
			, op.profile_signature				
			, op.sl_group		
			, op.sku_count		
			, op.cubic_volume
			, op.total_pieces
			, ROW_NUMBER() OVER (PARTITION BY op.profile_signature, op.sl_group ORDER BY op.order_number) as seq_num
		FROM #order_profiles op
		INNER JOIN #ranked_orders ro 
			ON op.order_number = ro.order_number
		-- Only include orders where we have sufficient inventory
		WHERE NOT EXISTS (
			SELECT 1 
			FROM #ranked_orders ro2 
			INNER JOIN #inventory_check ic 
				ON ro2.item_number = ic.item_number
			WHERE ro2.order_number = op.order_number
			GROUP BY ro2.order_number
			HAVING SUM(ro2.quantity) > MIN(ic.available_qty)
		)
	),
	GroupAssignment AS (
		SELECT 
			os.order_number
          , os.profile_signature
          , os.sl_group
          , os.sku_count
          , os.cubic_volume
          , os.total_pieces
          , os.seq_num
			/* Calculate running totals to determine group breaks */
		  , SUM(CASE WHEN cubic_volume <= CAST(@local_max_cube AS FLOAT) THEN cubic_volume ELSE 0 END) 
				OVER (PARTITION BY profile_signature, sl_group ORDER BY seq_num) as running_cube
		 , ROW_NUMBER() OVER (PARTITION BY profile_signature, sl_group ORDER BY seq_num) as running_count
			/* Create group boundaries when limits are exceeded */
		 , (ROW_NUMBER() OVER (PARTITION BY profile_signature, sl_group ORDER BY seq_num) - 1) 
				/ CAST(@local_max_orders AS INT) as group_partition
		FROM OrderSequence os 
	)
	INSERT INTO #profile_groups (
		  profile_signature
		, sl_group
		, order_count
		, total_cube
		, total_pieces
		, sku_count)
	SELECT 
		profile_signature,
		sl_group,
		COUNT(*) as order_count,
		SUM(cubic_volume) as total_cube,
		SUM(total_pieces) as total_pieces,
		MAX(sku_count) as sku_count
	FROM GroupAssignment
	WHERE running_cube <= CAST(@local_max_cube AS FLOAT)
		AND running_count <= CAST(@local_max_orders AS INT)
	GROUP BY profile_signature, sl_group, group_partition

	/* Create final eligible orders table */
	CREATE TABLE #eligible_orders (
		  wh_id			NVARCHAR(10)
		, order_number	NVARCHAR(30)
		, item_number	NVARCHAR(30)
		, customer		NVARCHAR(50)
		, group_id		INT
		INDEX IX_eligible_group (group_id)
	);

	/* Insert eligible orders based on the profile groups */
	INSERT INTO #eligible_orders(
		  wh_id			
		, order_number	
		, item_number	
		, customer		
		, group_id)
	SELECT 
		ro.wh_id,
		ro.order_number,
		ro.item_number,
		ro.customer,
		pg.group_id
	FROM #ranked_orders ro
	INNER JOIN #order_profiles op 
		ON ro.order_number = op.order_number
	INNER JOIN #profile_groups pg 
		ON op.profile_signature = pg.profile_signature 
		AND op.sl_group = pg.sl_group
	/* Ensure full case quantities */
	WHERE EXISTS (
		SELECT 1
		FROM #ranked_orders ro2
		WHERE ro2.order_number = ro.order_number
			AND ro2.item_number = ro.item_number
		GROUP BY ro2.item_number, ro2.conversion_factor
		HAVING SUM(ro2.quantity) % MAX(ro2.conversion_factor) = 0
	)

	/* Debug output */
	IF @local_debug > 0
	BEGIN
		SELECT '#ranked_orders' as table_name, * FROM #ranked_orders
		SELECT '#order_profiles' as table_name, * FROM #order_profiles  
		SELECT '#profile_groups' as table_name, * FROM #profile_groups
		SELECT '#eligible_orders' as table_name, * FROM #eligible_orders
	END

	/* Final results query (same as original but optimized a bit) */
	SELECT
		eor.wh_id,
		eor.group_id,
		CAST(MIN(ord.promised_date) AS datetime) AS promised_date,
		CAST(MIN(ord.planned_outbound_date) AS datetime) AS planned_outbound_date,
		CAST(MIN(ord.eoe_ship_start_date) AS datetime) AS eoe_ship_start_date,
		CAST(MIN(ord.eoe_ship_end_date) AS datetime) AS eoe_ship_end_date,
		STUFF((SELECT DISTINCT ',' + CAST(slg.sl_group AS NVARCHAR(MAX))
				FROM #eligible_orders eor4
				INNER JOIN t_order orm WITH (NOLOCK) 
					ON orm.wh_id = eor4.wh_id 
					AND orm.order_number = eor4.order_number 
				INNER JOIN t_carrier car WITH (NOLOCK) 
					ON orm.carrier_code = car.carrier_code
				INNER JOIN t_carrier_sl_matrix slm WITH (NOLOCK) 
					ON slm.carrier_code_id = car.carrier_id
				INNER JOIN t_carrier_sl_group slg WITH (NOLOCK) 
					ON slg.id = slm.sl_group_id 
					AND slg.wh_id = orm.wh_id
				WHERE eor4.wh_id = eor.wh_id AND eor4.group_id = eor.group_id
				FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS service_level,
		(SELECT SUM(orm.forecast_gelpacks)
		 FROM t_order orm WITH (NOLOCK)
		 WHERE orm.wh_id = @local_wh_id
			AND orm.order_number IN (SELECT order_number 
									 FROM #eligible_orders 
									 WHERE wh_id = eor.wh_id 
										AND group_id = eor.group_id)
		) AS total_gelpacks,
		COUNT(DISTINCT ord.order_number) AS total_order_count,
		(SELECT COUNT(DISTINCT pkd.container_id)
		 FROM #eligible_orders eor_container WITH (NOLOCK)
		 INNER JOIN t_pick_detail_cartonize pkd WITH (NOLOCK) 
			ON eor_container.wh_id = pkd.wh_id 
			AND eor_container.order_number = pkd.order_number
		 WHERE eor_container.wh_id = eor.wh_id 
			AND eor_container.group_id = eor.group_id
		) AS container_count,
		SUM(odd.qty/uom.conversion_factor) AS piece_count,
		(SELECT SUM(orm.cubic_volume)
		 FROM t_order orm WITH (NOLOCK)
		 WHERE orm.wh_id = @local_wh_id
			AND orm.order_number IN (SELECT order_number 
									 FROM #eligible_orders 
									 WHERE wh_id = eor.wh_id 
										AND group_id = eor.group_id)
		) AS total_cube,
		COUNT(DISTINCT odd.item_number) AS total_skus,
		STRING_AGG(CAST(eor.order_number AS NVARCHAR(MAX)), ',') AS order_numbers,
		STRING_AGG(CAST(eor.customer AS NVARCHAR(MAX)), ',') AS customers,
		'Orders' AS orders_link,
		@local_pack_stage_loc as pack_stage_loc,
		STRING_AGG(odd.item_number, ', ') AS items
	FROM #eligible_orders eor WITH (NOLOCK)
	INNER JOIN t_order ord WITH (NOLOCK) 
		ON eor.wh_id = ord.wh_id 
		AND eor.order_number = ord.order_number
	INNER JOIN t_order_detail odd WITH (NOLOCK) 
		ON ord.wh_id = odd.wh_id 
		AND ord.order_number = odd.order_number 
		AND eor.item_number = odd.item_number
	INNER JOIN t_item_uom uom WITH (NOLOCK) 
		ON odd.wh_id = uom.wh_id 
		AND odd.item_number = uom.item_number 
		AND odd.order_uom = uom.uom
	WHERE ISNULL(odd.cancel_qty, 0) = 0
	GROUP BY eor.wh_id, eor.group_id, ord.wh_id
	ORDER BY eor.group_id

	/* Insert into tracking table */ 
	INSERT INTO t_ww_hv_group_orders (
		  group_id
		, order_number
		, ww_username
		, wh_id)
	SELECT group_id
		, order_number
		, @local_ww_username
		, @local_wh_id
	FROM #eligible_orders;

	/* Cleanup */ 
	DROP TABLE IF EXISTS #ranked_orders;
	DROP TABLE IF EXISTS #eligible_orders;
	DROP TABLE IF EXISTS #inventory_check;
	DROP TABLE IF EXISTS #order_profiles;
	DROP TABLE IF EXISTS #profile_groups;

END TRY

BEGIN CATCH
	IF @@TRANCOUNT > 0 ROLLBACK TRAN
		
	DECLARE @ErrorMessage NVARCHAR(4000);
    DECLARE @ErrorSeverity INT;
    DECLARE @ErrorState INT;

    SELECT 
        @ErrorMessage = ERROR_MESSAGE(),
        @ErrorSeverity = ERROR_SEVERITY(),
        @ErrorState = ERROR_STATE();

    RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
END CATCH

EXITLABEL:
END
