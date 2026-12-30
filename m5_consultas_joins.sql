-- Motor utilizado: MySQL 26.10.0 --

-- Pre-entrega 5: Consultas con JOINs para el proyecto --

USE Ventas_Tech_DB;

-- CONSULTA 1: VISTA BASE DEL PROYECTO (INNER JOIN) --
-- Propósito: reunir en una sola fila los datos de cada venta, como fuente principal para Power BI. --
-- ciudad sirve para filtrar y nombre_categoria para agrupar. --
SELECT
  v.id_venta,
  v.fecha_venta,
  c.id_cliente,
  c.nombre AS nombre_cliente,
  c.ciudad,
  p.nombre_producto,
  cat.nombre_categoria,
  v.cantidad,
  v.precio_unitario,
  v.cantidad * v.precio_unitario AS total_venta
FROM ventas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
INNER JOIN productos p ON v.id_producto = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta;

-- Hallazgo: las 10 ventas suman 6.444 y Computación concentra 4.950, el 76,8% de la facturación. --
-- El negocio depende de una sola categoría: una baja en laptops o monitores afecta a casi todo el ingreso. --

-- DATOS DE PRUEBA: CASOS SIN VENTAS --
-- Son los registros que da la consigna. Sin ellos, las consultas 2 y 3 devuelven 0 filas. --
-- Estos INSERT se ejecutan una sola vez: si se repiten, MySQL avisa que los registros ya existen. --
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
  (6, 'Julián Ortiz', 'julian@mail.com', 'Salta',   '2024-03-20'),
  (7, 'Sofía Paz',    'sofia@mail.com',  'Neuquén', '2024-03-22');

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
  (7, 'Webcam HD', 2, 65.00, 25, 1);

-- CONSULTA 2: CLIENTES SIN VENTAS (LEFT JOIN) --
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte. --
SELECT
  c.nombre,
  c.email,
  c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro;
-- Hallazgo: 2 de los 7 clientes registrados nunca compraron (Julián Ortiz y Sofía Paz), y son los 2 últimos en registrarse. --
-- CRM puede contactarlos con una oferta de primera compra, porque su registro es reciente. --

-- CONSULTA 3: PRODUCTOS SIN VENTAS (LEFT JOIN) --
-- Propósito: detectar artículos del catálogo sin movimiento, para que el área de producto los revise. --
SELECT
  p.nombre_producto,
  cat.nombre_categoria,
  p.precio
FROM productos p
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas v ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL
ORDER BY p.nombre_producto;
-- Hallazgo: 1 de los 7 productos no tiene ventas: la Webcam HD, de Accesorios, con precio 65. --
-- Producto tiene 25 unidades en stock sin movimiento: puede promocionarla junto con las laptops o revisar si sigue en catálogo. --

-- CONSULTA 4: CONSOLIDADO POR CANAL (UNION ALL) --
-- Propósito: comparar cuánto se vende a clientes de Buenos Aires y cuánto a clientes del interior. --
-- canal no existe en las tablas: se crea como texto fijo en cada SELECT, según la ciudad del cliente. --
SELECT
  canal,
  SUM(total) AS total_canal
FROM (
  SELECT v.fecha_venta, v.cantidad * v.precio_unitario AS total, 'Buenos Aires' AS canal
  FROM ventas v
  INNER JOIN clientes c ON v.id_cliente = c.id_cliente
  WHERE c.ciudad = 'Buenos Aires'
  UNION ALL
  SELECT v.fecha_venta, v.cantidad * v.precio_unitario AS total, 'Interior' AS canal
  FROM ventas v
  INNER JOIN clientes c ON v.id_cliente = c.id_cliente
  WHERE c.ciudad <> 'Buenos Aires'
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;
-- Hallazgo: el interior vende más (3.804, el 59%), pero reparte ese total entre 4 clientes. --
-- Buenos Aires suma 2.640 (el 41%) con una sola clienta, María López: perderla dejaría a ese canal sin ventas. --
