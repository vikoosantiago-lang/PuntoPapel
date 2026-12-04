-- Archivo unificado. Root; ejecutar desde la carpeta descomprimida usando SOURCE con ruta absoluta.
-- Actividad 1. Ejecutar como root. MySQL 8.0.16+. No borra datos ni cuentas previas.
USE puntopapel;
CREATE ROLE IF NOT EXISTS 'pp3_rol_admin'@'%';
CREATE ROLE IF NOT EXISTS 'pp3_rol_almacenista'@'%';
CREATE ROLE IF NOT EXISTS 'pp3_rol_cajero'@'%';
CREATE ROLE IF NOT EXISTS 'pp3_rol_auditor'@'%';
CREATE ROLE IF NOT EXISTS 'pp3_rol_portal'@'%';
CREATE USER IF NOT EXISTS 'pp3_admin'@'localhost'
IDENTIFIED BY 'CAMBIAR_CLAVE_ADMIN';

CREATE USER IF NOT EXISTS 'pp3_almacenista'@'localhost'
IDENTIFIED BY 'CAMBIAR_CLAVE_ALMACENISTA';

CREATE USER IF NOT EXISTS 'pp3_cajero'@'localhost'
IDENTIFIED BY 'CAMBIAR_CLAVE_CAJERO';

CREATE USER IF NOT EXISTS 'pp3_auditor'@'localhost'
IDENTIFIED BY 'CAMBIAR_CLAVE_AUDITOR';

CREATE USER IF NOT EXISTS 'pp3_portal'@'localhost'
IDENTIFIED BY 'CAMBIAR_CLAVE_PORTAL';

CREATE USER IF NOT EXISTS 'pp3_login'@'localhost'
IDENTIFIED BY 'CAMBIAR_CLAVE_LOGIN';

CREATE USER IF NOT EXISTS 'pp3_trigger'@'localhost'
IDENTIFIED BY 'CAMBIAR_CLAVE_TRIGGER'
ACCOUNT LOCK;

CREATE USER IF NOT EXISTS 'pp3_backup'@'localhost'
IDENTIFIED BY 'CAMBIAR_CLAVE_BACKUP';
-- Si una cuenta pp3 ya existe se conserva su contraseña y sus permisos.
-- Revisar SHOW GRANTS antes de reutilizar cuentas pp3 que no sean de este paquete.

-- Actividad 2. Ejecutar como root después de 01.
USE puntopapel;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_pp3_catalogo AS SELECT p.id_producto,p.codigo_barras,p.nombre,p.presentacion,p.precio_venta,p.stock,c.nombre AS categoria,m.nombre AS marca FROM productos p JOIN categorias c ON c.id_categoria=p.id_categoria JOIN marcas m ON m.id_marca=p.id_marca WHERE p.activo=1;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_pp3_usuarios AS SELECT id_usuario,username,nombre_completo,email,id_rol,activo,ultimo_login,fecha_creacion FROM usuarios;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_pp3_clientes AS SELECT id_cliente,nombre,apellido,email,telefono,id_pais,activo,fecha_registro FROM clientes;
GRANT ALL PRIVILEGES ON puntopapel.* TO 'pp3_rol_admin'@'%';
GRANT SELECT ON puntopapel.paises TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.roles TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.categorias TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.marcas TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.proveedores TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.productos TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.compras TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.detalle_compras TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.ventas TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.detalle_ventas TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.pagos TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.envios TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.direcciones_cliente TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.auditoria TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.alertas_stock TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.v_pp3_usuarios TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.v_pp3_clientes TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.paises TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.roles TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.categorias TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.marcas TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.proveedores TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.productos TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.compras TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.detalle_compras TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.ventas TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.detalle_ventas TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.pagos TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.envios TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.direcciones_cliente TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.auditoria TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.alertas_stock TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.v_pp3_usuarios TO 'pp3_rol_auditor'@'%';
GRANT SELECT ON puntopapel.v_pp3_clientes TO 'pp3_rol_auditor'@'%';
GRANT INSERT, UPDATE ON puntopapel.productos TO 'pp3_rol_almacenista'@'%';
GRANT INSERT, UPDATE ON puntopapel.proveedores TO 'pp3_rol_almacenista'@'%';
GRANT INSERT, UPDATE ON puntopapel.compras TO 'pp3_rol_almacenista'@'%';
GRANT INSERT, UPDATE ON puntopapel.detalle_compras TO 'pp3_rol_almacenista'@'%';
GRANT UPDATE ON puntopapel.envios TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.v_pp3_catalogo TO 'pp3_rol_cajero'@'%';
GRANT SELECT ON puntopapel.v_pp3_usuarios TO 'pp3_rol_cajero'@'%';
GRANT SELECT ON puntopapel.v_pp3_clientes TO 'pp3_rol_cajero'@'%';
GRANT SELECT ON puntopapel.direcciones_cliente TO 'pp3_rol_cajero'@'%';
GRANT SELECT ON puntopapel.ventas TO 'pp3_rol_cajero'@'%';
GRANT SELECT ON puntopapel.detalle_ventas TO 'pp3_rol_cajero'@'%';
GRANT SELECT ON puntopapel.pagos TO 'pp3_rol_cajero'@'%';
GRANT SELECT ON puntopapel.envios TO 'pp3_rol_cajero'@'%';
GRANT INSERT ON puntopapel.ventas TO 'pp3_rol_cajero'@'%';
GRANT INSERT ON puntopapel.detalle_ventas TO 'pp3_rol_cajero'@'%';
GRANT INSERT ON puntopapel.pagos TO 'pp3_rol_cajero'@'%';
GRANT EXECUTE ON PROCEDURE puntopapel.sp_registrar_venta TO 'pp3_rol_cajero'@'%';
GRANT EXECUTE ON PROCEDURE puntopapel.sp_recibir_compra TO 'pp3_rol_almacenista'@'%';
GRANT SELECT ON puntopapel.v_pp3_catalogo TO 'pp3_rol_portal'@'%';
GRANT 'pp3_rol_admin'@'%' TO 'pp3_admin'@'localhost';
SET DEFAULT ROLE 'pp3_rol_admin'@'%' TO 'pp3_admin'@'localhost';
GRANT 'pp3_rol_almacenista'@'%' TO 'pp3_almacenista'@'localhost';
SET DEFAULT ROLE 'pp3_rol_almacenista'@'%' TO 'pp3_almacenista'@'localhost';
GRANT 'pp3_rol_cajero'@'%' TO 'pp3_cajero'@'localhost';
SET DEFAULT ROLE 'pp3_rol_cajero'@'%' TO 'pp3_cajero'@'localhost';
GRANT 'pp3_rol_auditor'@'%' TO 'pp3_auditor'@'localhost';
SET DEFAULT ROLE 'pp3_rol_auditor'@'%' TO 'pp3_auditor'@'localhost';
GRANT 'pp3_rol_portal'@'%' TO 'pp3_portal'@'localhost';
SET DEFAULT ROLE 'pp3_rol_portal'@'%' TO 'pp3_portal'@'localhost';
GRANT SELECT ON puntopapel.usuarios TO 'pp3_login'@'localhost';
GRANT SELECT ON puntopapel.roles TO 'pp3_login'@'localhost';
GRANT SELECT ON puntopapel.clientes TO 'pp3_login'@'localhost';
GRANT UPDATE(ultimo_login) ON puntopapel.usuarios TO 'pp3_login'@'localhost';
GRANT SELECT, INSERT, UPDATE, TRIGGER ON puntopapel.* TO 'pp3_trigger'@'localhost';
GRANT SELECT, LOCK TABLES, SHOW VIEW, EVENT, TRIGGER ON puntopapel.* TO 'pp3_backup'@'localhost';
-- GRANT y CREATE USER se aplican inmediatamente; FLUSH PRIVILEGES no es necesario.

-- Permiso para registrar ventas con transacciones desde PHP.
GRANT UPDATE (subtotal, total, estado)
ON puntopapel.ventas
TO 'pp3_rol_cajero'@'%';