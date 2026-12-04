-- Integrante 1. Ejecutar una vez, ANTES de instalar los triggers.
-- Si ya ejecutaste la demo anterior, estos registros se agregan con prefijo EQ.
-- Las cantidades de la guia se alcanzan en una base nueva; lo previo se conserva.
USE puntopapel;
DELIMITER $$
DROP PROCEDURE IF EXISTS cargar_seed_equipo$$
CREATE PROCEDURE cargar_seed_equipo()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    IF EXISTS (SELECT 1 FROM productos WHERE codigo_barras = 'EQ000001')
       OR EXISTS (SELECT 1 FROM ventas WHERE folio = 'EQ-V-0001') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El seed de equipo ya existe; no repetir';
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.triggers
               WHERE trigger_schema = 'puntopapel'
                 AND event_object_table IN ('productos','detalle_ventas')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Carga el seed antes de instalar los triggers';
    END IF;

INSERT INTO paises (iso2,iso3,nombre,nacionalidad,codigo_tel) SELECT 'US','USA','Estados Unidos','Estadounidense','+1' WHERE NOT EXISTS (SELECT 1 FROM paises WHERE iso2='US');
INSERT INTO paises (iso2,iso3,nombre,nacionalidad,codigo_tel) SELECT 'CO','COL','Colombia','Colombiana','+57' WHERE NOT EXISTS (SELECT 1 FROM paises WHERE iso2='CO');
INSERT INTO paises (iso2,iso3,nombre,nacionalidad,codigo_tel) SELECT 'AR','ARG','Argentina','Argentina','+54' WHERE NOT EXISTS (SELECT 1 FROM paises WHERE iso2='AR');
INSERT INTO paises (iso2,iso3,nombre,nacionalidad,codigo_tel) SELECT 'ES','ESP','España','Española','+34' WHERE NOT EXISTS (SELECT 1 FROM paises WHERE iso2='ES');
SET @mx = (SELECT id_pais FROM paises WHERE iso2='MX');
INSERT INTO categorias (nombre,descripcion) SELECT 'Manualidades','Articulos de Manualidades' WHERE NOT EXISTS (SELECT 1 FROM categorias WHERE nombre='Manualidades');
INSERT INTO categorias (nombre,descripcion) SELECT 'Oficina','Articulos de Oficina' WHERE NOT EXISTS (SELECT 1 FROM categorias WHERE nombre='Oficina');
INSERT INTO roles (nombre,descripcion,nivel_acceso) SELECT 'cliente','Cliente del portal',1 WHERE NOT EXISTS (SELECT 1 FROM roles WHERE nombre='cliente');
INSERT INTO marcas (nombre,id_pais) VALUES ('Marca Escolar EQ',@mx);
SET @m1=LAST_INSERT_ID();
INSERT INTO marcas (nombre,id_pais) VALUES ('Marca Escritura EQ',@mx);
SET @m2=LAST_INSERT_ID();
INSERT INTO marcas (nombre,id_pais) VALUES ('Marca Oficina EQ',@mx);
SET @m3=LAST_INSERT_ID();
INSERT INTO marcas (nombre,id_pais) VALUES ('Marca Arte EQ',@mx);
SET @m4=LAST_INSERT_ID();
INSERT INTO marcas (nombre,id_pais) VALUES ('Marca Papel EQ',@mx);
SET @m5=LAST_INSERT_ID();
INSERT INTO proveedores (nombre,id_pais,contacto,telefono) VALUES ('Proveedor EQ 1',@mx,'Contacto ficticio 1','4490000001');
SET @pr1=LAST_INSERT_ID();
INSERT INTO proveedores (nombre,id_pais,contacto,telefono) VALUES ('Proveedor EQ 2',@mx,'Contacto ficticio 2','4490000002');
SET @pr2=LAST_INSERT_ID();
INSERT INTO proveedores (nombre,id_pais,contacto,telefono) VALUES ('Proveedor EQ 3',@mx,'Contacto ficticio 3','4490000003');
SET @pr3=LAST_INSERT_ID();
INSERT INTO proveedores (nombre,id_pais,contacto,telefono) VALUES ('Proveedor EQ 4',@mx,'Contacto ficticio 4','4490000004');
SET @pr4=LAST_INSERT_ID();
INSERT INTO proveedores (nombre,id_pais,contacto,telefono) VALUES ('Proveedor EQ 5',@mx,'Contacto ficticio 5','4490000005');
SET @pr5=LAST_INSERT_ID();
INSERT INTO usuarios (username,password_hash,nombre_completo,email,id_rol)
VALUES ('empleado_eq_1','!SIN_LOGIN_WEB','Empleado ficticio 1','empleado_eq_1@example.com',(SELECT id_rol FROM roles WHERE nombre='admin'));
SET @u1=LAST_INSERT_ID();
INSERT INTO usuarios (username,password_hash,nombre_completo,email,id_rol)
VALUES ('empleado_eq_2','!SIN_LOGIN_WEB','Empleado ficticio 2','empleado_eq_2@example.com',(SELECT id_rol FROM roles WHERE nombre='almacenista'));
SET @u2=LAST_INSERT_ID();
INSERT INTO usuarios (username,password_hash,nombre_completo,email,id_rol)
VALUES ('empleado_eq_3','!SIN_LOGIN_WEB','Empleado ficticio 3','empleado_eq_3@example.com',(SELECT id_rol FROM roles WHERE nombre='cajero'));
SET @u3=LAST_INSERT_ID();
INSERT INTO usuarios (username,password_hash,nombre_completo,email,id_rol)
VALUES ('empleado_eq_4','!SIN_LOGIN_WEB','Empleado ficticio 4','empleado_eq_4@example.com',(SELECT id_rol FROM roles WHERE nombre='auditor'));
SET @u4=LAST_INSERT_ID();
INSERT INTO usuarios (username,password_hash,nombre_completo,email,id_rol)
VALUES ('empleado_eq_5','!SIN_LOGIN_WEB','Empleado ficticio 5','empleado_eq_5@example.com',(SELECT id_rol FROM roles WHERE nombre='admin'));
SET @u5=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Ana','Cliente EQ 1','cliente_eq_1@example.com',@mx,'2025-01-01');
SET @c1=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c1,'Casa','Calle de prueba 1','Aguascalientes','Aguascalientes','20000',@mx);
SET @d1=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Luis','Cliente EQ 2','cliente_eq_2@example.com',@mx,'2025-01-01');
SET @c2=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c2,'Casa','Calle de prueba 2','Aguascalientes','Aguascalientes','20000',@mx);
SET @d2=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Carlos','Cliente EQ 3','cliente_eq_3@example.com',@mx,'2025-01-01');
SET @c3=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c3,'Casa','Calle de prueba 3','Aguascalientes','Aguascalientes','20000',@mx);
SET @d3=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Maria','Cliente EQ 4','cliente_eq_4@example.com',@mx,'2025-01-01');
SET @c4=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c4,'Casa','Calle de prueba 4','Aguascalientes','Aguascalientes','20000',@mx);
SET @d4=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Pedro','Cliente EQ 5','cliente_eq_5@example.com',@mx,'2025-01-01');
SET @c5=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c5,'Casa','Calle de prueba 5','Aguascalientes','Aguascalientes','20000',@mx);
SET @d5=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Sofia','Cliente EQ 6','cliente_eq_6@example.com',@mx,'2025-01-01');
SET @c6=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c6,'Casa','Calle de prueba 6','Aguascalientes','Aguascalientes','20000',@mx);
SET @d6=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Jose','Cliente EQ 7','cliente_eq_7@example.com',@mx,'2025-01-01');
SET @c7=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c7,'Casa','Calle de prueba 7','Aguascalientes','Aguascalientes','20000',@mx);
SET @d7=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Elena','Cliente EQ 8','cliente_eq_8@example.com',@mx,'2025-01-01');
SET @c8=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c8,'Casa','Calle de prueba 8','Aguascalientes','Aguascalientes','20000',@mx);
SET @d8=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Diego','Cliente EQ 9','cliente_eq_9@example.com',@mx,'2025-01-01');
SET @c9=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c9,'Casa','Calle de prueba 9','Aguascalientes','Aguascalientes','20000',@mx);
SET @d9=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Lucia','Cliente EQ 10','cliente_eq_10@example.com',@mx,'2025-01-01');
SET @c10=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c10,'Casa','Calle de prueba 10','Aguascalientes','Aguascalientes','20000',@mx);
SET @d10=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Ana','Cliente EQ 11','cliente_eq_11@example.com',@mx,'2025-01-01');
SET @c11=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c11,'Casa','Calle de prueba 11','Aguascalientes','Aguascalientes','20000',@mx);
SET @d11=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Luis','Cliente EQ 12','cliente_eq_12@example.com',@mx,'2025-01-01');
SET @c12=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c12,'Casa','Calle de prueba 12','Aguascalientes','Aguascalientes','20000',@mx);
SET @d12=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Carlos','Cliente EQ 13','cliente_eq_13@example.com',@mx,'2025-01-01');
SET @c13=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c13,'Casa','Calle de prueba 13','Aguascalientes','Aguascalientes','20000',@mx);
SET @d13=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Maria','Cliente EQ 14','cliente_eq_14@example.com',@mx,'2025-01-01');
SET @c14=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c14,'Casa','Calle de prueba 14','Aguascalientes','Aguascalientes','20000',@mx);
SET @d14=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Pedro','Cliente EQ 15','cliente_eq_15@example.com',@mx,'2025-01-01');
SET @c15=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c15,'Casa','Calle de prueba 15','Aguascalientes','Aguascalientes','20000',@mx);
SET @d15=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Sofia','Cliente EQ 16','cliente_eq_16@example.com',@mx,'2025-01-01');
SET @c16=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c16,'Casa','Calle de prueba 16','Aguascalientes','Aguascalientes','20000',@mx);
SET @d16=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Jose','Cliente EQ 17','cliente_eq_17@example.com',@mx,'2025-01-01');
SET @c17=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c17,'Casa','Calle de prueba 17','Aguascalientes','Aguascalientes','20000',@mx);
SET @d17=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Elena','Cliente EQ 18','cliente_eq_18@example.com',@mx,'2025-01-01');
SET @c18=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c18,'Casa','Calle de prueba 18','Aguascalientes','Aguascalientes','20000',@mx);
SET @d18=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Diego','Cliente EQ 19','cliente_eq_19@example.com',@mx,'2025-01-01');
SET @c19=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c19,'Casa','Calle de prueba 19','Aguascalientes','Aguascalientes','20000',@mx);
SET @d19=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Lucia','Cliente EQ 20','cliente_eq_20@example.com',@mx,'2025-01-01');
SET @c20=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c20,'Casa','Calle de prueba 20','Aguascalientes','Aguascalientes','20000',@mx);
SET @d20=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Ana','Cliente EQ 21','cliente_eq_21@example.com',@mx,'2025-01-01');
SET @c21=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c21,'Casa','Calle de prueba 21','Aguascalientes','Aguascalientes','20000',@mx);
SET @d21=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Luis','Cliente EQ 22','cliente_eq_22@example.com',@mx,'2025-01-01');
SET @c22=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c22,'Casa','Calle de prueba 22','Aguascalientes','Aguascalientes','20000',@mx);
SET @d22=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Carlos','Cliente EQ 23','cliente_eq_23@example.com',@mx,'2025-01-01');
SET @c23=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c23,'Casa','Calle de prueba 23','Aguascalientes','Aguascalientes','20000',@mx);
SET @d23=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Maria','Cliente EQ 24','cliente_eq_24@example.com',@mx,'2025-01-01');
SET @c24=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c24,'Casa','Calle de prueba 24','Aguascalientes','Aguascalientes','20000',@mx);
SET @d24=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Pedro','Cliente EQ 25','cliente_eq_25@example.com',@mx,'2025-01-01');
SET @c25=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c25,'Casa','Calle de prueba 25','Aguascalientes','Aguascalientes','20000',@mx);
SET @d25=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Sofia','Cliente EQ 26','cliente_eq_26@example.com',@mx,'2025-01-01');
SET @c26=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c26,'Casa','Calle de prueba 26','Aguascalientes','Aguascalientes','20000',@mx);
SET @d26=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Jose','Cliente EQ 27','cliente_eq_27@example.com',@mx,'2025-01-01');
SET @c27=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c27,'Casa','Calle de prueba 27','Aguascalientes','Aguascalientes','20000',@mx);
SET @d27=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Elena','Cliente EQ 28','cliente_eq_28@example.com',@mx,'2025-01-01');
SET @c28=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c28,'Casa','Calle de prueba 28','Aguascalientes','Aguascalientes','20000',@mx);
SET @d28=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Diego','Cliente EQ 29','cliente_eq_29@example.com',@mx,'2025-01-01');
SET @c29=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c29,'Casa','Calle de prueba 29','Aguascalientes','Aguascalientes','20000',@mx);
SET @d29=LAST_INSERT_ID();
INSERT INTO clientes (nombre,apellido,email,id_pais,fecha_registro)
VALUES ('Lucia','Cliente EQ 30','cliente_eq_30@example.com',@mx,'2025-01-01');
SET @c30=LAST_INSERT_ID();
INSERT INTO direcciones_cliente (id_cliente,alias,calle,ciudad,estado_provincia,codigo_postal,id_pais)
VALUES (@c30,'Casa','Calle de prueba 30','Aguascalientes','Aguascalientes','20000',@mx);
SET @d30=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000001','Cuaderno modelo EQ 1',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m1,'Pieza o paquete cerrado',6.00,16.00,1080,10);
SET @p1=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000002','Pluma modelo EQ 2',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m2,'Pieza o paquete cerrado',7.00,17.00,1079,10);
SET @p2=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000003','Hojas blancas modelo EQ 3',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m3,'Pieza o paquete cerrado',8.00,18.00,1090,10);
SET @p3=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000004','Carpeta modelo EQ 4',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m4,'Pieza o paquete cerrado',9.00,19.00,1079,10);
SET @p4=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000005','Pincel modelo EQ 5',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m5,'Pieza o paquete cerrado',10.00,20.00,1081,10);
SET @p5=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000006','Engrapadora modelo EQ 6',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m1,'Pieza o paquete cerrado',11.00,21.00,1091,10);
SET @p6=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000007','Cuaderno modelo EQ 7',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m2,'Pieza o paquete cerrado',12.00,22.00,1081,10);
SET @p7=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000008','Pluma modelo EQ 8',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m3,'Pieza o paquete cerrado',13.00,23.00,1080,10);
SET @p8=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000009','Hojas blancas modelo EQ 9',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m4,'Pieza o paquete cerrado',14.00,24.00,1089,10);
SET @p9=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000010','Carpeta modelo EQ 10',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m5,'Pieza o paquete cerrado',15.00,25.00,1080,10);
SET @p10=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000011','Pincel modelo EQ 11',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m1,'Pieza o paquete cerrado',16.00,26.00,1079,10);
SET @p11=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000012','Engrapadora modelo EQ 12',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m2,'Pieza o paquete cerrado',17.00,27.00,1090,10);
SET @p12=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000013','Cuaderno modelo EQ 13',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m3,'Pieza o paquete cerrado',18.00,28.00,1079,10);
SET @p13=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000014','Pluma modelo EQ 14',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m4,'Pieza o paquete cerrado',19.00,29.00,1081,10);
SET @p14=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000015','Hojas blancas modelo EQ 15',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m5,'Pieza o paquete cerrado',20.00,30.00,1091,10);
SET @p15=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000016','Carpeta modelo EQ 16',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m1,'Pieza o paquete cerrado',21.00,31.00,1081,10);
SET @p16=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000017','Pincel modelo EQ 17',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m2,'Pieza o paquete cerrado',22.00,32.00,1080,10);
SET @p17=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000018','Engrapadora modelo EQ 18',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m3,'Pieza o paquete cerrado',23.00,33.00,1089,10);
SET @p18=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000019','Cuaderno modelo EQ 19',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m4,'Pieza o paquete cerrado',24.00,34.00,1080,10);
SET @p19=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000020','Pluma modelo EQ 20',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m5,'Pieza o paquete cerrado',25.00,35.00,1079,10);
SET @p20=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000021','Hojas blancas modelo EQ 21',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m1,'Pieza o paquete cerrado',26.00,36.00,1040,10);
SET @p21=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000022','Carpeta modelo EQ 22',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m2,'Pieza o paquete cerrado',27.00,37.00,1029,10);
SET @p22=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000023','Pincel modelo EQ 23',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m3,'Pieza o paquete cerrado',28.00,38.00,1031,10);
SET @p23=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000024','Engrapadora modelo EQ 24',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m4,'Pieza o paquete cerrado',29.00,39.00,1041,10);
SET @p24=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000025','Cuaderno modelo EQ 25',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m5,'Pieza o paquete cerrado',30.00,40.00,1031,10);
SET @p25=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000026','Pluma modelo EQ 26',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m1,'Pieza o paquete cerrado',31.00,41.00,1030,10);
SET @p26=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000027','Hojas blancas modelo EQ 27',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m2,'Pieza o paquete cerrado',32.00,42.00,1039,10);
SET @p27=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000028','Carpeta modelo EQ 28',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m3,'Pieza o paquete cerrado',33.00,43.00,1030,10);
SET @p28=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000029','Pincel modelo EQ 29',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m4,'Pieza o paquete cerrado',34.00,44.00,1029,10);
SET @p29=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000030','Engrapadora modelo EQ 30',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m5,'Pieza o paquete cerrado',35.00,45.00,1040,10);
SET @p30=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000031','Cuaderno modelo EQ 31',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m1,'Pieza o paquete cerrado',36.00,46.00,1029,10);
SET @p31=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000032','Pluma modelo EQ 32',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m2,'Pieza o paquete cerrado',37.00,47.00,1031,10);
SET @p32=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000033','Hojas blancas modelo EQ 33',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m3,'Pieza o paquete cerrado',38.00,48.00,1041,10);
SET @p33=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000034','Carpeta modelo EQ 34',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m4,'Pieza o paquete cerrado',39.00,49.00,1031,10);
SET @p34=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000035','Pincel modelo EQ 35',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m5,'Pieza o paquete cerrado',40.00,50.00,1030,10);
SET @p35=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000036','Engrapadora modelo EQ 36',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m1,'Pieza o paquete cerrado',41.00,51.00,1039,10);
SET @p36=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000037','Cuaderno modelo EQ 37',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m2,'Pieza o paquete cerrado',42.00,52.00,1030,10);
SET @p37=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000038','Pluma modelo EQ 38',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m3,'Pieza o paquete cerrado',43.00,53.00,1029,10);
SET @p38=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000039','Hojas blancas modelo EQ 39',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m4,'Pieza o paquete cerrado',44.00,54.00,1040,10);
SET @p39=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000040','Carpeta modelo EQ 40',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m5,'Pieza o paquete cerrado',45.00,55.00,1029,10);
SET @p40=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000041','Pincel modelo EQ 41',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m1,'Pieza o paquete cerrado',46.00,56.00,1031,10);
SET @p41=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000042','Engrapadora modelo EQ 42',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m2,'Pieza o paquete cerrado',47.00,57.00,1041,10);
SET @p42=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000043','Cuaderno modelo EQ 43',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m3,'Pieza o paquete cerrado',48.00,58.00,1031,10);
SET @p43=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000044','Pluma modelo EQ 44',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m4,'Pieza o paquete cerrado',49.00,59.00,1030,10);
SET @p44=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000045','Hojas blancas modelo EQ 45',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m5,'Pieza o paquete cerrado',50.00,60.00,1039,10);
SET @p45=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000046','Carpeta modelo EQ 46',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m1,'Pieza o paquete cerrado',51.00,61.00,1030,10);
SET @p46=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000047','Pincel modelo EQ 47',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m2,'Pieza o paquete cerrado',52.00,62.00,1029,10);
SET @p47=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000048','Engrapadora modelo EQ 48',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m3,'Pieza o paquete cerrado',53.00,63.00,1040,10);
SET @p48=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000049','Cuaderno modelo EQ 49',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m4,'Pieza o paquete cerrado',54.00,64.00,1029,10);
SET @p49=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000050','Pluma modelo EQ 50',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m5,'Pieza o paquete cerrado',55.00,65.00,1031,10);
SET @p50=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000051','Hojas blancas modelo EQ 51',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m1,'Pieza o paquete cerrado',56.00,66.00,1041,10);
SET @p51=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000052','Carpeta modelo EQ 52',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m2,'Pieza o paquete cerrado',57.00,67.00,1031,10);
SET @p52=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000053','Pincel modelo EQ 53',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m3,'Pieza o paquete cerrado',58.00,68.00,1030,10);
SET @p53=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000054','Engrapadora modelo EQ 54',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m4,'Pieza o paquete cerrado',59.00,69.00,1039,10);
SET @p54=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000055','Cuaderno modelo EQ 55',(SELECT id_categoria FROM categorias WHERE nombre='Cuadernos'),@m5,'Pieza o paquete cerrado',60.00,70.00,1030,10);
SET @p55=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000056','Pluma modelo EQ 56',(SELECT id_categoria FROM categorias WHERE nombre='Escritura'),@m1,'Pieza o paquete cerrado',61.00,71.00,1029,10);
SET @p56=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000057','Hojas blancas modelo EQ 57',(SELECT id_categoria FROM categorias WHERE nombre='Papel'),@m2,'Pieza o paquete cerrado',62.00,72.00,1040,10);
SET @p57=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000058','Carpeta modelo EQ 58',(SELECT id_categoria FROM categorias WHERE nombre='Carpetas'),@m3,'Pieza o paquete cerrado',63.00,73.00,1029,10);
SET @p58=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000059','Pincel modelo EQ 59',(SELECT id_categoria FROM categorias WHERE nombre='Manualidades'),@m4,'Pieza o paquete cerrado',64.00,74.00,1031,10);
SET @p59=LAST_INSERT_ID();
INSERT INTO productos (codigo_barras,nombre,id_categoria,id_marca,presentacion,precio_compra,precio_venta,stock,stock_minimo)
VALUES ('EQ000060','Engrapadora modelo EQ 60',(SELECT id_categoria FROM categorias WHERE nombre='Oficina'),@m5,'Pieza o paquete cerrado',65.00,75.00,1041,10);
SET @p60=LAST_INSERT_ID();
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0001',@pr1,@u2,'2025-01-02',1500,1500,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p1,50,6,300);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p2,50,7,350);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p3,50,8,400);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p4,50,9,450);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0002',@pr2,@u2,'2025-01-02',2300,2300,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p5,50,10,500);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p6,50,11,550);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p7,50,12,600);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p8,50,13,650);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0003',@pr3,@u2,'2025-01-02',3100,3100,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p9,50,14,700);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p10,50,15,750);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p11,50,16,800);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p12,50,17,850);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0004',@pr4,@u2,'2025-01-02',3900,3900,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p13,50,18,900);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p14,50,19,950);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p15,50,20,1000);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p16,50,21,1050);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0005',@pr5,@u2,'2025-01-02',4700,4700,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p17,50,22,1100);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p18,50,23,1150);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p19,50,24,1200);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p20,50,25,1250);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0006',@pr1,@u2,'2025-01-02',5500,5500,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p21,50,26,1300);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p22,50,27,1350);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p23,50,28,1400);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p24,50,29,1450);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0007',@pr2,@u2,'2025-01-02',6300,6300,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p25,50,30,1500);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p26,50,31,1550);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p27,50,32,1600);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p28,50,33,1650);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0008',@pr3,@u2,'2025-01-02',7100,7100,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p29,50,34,1700);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p30,50,35,1750);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p31,50,36,1800);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p32,50,37,1850);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0009',@pr4,@u2,'2025-01-02',7900,7900,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p33,50,38,1900);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p34,50,39,1950);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p35,50,40,2000);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p36,50,41,2050);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0010',@pr5,@u2,'2025-01-02',8700,8700,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p37,50,42,2100);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p38,50,43,2150);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p39,50,44,2200);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p40,50,45,2250);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0011',@pr1,@u2,'2025-01-02',9500,9500,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p41,50,46,2300);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p42,50,47,2350);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p43,50,48,2400);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p44,50,49,2450);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0012',@pr2,@u2,'2025-01-02',10300,10300,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p45,50,50,2500);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p46,50,51,2550);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p47,50,52,2600);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p48,50,53,2650);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0013',@pr3,@u2,'2025-01-02',11100,11100,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p49,50,54,2700);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p50,50,55,2750);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p51,50,56,2800);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p52,50,57,2850);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0014',@pr4,@u2,'2025-01-02',11900,11900,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p53,50,58,2900);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p54,50,59,2950);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p55,50,60,3000);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p56,50,61,3050);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0015',@pr5,@u2,'2025-01-02',12700,12700,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p57,50,62,3100);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p58,50,63,3150);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p59,50,64,3200);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p60,50,65,3250);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0016',@pr1,@u2,'2025-01-02',1500,1500,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p1,50,6,300);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p2,50,7,350);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p3,50,8,400);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p4,50,9,450);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0017',@pr2,@u2,'2025-01-02',2300,2300,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p5,50,10,500);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p6,50,11,550);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p7,50,12,600);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p8,50,13,650);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0018',@pr3,@u2,'2025-01-02',3100,3100,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p9,50,14,700);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p10,50,15,750);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p11,50,16,800);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p12,50,17,850);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0019',@pr4,@u2,'2025-01-02',3900,3900,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p13,50,18,900);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p14,50,19,950);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p15,50,20,1000);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p16,50,21,1050);
INSERT INTO compras (folio,id_proveedor,id_usuario,fecha_compra,subtotal,total,estado,fecha_recepcion)
VALUES ('EQ-C-0020',@pr5,@u2,'2025-01-02',4700,4700,'recibida','2025-01-03');
SET @compra=LAST_INSERT_ID();
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p17,50,22,1100);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p18,50,23,1150);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p19,50,24,1200);
INSERT INTO detalle_compras (id_compra,id_producto,cantidad,precio_unitario,subtotal) VALUES (@compra,@p20,50,25,1250);
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0001','local',@c1,@u3,NULL,'2025-02-01',101,101,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,2,16,32);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,3,17,51);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p3,1,18,18);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,101,'efectivo','2025-02-01');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0002','online',@c2,@u3,@d2,'2025-02-02',119,119,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,3,19,57);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,1,20,20);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p6,2,21,42);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,119,'transferencia','2025-02-02');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-02');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0003','local',@c3,@u3,NULL,'2025-02-03',140,140,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,1,22,22);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,2,23,46);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p9,3,24,72);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,140,'efectivo','2025-02-03');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0004','online',@c4,@u3,@d4,'2025-02-04',155,155,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,2,25,50);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,3,26,78);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p12,1,27,27);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,155,'transferencia','2025-02-04');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-04');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0005','local',@c5,@u3,NULL,'2025-02-05',173,173,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,3,28,84);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,1,29,29);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p15,2,30,60);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,173,'efectivo','2025-02-05');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0006','online',@c6,@u3,@d6,'2025-02-06',194,194,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,1,31,31);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,2,32,64);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p18,3,33,99);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,194,'transferencia','2025-02-06');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-06');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0007','local',@c7,@u3,NULL,'2025-02-07',209,209,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,2,34,68);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,3,35,105);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p21,1,36,36);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,209,'efectivo','2025-02-07');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0008','online',@c8,@u3,@d8,'2025-02-08',227,227,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,3,37,111);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,1,38,38);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p24,2,39,78);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,227,'transferencia','2025-02-08');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-08');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0009','local',@c9,@u3,NULL,'2025-02-09',248,248,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,1,40,40);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,2,41,82);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p27,3,42,126);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,248,'efectivo','2025-02-09');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0010','online',@c10,@u3,@d10,'2025-02-10',263,263,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,2,43,86);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,3,44,132);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p30,1,45,45);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,263,'transferencia','2025-02-10');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-10');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0011','local',@c11,@u3,NULL,'2025-02-11',281,281,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,3,46,138);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,1,47,47);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p33,2,48,96);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,281,'efectivo','2025-02-11');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0012','online',@c12,@u3,@d12,'2025-02-12',302,302,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,1,49,49);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,2,50,100);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p36,3,51,153);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,302,'transferencia','2025-02-12');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-12');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0013','local',@c13,@u3,NULL,'2025-02-13',317,317,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,2,52,104);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,3,53,159);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p39,1,54,54);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,317,'efectivo','2025-02-13');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0014','online',@c14,@u3,@d14,'2025-02-14',335,335,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,3,55,165);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,1,56,56);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p42,2,57,114);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,335,'transferencia','2025-02-14');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-14');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0015','local',@c15,@u3,NULL,'2025-02-15',356,356,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,1,58,58);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,2,59,118);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p45,3,60,180);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,356,'efectivo','2025-02-15');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0016','online',@c16,@u3,@d16,'2025-02-16',371,371,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,2,61,122);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,3,62,186);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p48,1,63,63);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,371,'transferencia','2025-02-16');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-16');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0017','local',@c17,@u3,NULL,'2025-02-17',389,389,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,3,64,192);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,1,65,65);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p51,2,66,132);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,389,'efectivo','2025-02-17');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0018','online',@c18,@u3,@d18,'2025-02-18',410,410,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,1,67,67);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,2,68,136);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p54,3,69,207);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,410,'transferencia','2025-02-18');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-18');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0019','local',@c19,@u3,NULL,'2025-02-19',425,425,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,2,70,140);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,3,71,213);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p57,1,72,72);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,425,'efectivo','2025-02-19');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0020','online',@c20,@u3,@d20,'2025-02-20',443,443,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,3,73,219);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,1,74,74);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p60,2,75,150);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,443,'transferencia','2025-02-20');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-20');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0021','local',@c21,@u3,NULL,'2025-02-21',104,104,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,1,16,16);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,2,17,34);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p3,3,18,54);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,104,'efectivo','2025-02-21');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0022','online',@c22,@u3,@d22,'2025-02-22',119,119,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,2,19,38);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,3,20,60);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p6,1,21,21);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,119,'transferencia','2025-02-22');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-22');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0023','local',@c23,@u3,NULL,'2025-02-23',137,137,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,3,22,66);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,1,23,23);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p9,2,24,48);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,137,'efectivo','2025-02-23');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0024','online',@c24,@u3,@d24,'2025-02-24',158,158,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,1,25,25);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,2,26,52);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p12,3,27,81);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,158,'transferencia','2025-02-24');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-24');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0025','local',@c25,@u3,NULL,'2025-02-25',173,173,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,2,28,56);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,3,29,87);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p15,1,30,30);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,173,'efectivo','2025-02-25');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0026','online',@c1,@u3,@d1,'2025-02-26',191,191,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,3,31,93);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,1,32,32);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p18,2,33,66);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,191,'transferencia','2025-02-26');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-26');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0027','local',@c2,@u3,NULL,'2025-02-27',212,212,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,1,34,34);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,2,35,70);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p21,3,36,108);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,212,'efectivo','2025-02-27');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0028','online',@c3,@u3,@d3,'2025-02-28',227,227,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,2,37,74);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,3,38,114);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p24,1,39,39);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,227,'transferencia','2025-02-28');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-02-28');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0029','local',@c4,@u3,NULL,'2025-03-01',245,245,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,3,40,120);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,1,41,41);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p27,2,42,84);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,245,'efectivo','2025-03-01');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0030','online',@c5,@u3,@d5,'2025-03-02',266,266,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,1,43,43);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,2,44,88);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p30,3,45,135);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,266,'transferencia','2025-03-02');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-02');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0031','local',@c6,@u3,NULL,'2025-03-03',281,281,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,2,46,92);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,3,47,141);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p33,1,48,48);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,281,'efectivo','2025-03-03');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0032','online',@c7,@u3,@d7,'2025-03-04',299,299,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,3,49,147);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,1,50,50);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p36,2,51,102);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,299,'transferencia','2025-03-04');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-04');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0033','local',@c8,@u3,NULL,'2025-03-05',320,320,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,1,52,52);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,2,53,106);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p39,3,54,162);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,320,'efectivo','2025-03-05');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0034','online',@c9,@u3,@d9,'2025-03-06',335,335,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,2,55,110);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,3,56,168);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p42,1,57,57);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,335,'transferencia','2025-03-06');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-06');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0035','local',@c10,@u3,NULL,'2025-03-07',353,353,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,3,58,174);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,1,59,59);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p45,2,60,120);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,353,'efectivo','2025-03-07');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0036','online',@c11,@u3,@d11,'2025-03-08',374,374,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,1,61,61);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,2,62,124);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p48,3,63,189);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,374,'transferencia','2025-03-08');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-08');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0037','local',@c12,@u3,NULL,'2025-03-09',389,389,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,2,64,128);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,3,65,195);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p51,1,66,66);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,389,'efectivo','2025-03-09');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0038','online',@c13,@u3,@d13,'2025-03-10',407,407,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,3,67,201);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,1,68,68);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p54,2,69,138);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,407,'transferencia','2025-03-10');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-10');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0039','local',@c14,@u3,NULL,'2025-03-11',428,428,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,1,70,70);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,2,71,142);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p57,3,72,216);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,428,'efectivo','2025-03-11');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0040','online',@c15,@u3,@d15,'2025-03-12',443,443,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,2,73,146);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,3,74,222);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p60,1,75,75);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,443,'transferencia','2025-03-12');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-12');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0041','local',@c16,@u3,NULL,'2025-03-13',101,101,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,3,16,48);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,1,17,17);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p3,2,18,36);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,101,'efectivo','2025-03-13');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0042','online',@c17,@u3,@d17,'2025-03-14',122,122,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,1,19,19);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,2,20,40);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p6,3,21,63);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,122,'transferencia','2025-03-14');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-14');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0043','local',@c18,@u3,NULL,'2025-03-15',137,137,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,2,22,44);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,3,23,69);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p9,1,24,24);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,137,'efectivo','2025-03-15');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0044','online',@c19,@u3,@d19,'2025-03-16',155,155,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,3,25,75);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,1,26,26);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p12,2,27,54);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,155,'transferencia','2025-03-16');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-16');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0045','local',@c20,@u3,NULL,'2025-03-17',176,176,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,1,28,28);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,2,29,58);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p15,3,30,90);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,176,'efectivo','2025-03-17');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0046','online',@c21,@u3,@d21,'2025-03-18',191,191,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,2,31,62);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,3,32,96);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p18,1,33,33);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,191,'transferencia','2025-03-18');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-18');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0047','local',@c22,@u3,NULL,'2025-03-19',209,209,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,3,34,102);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,1,35,35);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p21,2,36,72);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,209,'efectivo','2025-03-19');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0048','online',@c23,@u3,@d23,'2025-03-20',230,230,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,1,37,37);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,2,38,76);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p24,3,39,117);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,230,'transferencia','2025-03-20');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-20');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0049','local',@c24,@u3,NULL,'2025-03-21',245,245,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,2,40,80);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,3,41,123);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p27,1,42,42);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,245,'efectivo','2025-03-21');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0050','online',@c25,@u3,@d25,'2025-03-22',263,263,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,3,43,129);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,1,44,44);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p30,2,45,90);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,263,'transferencia','2025-03-22');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-22');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0051','local',@c1,@u3,NULL,'2025-03-23',284,284,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,1,46,46);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,2,47,94);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p33,3,48,144);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,284,'efectivo','2025-03-23');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0052','online',@c2,@u3,@d2,'2025-03-24',299,299,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,2,49,98);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,3,50,150);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p36,1,51,51);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,299,'transferencia','2025-03-24');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-24');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0053','local',@c3,@u3,NULL,'2025-03-25',317,317,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,3,52,156);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,1,53,53);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p39,2,54,108);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,317,'efectivo','2025-03-25');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0054','online',@c4,@u3,@d4,'2025-03-26',338,338,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,1,55,55);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,2,56,112);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p42,3,57,171);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,338,'transferencia','2025-03-26');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-26');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0055','local',@c5,@u3,NULL,'2025-03-27',353,353,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,2,58,116);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,3,59,177);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p45,1,60,60);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,353,'efectivo','2025-03-27');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0056','online',@c6,@u3,@d6,'2025-03-28',371,371,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,3,61,183);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,1,62,62);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p48,2,63,126);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,371,'transferencia','2025-03-28');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-28');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0057','local',@c7,@u3,NULL,'2025-03-29',392,392,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,1,64,64);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,2,65,130);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p51,3,66,198);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,392,'efectivo','2025-03-29');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0058','online',@c8,@u3,@d8,'2025-03-30',407,407,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,2,67,134);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,3,68,204);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p54,1,69,69);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,407,'transferencia','2025-03-30');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-03-30');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0059','local',@c9,@u3,NULL,'2025-03-31',425,425,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,3,70,210);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,1,71,71);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p57,2,72,144);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,425,'efectivo','2025-03-31');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0060','online',@c10,@u3,@d10,'2025-04-01',446,446,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,1,73,73);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,2,74,148);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p60,3,75,225);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,446,'transferencia','2025-04-01');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-01');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0061','local',@c11,@u3,NULL,'2025-04-02',101,101,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,2,16,32);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,3,17,51);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p3,1,18,18);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,101,'efectivo','2025-04-02');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0062','online',@c12,@u3,@d12,'2025-04-03',119,119,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,3,19,57);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,1,20,20);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p6,2,21,42);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,119,'transferencia','2025-04-03');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-03');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0063','local',@c13,@u3,NULL,'2025-04-04',140,140,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,1,22,22);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,2,23,46);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p9,3,24,72);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,140,'efectivo','2025-04-04');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0064','online',@c14,@u3,@d14,'2025-04-05',155,155,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,2,25,50);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,3,26,78);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p12,1,27,27);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,155,'transferencia','2025-04-05');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-05');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0065','local',@c15,@u3,NULL,'2025-04-06',173,173,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,3,28,84);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,1,29,29);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p15,2,30,60);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,173,'efectivo','2025-04-06');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0066','online',@c16,@u3,@d16,'2025-04-07',194,194,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,1,31,31);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,2,32,64);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p18,3,33,99);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,194,'transferencia','2025-04-07');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-07');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0067','local',@c17,@u3,NULL,'2025-04-08',209,209,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,2,34,68);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,3,35,105);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p21,1,36,36);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,209,'efectivo','2025-04-08');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0068','online',@c18,@u3,@d18,'2025-04-09',227,227,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,3,37,111);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,1,38,38);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p24,2,39,78);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,227,'transferencia','2025-04-09');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-09');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0069','local',@c19,@u3,NULL,'2025-04-10',248,248,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,1,40,40);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,2,41,82);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p27,3,42,126);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,248,'efectivo','2025-04-10');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0070','online',@c20,@u3,@d20,'2025-04-11',263,263,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,2,43,86);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,3,44,132);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p30,1,45,45);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,263,'transferencia','2025-04-11');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-11');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0071','local',@c21,@u3,NULL,'2025-04-12',281,281,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,3,46,138);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,1,47,47);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p33,2,48,96);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,281,'efectivo','2025-04-12');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0072','online',@c22,@u3,@d22,'2025-04-13',302,302,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,1,49,49);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,2,50,100);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p36,3,51,153);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,302,'transferencia','2025-04-13');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-13');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0073','local',@c23,@u3,NULL,'2025-04-14',317,317,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,2,52,104);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,3,53,159);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p39,1,54,54);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,317,'efectivo','2025-04-14');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0074','online',@c24,@u3,@d24,'2025-04-15',335,335,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,3,55,165);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,1,56,56);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p42,2,57,114);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,335,'transferencia','2025-04-15');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-15');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0075','local',@c25,@u3,NULL,'2025-04-16',356,356,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,1,58,58);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,2,59,118);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p45,3,60,180);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,356,'efectivo','2025-04-16');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0076','online',@c1,@u3,@d1,'2025-04-17',371,371,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,2,61,122);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,3,62,186);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p48,1,63,63);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,371,'transferencia','2025-04-17');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-17');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0077','local',@c2,@u3,NULL,'2025-04-18',389,389,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,3,64,192);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,1,65,65);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p51,2,66,132);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,389,'efectivo','2025-04-18');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0078','online',@c3,@u3,@d3,'2025-04-19',410,410,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,1,67,67);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,2,68,136);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p54,3,69,207);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,410,'transferencia','2025-04-19');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-19');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0079','local',@c4,@u3,NULL,'2025-04-20',425,425,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,2,70,140);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,3,71,213);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p57,1,72,72);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,425,'efectivo','2025-04-20');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0080','online',@c5,@u3,@d5,'2025-04-21',443,443,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,3,73,219);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,1,74,74);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p60,2,75,150);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,443,'transferencia','2025-04-21');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-21');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0081','local',@c6,@u3,NULL,'2025-04-22',104,104,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,1,16,16);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,2,17,34);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p3,3,18,54);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,104,'efectivo','2025-04-22');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0082','online',@c7,@u3,@d7,'2025-04-23',119,119,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,2,19,38);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,3,20,60);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p6,1,21,21);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,119,'transferencia','2025-04-23');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-23');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0083','local',@c8,@u3,NULL,'2025-04-24',137,137,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,3,22,66);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,1,23,23);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p9,2,24,48);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,137,'efectivo','2025-04-24');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0084','online',@c9,@u3,@d9,'2025-04-25',158,158,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,1,25,25);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,2,26,52);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p12,3,27,81);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,158,'transferencia','2025-04-25');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-25');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0085','local',@c10,@u3,NULL,'2025-04-26',173,173,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,2,28,56);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,3,29,87);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p15,1,30,30);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,173,'efectivo','2025-04-26');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0086','online',@c11,@u3,@d11,'2025-04-27',191,191,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,3,31,93);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,1,32,32);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p18,2,33,66);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,191,'transferencia','2025-04-27');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-27');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0087','local',@c12,@u3,NULL,'2025-04-28',212,212,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,1,34,34);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,2,35,70);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p21,3,36,108);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,212,'efectivo','2025-04-28');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0088','online',@c13,@u3,@d13,'2025-04-29',227,227,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,2,37,74);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,3,38,114);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p24,1,39,39);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,227,'transferencia','2025-04-29');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-04-29');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0089','local',@c14,@u3,NULL,'2025-04-30',245,245,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,3,40,120);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,1,41,41);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p27,2,42,84);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,245,'efectivo','2025-04-30');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0090','online',@c15,@u3,@d15,'2025-05-01',266,266,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,1,43,43);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,2,44,88);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p30,3,45,135);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,266,'transferencia','2025-05-01');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-01');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0091','local',@c16,@u3,NULL,'2025-05-02',281,281,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,2,46,92);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,3,47,141);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p33,1,48,48);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,281,'efectivo','2025-05-02');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0092','online',@c17,@u3,@d17,'2025-05-03',299,299,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,3,49,147);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,1,50,50);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p36,2,51,102);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,299,'transferencia','2025-05-03');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-03');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0093','local',@c18,@u3,NULL,'2025-05-04',320,320,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,1,52,52);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,2,53,106);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p39,3,54,162);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,320,'efectivo','2025-05-04');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0094','online',@c19,@u3,@d19,'2025-05-05',335,335,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,2,55,110);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,3,56,168);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p42,1,57,57);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,335,'transferencia','2025-05-05');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-05');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0095','local',@c20,@u3,NULL,'2025-05-06',353,353,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,3,58,174);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,1,59,59);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p45,2,60,120);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,353,'efectivo','2025-05-06');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0096','online',@c21,@u3,@d21,'2025-05-07',374,374,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,1,61,61);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,2,62,124);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p48,3,63,189);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,374,'transferencia','2025-05-07');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-07');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0097','local',@c22,@u3,NULL,'2025-05-08',389,389,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,2,64,128);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,3,65,195);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p51,1,66,66);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,389,'efectivo','2025-05-08');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0098','online',@c23,@u3,@d23,'2025-05-09',407,407,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,3,67,201);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,1,68,68);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p54,2,69,138);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,407,'transferencia','2025-05-09');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-09');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0099','local',@c24,@u3,NULL,'2025-05-10',428,428,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,1,70,70);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,2,71,142);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p57,3,72,216);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,428,'efectivo','2025-05-10');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0100','online',@c25,@u3,@d25,'2025-05-11',443,443,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,2,73,146);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,3,74,222);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p60,1,75,75);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,443,'transferencia','2025-05-11');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-11');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0101','local',@c1,@u3,NULL,'2025-05-12',65,65,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,3,16,48);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,1,17,17);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,65,'efectivo','2025-05-12');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0102','online',@c2,@u3,@d2,'2025-05-13',59,59,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,1,19,19);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,2,20,40);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,59,'transferencia','2025-05-13');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-13');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0103','local',@c3,@u3,NULL,'2025-05-14',113,113,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,2,22,44);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,3,23,69);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,113,'efectivo','2025-05-14');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0104','online',@c4,@u3,@d4,'2025-05-15',101,101,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,3,25,75);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,1,26,26);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,101,'transferencia','2025-05-15');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-15');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0105','local',@c5,@u3,NULL,'2025-05-16',86,86,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,1,28,28);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,2,29,58);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,86,'efectivo','2025-05-16');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0106','online',@c6,@u3,@d6,'2025-05-17',158,158,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,2,31,62);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,3,32,96);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,158,'transferencia','2025-05-17');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-17');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0107','local',@c7,@u3,NULL,'2025-05-18',137,137,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,3,34,102);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,1,35,35);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,137,'efectivo','2025-05-18');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0108','online',@c8,@u3,@d8,'2025-05-19',113,113,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,1,37,37);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,2,38,76);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,113,'transferencia','2025-05-19');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-19');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0109','local',@c9,@u3,NULL,'2025-05-20',203,203,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,2,40,80);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,3,41,123);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,203,'efectivo','2025-05-20');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0110','online',@c10,@u3,@d10,'2025-05-21',173,173,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,3,43,129);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,1,44,44);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,173,'transferencia','2025-05-21');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-21');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0111','local',@c11,@u3,NULL,'2025-05-22',140,140,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,1,46,46);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,2,47,94);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,140,'efectivo','2025-05-22');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0112','online',@c12,@u3,@d12,'2025-05-23',248,248,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,2,49,98);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,3,50,150);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,248,'transferencia','2025-05-23');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-23');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0113','local',@c13,@u3,NULL,'2025-05-24',209,209,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,3,52,156);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,1,53,53);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,209,'efectivo','2025-05-24');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0114','online',@c14,@u3,@d14,'2025-05-25',167,167,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,1,55,55);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,2,56,112);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,167,'transferencia','2025-05-25');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-25');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0115','local',@c15,@u3,NULL,'2025-05-26',293,293,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,2,58,116);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,3,59,177);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,293,'efectivo','2025-05-26');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0116','online',@c16,@u3,@d16,'2025-05-27',245,245,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,3,61,183);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,1,62,62);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,245,'transferencia','2025-05-27');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-27');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0117','local',@c17,@u3,NULL,'2025-05-28',194,194,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,1,64,64);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,2,65,130);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,194,'efectivo','2025-05-28');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0118','online',@c18,@u3,@d18,'2025-05-29',338,338,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,2,67,134);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,3,68,204);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,338,'transferencia','2025-05-29');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-29');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0119','local',@c19,@u3,NULL,'2025-05-30',281,281,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,3,70,210);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,1,71,71);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,281,'efectivo','2025-05-30');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0120','online',@c20,@u3,@d20,'2025-05-31',221,221,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,1,73,73);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,2,74,148);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,221,'transferencia','2025-05-31');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-05-31');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0121','local',@c21,@u3,NULL,'2025-06-01',83,83,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,2,16,32);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,3,17,51);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,83,'efectivo','2025-06-01');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0122','online',@c22,@u3,@d22,'2025-06-02',77,77,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,3,19,57);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,1,20,20);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,77,'transferencia','2025-06-02');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-02');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0123','local',@c23,@u3,NULL,'2025-06-03',68,68,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,1,22,22);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,2,23,46);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,68,'efectivo','2025-06-03');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0124','online',@c24,@u3,@d24,'2025-06-04',128,128,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,2,25,50);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,3,26,78);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,128,'transferencia','2025-06-04');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-04');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0125','local',@c25,@u3,NULL,'2025-06-05',113,113,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,3,28,84);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,1,29,29);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,113,'efectivo','2025-06-05');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0126','online',@c1,@u3,@d1,'2025-06-06',95,95,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,1,31,31);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,2,32,64);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,95,'transferencia','2025-06-06');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-06');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0127','local',@c2,@u3,NULL,'2025-06-07',173,173,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,2,34,68);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,3,35,105);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,173,'efectivo','2025-06-07');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0128','online',@c3,@u3,@d3,'2025-06-08',149,149,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,3,37,111);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,1,38,38);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,149,'transferencia','2025-06-08');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-08');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0129','local',@c4,@u3,NULL,'2025-06-09',122,122,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,1,40,40);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,2,41,82);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,122,'efectivo','2025-06-09');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0130','online',@c5,@u3,@d5,'2025-06-10',218,218,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,2,43,86);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,3,44,132);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,218,'transferencia','2025-06-10');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-10');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0131','local',@c6,@u3,NULL,'2025-06-11',185,185,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,3,46,138);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,1,47,47);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,185,'efectivo','2025-06-11');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0132','online',@c7,@u3,@d7,'2025-06-12',149,149,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,1,49,49);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,2,50,100);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,149,'transferencia','2025-06-12');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-12');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0133','local',@c8,@u3,NULL,'2025-06-13',263,263,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,2,52,104);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,3,53,159);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,263,'efectivo','2025-06-13');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0134','online',@c9,@u3,@d9,'2025-06-14',221,221,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,3,55,165);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,1,56,56);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,221,'transferencia','2025-06-14');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-14');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0135','local',@c10,@u3,NULL,'2025-06-15',176,176,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,1,58,58);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,2,59,118);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,176,'efectivo','2025-06-15');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0136','online',@c11,@u3,@d11,'2025-06-16',308,308,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,2,61,122);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,3,62,186);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,308,'transferencia','2025-06-16');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-16');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0137','local',@c12,@u3,NULL,'2025-06-17',257,257,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,3,64,192);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,1,65,65);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,257,'efectivo','2025-06-17');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0138','online',@c13,@u3,@d13,'2025-06-18',203,203,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,1,67,67);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,2,68,136);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,203,'transferencia','2025-06-18');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-18');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0139','local',@c14,@u3,NULL,'2025-06-19',353,353,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,2,70,140);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,3,71,213);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,353,'efectivo','2025-06-19');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0140','online',@c15,@u3,@d15,'2025-06-20',293,293,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,3,73,219);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,1,74,74);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,293,'transferencia','2025-06-20');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-20');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0141','local',@c16,@u3,NULL,'2025-06-21',50,50,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,1,16,16);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,2,17,34);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,50,'efectivo','2025-06-21');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0142','online',@c17,@u3,@d17,'2025-06-22',98,98,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,2,19,38);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,3,20,60);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,98,'transferencia','2025-06-22');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-22');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0143','local',@c18,@u3,NULL,'2025-06-23',89,89,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,3,22,66);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,1,23,23);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,89,'efectivo','2025-06-23');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0144','online',@c19,@u3,@d19,'2025-06-24',77,77,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,1,25,25);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,2,26,52);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,77,'transferencia','2025-06-24');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-24');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0145','local',@c20,@u3,NULL,'2025-06-25',143,143,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,2,28,56);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,3,29,87);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,143,'efectivo','2025-06-25');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0146','online',@c21,@u3,@d21,'2025-06-26',125,125,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,3,31,93);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,1,32,32);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,125,'transferencia','2025-06-26');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-26');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0147','local',@c22,@u3,NULL,'2025-06-27',104,104,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,1,34,34);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,2,35,70);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,104,'efectivo','2025-06-27');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0148','online',@c23,@u3,@d23,'2025-06-28',188,188,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,2,37,74);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,3,38,114);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,188,'transferencia','2025-06-28');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-28');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0149','local',@c24,@u3,NULL,'2025-06-29',161,161,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,3,40,120);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,1,41,41);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,161,'efectivo','2025-06-29');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0150','online',@c25,@u3,@d25,'2025-06-30',131,131,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,1,43,43);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,2,44,88);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,131,'transferencia','2025-06-30');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-06-30');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0151','local',@c1,@u3,NULL,'2025-07-01',233,233,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,2,46,92);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,3,47,141);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,233,'efectivo','2025-07-01');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0152','online',@c2,@u3,@d2,'2025-07-02',197,197,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,3,49,147);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,1,50,50);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,197,'transferencia','2025-07-02');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-02');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0153','local',@c3,@u3,NULL,'2025-07-03',158,158,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,1,52,52);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,2,53,106);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,158,'efectivo','2025-07-03');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0154','online',@c4,@u3,@d4,'2025-07-04',278,278,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,2,55,110);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,3,56,168);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,278,'transferencia','2025-07-04');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-04');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0155','local',@c5,@u3,NULL,'2025-07-05',233,233,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,3,58,174);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,1,59,59);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,233,'efectivo','2025-07-05');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0156','online',@c6,@u3,@d6,'2025-07-06',185,185,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,1,61,61);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,2,62,124);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,185,'transferencia','2025-07-06');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-06');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0157','local',@c7,@u3,NULL,'2025-07-07',323,323,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,2,64,128);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,3,65,195);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,323,'efectivo','2025-07-07');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0158','online',@c8,@u3,@d8,'2025-07-08',269,269,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,3,67,201);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,1,68,68);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,269,'transferencia','2025-07-08');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-08');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0159','local',@c9,@u3,NULL,'2025-07-09',212,212,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,1,70,70);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,2,71,142);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,212,'efectivo','2025-07-09');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0160','online',@c10,@u3,@d10,'2025-07-10',368,368,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,2,73,146);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,3,74,222);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,368,'transferencia','2025-07-10');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-10');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0161','local',@c11,@u3,NULL,'2025-07-11',65,65,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,3,16,48);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,1,17,17);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,65,'efectivo','2025-07-11');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0162','online',@c12,@u3,@d12,'2025-07-12',59,59,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,1,19,19);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,2,20,40);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,59,'transferencia','2025-07-12');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-12');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0163','local',@c13,@u3,NULL,'2025-07-13',113,113,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,2,22,44);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,3,23,69);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,113,'efectivo','2025-07-13');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0164','online',@c14,@u3,@d14,'2025-07-14',101,101,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,3,25,75);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,1,26,26);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,101,'transferencia','2025-07-14');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-14');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0165','local',@c15,@u3,NULL,'2025-07-15',86,86,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,1,28,28);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,2,29,58);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,86,'efectivo','2025-07-15');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0166','online',@c16,@u3,@d16,'2025-07-16',158,158,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,2,31,62);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,3,32,96);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,158,'transferencia','2025-07-16');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-16');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0167','local',@c17,@u3,NULL,'2025-07-17',137,137,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,3,34,102);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,1,35,35);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,137,'efectivo','2025-07-17');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0168','online',@c18,@u3,@d18,'2025-07-18',113,113,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,1,37,37);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,2,38,76);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,113,'transferencia','2025-07-18');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-18');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0169','local',@c19,@u3,NULL,'2025-07-19',203,203,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,2,40,80);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,3,41,123);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,203,'efectivo','2025-07-19');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0170','online',@c20,@u3,@d20,'2025-07-20',173,173,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,3,43,129);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,1,44,44);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,173,'transferencia','2025-07-20');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-20');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0171','local',@c21,@u3,NULL,'2025-07-21',140,140,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,1,46,46);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,2,47,94);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,140,'efectivo','2025-07-21');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0172','online',@c22,@u3,@d22,'2025-07-22',248,248,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,2,49,98);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,3,50,150);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,248,'transferencia','2025-07-22');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-22');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0173','local',@c23,@u3,NULL,'2025-07-23',209,209,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,3,52,156);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,1,53,53);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,209,'efectivo','2025-07-23');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0174','online',@c24,@u3,@d24,'2025-07-24',167,167,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,1,55,55);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,2,56,112);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,167,'transferencia','2025-07-24');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-24');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0175','local',@c25,@u3,NULL,'2025-07-25',293,293,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,2,58,116);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,3,59,177);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,293,'efectivo','2025-07-25');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0176','online',@c1,@u3,@d1,'2025-07-26',245,245,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,3,61,183);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,1,62,62);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,245,'transferencia','2025-07-26');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-26');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0177','local',@c2,@u3,NULL,'2025-07-27',194,194,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,1,64,64);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,2,65,130);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,194,'efectivo','2025-07-27');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0178','online',@c3,@u3,@d3,'2025-07-28',338,338,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,2,67,134);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,3,68,204);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,338,'transferencia','2025-07-28');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-28');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0179','local',@c4,@u3,NULL,'2025-07-29',281,281,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,3,70,210);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,1,71,71);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,281,'efectivo','2025-07-29');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0180','online',@c5,@u3,@d5,'2025-07-30',221,221,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,1,73,73);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,2,74,148);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,221,'transferencia','2025-07-30');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-07-30');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0181','local',@c6,@u3,NULL,'2025-07-31',83,83,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p1,2,16,32);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p2,3,17,51);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,83,'efectivo','2025-07-31');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0182','online',@c7,@u3,@d7,'2025-08-01',77,77,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p4,3,19,57);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p5,1,20,20);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,77,'transferencia','2025-08-01');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-01');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0183','local',@c8,@u3,NULL,'2025-08-02',68,68,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p7,1,22,22);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p8,2,23,46);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,68,'efectivo','2025-08-02');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0184','online',@c9,@u3,@d9,'2025-08-03',128,128,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p10,2,25,50);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p11,3,26,78);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,128,'transferencia','2025-08-03');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-03');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0185','local',@c10,@u3,NULL,'2025-08-04',113,113,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p13,3,28,84);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p14,1,29,29);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,113,'efectivo','2025-08-04');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0186','online',@c11,@u3,@d11,'2025-08-05',95,95,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p16,1,31,31);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p17,2,32,64);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,95,'transferencia','2025-08-05');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-05');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0187','local',@c12,@u3,NULL,'2025-08-06',173,173,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p19,2,34,68);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p20,3,35,105);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,173,'efectivo','2025-08-06');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0188','online',@c13,@u3,@d13,'2025-08-07',149,149,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p22,3,37,111);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p23,1,38,38);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,149,'transferencia','2025-08-07');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-07');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0189','local',@c14,@u3,NULL,'2025-08-08',122,122,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p25,1,40,40);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p26,2,41,82);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,122,'efectivo','2025-08-08');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0190','online',@c15,@u3,@d15,'2025-08-09',218,218,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p28,2,43,86);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p29,3,44,132);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,218,'transferencia','2025-08-09');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-09');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0191','local',@c16,@u3,NULL,'2025-08-10',185,185,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p31,3,46,138);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p32,1,47,47);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,185,'efectivo','2025-08-10');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0192','online',@c17,@u3,@d17,'2025-08-11',149,149,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p34,1,49,49);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p35,2,50,100);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,149,'transferencia','2025-08-11');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-11');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0193','local',@c18,@u3,NULL,'2025-08-12',263,263,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p37,2,52,104);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p38,3,53,159);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,263,'efectivo','2025-08-12');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0194','online',@c19,@u3,@d19,'2025-08-13',221,221,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p40,3,55,165);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p41,1,56,56);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,221,'transferencia','2025-08-13');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-13');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0195','local',@c20,@u3,NULL,'2025-08-14',176,176,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p43,1,58,58);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p44,2,59,118);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,176,'efectivo','2025-08-14');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0196','online',@c21,@u3,@d21,'2025-08-15',308,308,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p46,2,61,122);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p47,3,62,186);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,308,'transferencia','2025-08-15');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-15');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0197','local',@c22,@u3,NULL,'2025-08-16',257,257,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p49,3,64,192);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p50,1,65,65);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,257,'efectivo','2025-08-16');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0198','online',@c23,@u3,@d23,'2025-08-17',203,203,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p52,1,67,67);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p53,2,68,136);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,203,'transferencia','2025-08-17');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-17');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0199','local',@c24,@u3,NULL,'2025-08-18',353,353,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p55,2,70,140);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p56,3,71,213);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,353,'efectivo','2025-08-18');
INSERT INTO ventas (folio,canal,id_cliente,id_usuario,id_direccion_envio,fecha_venta,subtotal,total,estado)
VALUES ('EQ-V-0200','online',@c25,@u3,@d25,'2025-08-19',293,293,'completada');
SET @venta=LAST_INSERT_ID();
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p58,3,73,219);
INSERT INTO detalle_ventas (id_venta,id_producto,cantidad,precio_unitario,subtotal) VALUES (@venta,@p59,1,74,74);
INSERT INTO pagos (id_venta,monto,metodo,fecha_pago) VALUES (@venta,293,'transferencia','2025-08-19');
INSERT INTO envios (id_venta,empresa_paqueteria,estado,fecha_entrega_real) VALUES (@venta,'Reparto local','entregado','2025-08-19');
INSERT INTO auditoria (usuario_bd,tabla_afectada,accion,detalle)
VALUES (USER(),'productos','CARGA_SEED','Saldo inicial de 1000 unidades por producto EQ mas compras recibidas menos ventas de 2025.');
COMMIT;
END$$
CALL cargar_seed_equipo()$$
DROP PROCEDURE cargar_seed_equipo$$
DELIMITER ;

-- Conteos finales. La auditoria y las alertas aumentan al ejecutar las pruebas.

SELECT 'paises' AS tabla, COUNT(*) AS filas FROM paises
UNION ALL SELECT 'roles' AS tabla, COUNT(*) AS filas FROM roles
UNION ALL SELECT 'categorias' AS tabla, COUNT(*) AS filas FROM categorias
UNION ALL SELECT 'marcas' AS tabla, COUNT(*) AS filas FROM marcas
UNION ALL SELECT 'proveedores' AS tabla, COUNT(*) AS filas FROM proveedores
UNION ALL SELECT 'usuarios' AS tabla, COUNT(*) AS filas FROM usuarios
UNION ALL SELECT 'clientes' AS tabla, COUNT(*) AS filas FROM clientes
UNION ALL SELECT 'direcciones_cliente' AS tabla, COUNT(*) AS filas FROM direcciones_cliente
UNION ALL SELECT 'productos' AS tabla, COUNT(*) AS filas FROM productos
UNION ALL SELECT 'compras' AS tabla, COUNT(*) AS filas FROM compras
UNION ALL SELECT 'detalle_compras' AS tabla, COUNT(*) AS filas FROM detalle_compras
UNION ALL SELECT 'ventas' AS tabla, COUNT(*) AS filas FROM ventas
UNION ALL SELECT 'detalle_ventas' AS tabla, COUNT(*) AS filas FROM detalle_ventas
UNION ALL SELECT 'pagos' AS tabla, COUNT(*) AS filas FROM pagos
UNION ALL SELECT 'envios' AS tabla, COUNT(*) AS filas FROM envios
UNION ALL SELECT 'auditoria' AS tabla, COUNT(*) AS filas FROM auditoria
UNION ALL SELECT 'alertas_stock' AS tabla, COUNT(*) AS filas FROM alertas_stock;