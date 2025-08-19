USE AAD 
GO 
--Slotting

SELECT uomcs.wh_id					[wh_id]
      , uomcs.item_number			[item_number]
      , fwd.location_id				[forward_location]
      , fwd.uom
      , uomcs.units_per_layer
      , uomcs.layers_per_uom
      , minimum_trigger_qty
      , maximum_replenishment_qty
      , uomcs.scannable_flag		AS	cs_scannable_flag
      , uombx.scannable_flag		AS	bx_scannable_flag
      , uomea.scannable_flag		AS	ea_scannable_flag
      , uomcs.cartonization_flag	AS	cs_cartonization_flag
      , uombx.cartonization_flag	AS	bx_cartonization_flag
      , uomea.cartonization_flag	AS	ea_cartonization_flag
      , protective_packaging_flag
      , uomcs.conveyable			AS	cs_conveyable
      , uombx.conveyable			AS	bx_conveyable
      , uomea.conveyable			AS	ea_conveyable
FROM t_item_master mas WITH (NOLOCK)
    JOIN t_fwd_pick fwd WITH (NOLOCK)
        ON mas.item_number = fwd.item_number
           AND mas.wh_id = fwd.wh_id
    LEFT JOIN t_item_uom uomcs WITH (NOLOCK)
        ON uomcs.wh_id = mas.wh_id
           AND uomcs.item_number = mas.item_number
           AND uomcs.uom = 'CS'
    LEFT JOIN t_item_uom uombx WITH (NOLOCK)
        ON uombx.wh_id = mas.wh_id
           AND uombx.item_number = mas.item_number
           AND uombx.uom = 'BX'
    LEFT JOIN t_item_uom uomea WITH (NOLOCK)
        ON uomea.wh_id = mas.wh_id
           AND uomea.item_number = mas.item_number
           AND uomea.uom = 'EA'
WHERE mas.wh_id = 'VP'
ORDER BY mas.item_number;


SELECT  units_per_layer, layers_per_uom, *  FROM dbo.t_item_uom WITH (NOLOCK) WHERE wh_id = 'VP'




