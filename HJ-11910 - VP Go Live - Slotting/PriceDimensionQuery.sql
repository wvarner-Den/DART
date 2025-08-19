USE AAD 
GO
-- price dimension
SELECT  uomcs.wh_id
     ,  uomcs.item_number
     ,  mas.price
     ,  uomcs.length			cs_length		
     ,  uomcs.width				cs_width
     ,  uomcs.height			cs_height
     ,  uomcs.package_weight	cs_weight
     ,  uombx.length			bx_length		
     ,  uombx.width				bx_width
     ,  uombx.height			bx_height
     ,  uombx.package_weight	bx_weight
     ,  uomea.length			ea_length		
     ,  uomea.width				ea_width
     ,  uomea.height			ea_height
     ,  uomea.package_weight	ea_weight
	 --,	uombx.units_per_layer	ti
	 --,	uomea.layers_per_uom	hi

FROM t_item_master mas WITH (NOLOCK)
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
AND uomcs.item_number = 'FEU14435'


SELECT * FROM dbo.t_ssis_item_price_dimensions WITH (NOLOCK)
WHERE wh_id = 'VP'
AND item_number = 'FEU14435'



SELECT * FROM [dbo].[t_ssis_item_slotting] WITH (NOLOCK) WHERE wh_id = 'VP' AND item_number = 'FEU14435'