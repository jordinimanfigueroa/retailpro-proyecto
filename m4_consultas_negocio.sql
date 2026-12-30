-- Motor utilizado: MySQL 26.10.0 --
 
-- Pre-entrega: Consultas SQL de negocio --
-- Base de datos: Ventas_Tech_DB (creada en la pre-entrega 3) --
USE Ventas_Tech_DB;
 
-- CONSULTA 1: RESUMEN EJECUTIVO MENSUAL --
SELECT
  MONTH(fecha_venta) AS mes,
  SUM(cantidad * precio_unitario) AS total_facturado,
  COUNT(*) AS cantidad_pedidos,
  ROUND(AVG(cantidad * precio_unitario), 2) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;
 
-- CONSULTA 2: RANKING DE PRODUCTOS --
SELECT
  id_producto,
  SUM(cantidad) AS unidades_vendidas,
  SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC
LIMIT 5;
 
-- CONSULTA 3: CLIENTES RECURRENTES --
SELECT
  id_cliente,
  COUNT(*) AS cantidad_pedidos,
  SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;
 
-- CONSULTA 4: PRODUCTOS POR ENCIMA / POR DEBAJO DEL PROMEDIO --
WITH totales_por_producto AS (
  SELECT
    id_producto,
    SUM(cantidad * precio_unitario) AS total_facturado
  FROM ventas
  GROUP BY id_producto
)
SELECT
  id_producto,
  total_facturado,
  CASE
    WHEN total_facturado > (SELECT AVG(total_facturado) FROM totales_por_producto)
      THEN 'Por encima'
    ELSE 'Por debajo'
  END AS comparacion_promedio
FROM totales_por_producto
ORDER BY total_facturado DESC;
 
-- HALLAZGOS --
 
-- 1. El producto 1 concentra el 55,9% de la facturación de marzo de 2024 (3.600 de 6.444) con solo 3 unidades vendidas. --
-- Acción: asegurar siempre su stock, porque quedarse sin ese producto frena más de la mitad de los ingresos. --
 
-- 2. El producto 2 es el más vendido en unidades (13), pero factura 364, muy por debajo del promedio por producto (1.074). --
-- Acción: ofrecerlo en combo con los productos 1 y 3, los únicos por encima del promedio, para subir el ticket promedio (644,40). --
 
-- 3. Los 5 clientes hicieron 2 pedidos cada uno, pero los clientes 1 y 5 concentran el 73,6% de la facturación (4.740 de 6.444). --
-- Acción: priorizar a esos dos clientes con seguimiento y ofertas propias, porque perder a uno afecta mucho las ventas. --
 
