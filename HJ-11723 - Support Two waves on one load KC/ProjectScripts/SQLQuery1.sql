SELECT *
FROM t_oso_logging WITH (NOLOCK)
WHERE order_number IN ('85263933.01')
ORDER BY insert_time