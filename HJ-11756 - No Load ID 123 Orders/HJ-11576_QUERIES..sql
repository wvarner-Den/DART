/***********************************************************************************************************************        
--   
-- Database: AAD
-- Tables: t_order, t_outbound_shipment_orders, t_outbound_load_shipment , t_outbound_load
-- Programmer: Zach Barnes  
-- Description:This upper part checks that the order has shipment numbers based on orders from the Retail Opco
-- the lower part inserts records into t_outbound_load_shipments using a load_number provided by the retail opco  
-- 
************************************************************************************************************************        
--Changelog (User / Date / Comments):      
--	BMV		20250106	Initial Creation  
************************************************************************************************************************/        


SELECT ord.status,
       oso.*
FROM t_order ord WITH (NOLOCK)
    LEFT OUTER JOIN t_outbound_shipment_orders oso WITH (NOLOCK)
        ON ord.order_number = oso.order_number
           AND ord.wh_id = oso.wh_id
    LEFT OUTER JOIN t_outbound_load_shipments ols WITH (NOLOCK)
        ON oso.shipment_number = ols.shipment_number
           AND oso.wh_id = ols.wh_id
    LEFT OUTER JOIN t_outbound_load ol WITH (NOLOCK)
        ON ols.load_number = ol.load_number
           AND ols.wh_id = ol.wh_id
WHERE ord.order_number IN ( '85427663.01', '85427664.01', '85427665.01', '85427667.01' );
-- INSERT AS MANY AS NECESSARY FROM THE SPREADSHEET

BEGIN TRANSACTION 

INSERT INTO [dbo].[t_outbound_load_shipments]
           ([wh_id]
           ,[load_number]
           ,[shipment_number])
     VALUES
           ('RE'
           ,'106356'
           ,'1358325')

INSERT INTO [dbo].[t_outbound_load_shipments]
           ([wh_id]
           ,[load_number]
           ,[shipment_number])
     VALUES
           ('RE'
           ,'106356'
           ,'1358324')

INSERT INTO [dbo].[t_outbound_load_shipments]
           ([wh_id]
           ,[load_number]
           ,[shipment_number])
     VALUES
           ('RE'
           ,'106356'
           ,'1358323')

ROLLBACK TRANSACTION
-- COMMIT TRANSACTIONM
