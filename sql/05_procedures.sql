USE puntopapel;
-- MySQL dump 10.13  Distrib 8.4.3, for Win64 (x86_64)
--
-- Host: localhost    Database: puntopapel
-- ------------------------------------------------------
-- Server version	8.4.3

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Dumping routines for database 'puntopapel'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_cancelar_venta` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cancelar_venta`(IN p_venta INT UNSIGNED, IN p_motivo VARCHAR(200))
BEGIN
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_producto, v_cantidad INT UNSIGNED;
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_cursor CURSOR FOR
        SELECT id_producto, SUM(cantidad) FROM detalle_ventas
        WHERE id_venta = p_venta GROUP BY id_producto ORDER BY id_producto;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

    START TRANSACTION;
    SELECT estado INTO v_estado FROM ventas WHERE id_venta = p_venta FOR UPDATE;
    IF v_estado IS NULL OR v_estado <> 'completada' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se cancela una venta completada una vez';
    END IF;
    IF p_motivo IS NULL OR TRIM(p_motivo) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Escribe el motivo';
    END IF;
    IF EXISTS (SELECT 1 FROM envios WHERE id_venta = p_venta
               AND estado IN ('enviado', 'entregado')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El pedido ya fue enviado o entregado';
    END IF;
    OPEN v_cursor;
    lectura: LOOP
        FETCH v_cursor INTO v_producto, v_cantidad;
        IF v_fin THEN LEAVE lectura; END IF;
        UPDATE productos SET stock = stock + v_cantidad WHERE id_producto = v_producto;
    END LOOP;
    CLOSE v_cursor;
    UPDATE ventas SET estado = 'cancelada' WHERE id_venta = p_venta;
    UPDATE envios SET estado = 'cancelado' WHERE id_venta = p_venta;
    -- Se conserva el pago histórico. El reembolso monetario se gestiona externamente.
    INSERT INTO auditoria (usuario_bd, tabla_afectada, accion, id_registro, detalle)
    VALUES (USER(), 'ventas', 'CANCELAR_VENTA', p_venta,
            CONCAT(p_motivo, '. Stock restituido. Revisar reembolso del pago registrado.'));
    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_recibir_compra` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_recibir_compra`(IN p_compra INT UNSIGNED)
BEGIN
    DECLARE v_estado VARCHAR(20) DEFAULT NULL;
    DECLARE v_producto, v_cantidad INT UNSIGNED;
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_subtotal DECIMAL(12,2);
    DECLARE v_cursor CURSOR FOR
        SELECT id_producto, SUM(cantidad) FROM detalle_compras
        WHERE id_compra = p_compra GROUP BY id_producto ORDER BY id_producto;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

    START TRANSACTION;
    SELECT estado INTO v_estado FROM compras WHERE id_compra = p_compra FOR UPDATE;
    IF v_estado IS NULL OR v_estado <> 'pendiente' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La compra debe existir y estar pendiente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM detalle_compras WHERE id_compra = p_compra)
       OR EXISTS (SELECT 1 FROM detalle_compras WHERE id_compra = p_compra
                  AND subtotal <> ROUND(cantidad * precio_unitario, 2)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Compra sin detalles o importes incorrectos';
    END IF;

    OPEN v_cursor;
    lectura: LOOP
        FETCH v_cursor INTO v_producto, v_cantidad;
        IF v_fin THEN LEAVE lectura; END IF;
        UPDATE productos SET stock = stock + v_cantidad
        WHERE id_producto = v_producto;
    END LOOP;
    CLOSE v_cursor;
    SELECT SUM(subtotal) INTO v_subtotal FROM detalle_compras WHERE id_compra = p_compra;
    UPDATE compras SET subtotal = v_subtotal, total = v_subtotal + iva,
        estado = 'recibida', fecha_recepcion = NOW()
    WHERE id_compra = p_compra;
    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_venta` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_venta`(
    IN p_folio VARCHAR(20), IN p_usuario INT UNSIGNED,
    IN p_cliente INT UNSIGNED, IN p_direccion INT UNSIGNED,
    IN p_canal VARCHAR(10), IN p_productos JSON,
    IN p_metodo VARCHAR(20), OUT p_venta INT UNSIGNED
)
BEGIN
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_producto, v_cantidad INT UNSIGNED;
    DECLARE v_precio DECIMAL(10,2);
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_i INT DEFAULT 0;
    DECLARE v_item JSON;
    DECLARE v_cursor CURSOR FOR
        SELECT id_producto, SUM(cantidad)
        FROM JSON_TABLE(p_productos, '$[*]' COLUMNS (
            id_producto INT PATH '$.id_producto' ERROR ON EMPTY ERROR ON ERROR,
            cantidad INT PATH '$.cantidad' ERROR ON EMPTY ERROR ON ERROR
        )) AS j
        GROUP BY id_producto ORDER BY id_producto;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_venta = NULL;
        RESIGNAL;
    END;

    SET p_venta = NULL;
    START TRANSACTION;
    IF p_folio IS NULL OR TRIM(p_folio) = '' OR p_canal IS NULL
       OR p_canal NOT IN ('local', 'online')
       OR p_metodo IS NULL
       OR p_metodo NOT IN ('efectivo','tarjeta','transferencia','paypal','oxxo') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Folio canal o metodo invalido';
    END IF;
    IF p_productos IS NULL OR JSON_TYPE(p_productos) <> 'ARRAY'
       OR JSON_LENGTH(p_productos) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Enviar un arreglo JSON con productos';
    END IF;
    WHILE v_i < JSON_LENGTH(p_productos) DO
        SET v_item = JSON_EXTRACT(p_productos, CONCAT('$[',v_i,']'));
        IF COALESCE(JSON_TYPE(v_item), 'NULL') <> 'OBJECT'
           OR COALESCE(JSON_TYPE(JSON_EXTRACT(v_item,'$.id_producto')), 'NULL') NOT IN ('INTEGER','UNSIGNED INTEGER')
           OR COALESCE(JSON_TYPE(JSON_EXTRACT(v_item,'$.cantidad')), 'NULL') NOT IN ('INTEGER','UNSIGNED INTEGER') THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cada producto requiere id y cantidad enteros';
        END IF;
        IF CAST(JSON_EXTRACT(v_item,'$.id_producto') AS SIGNED) NOT BETWEEN 1 AND 2147483647
           OR CAST(JSON_EXTRACT(v_item,'$.cantidad') AS SIGNED) NOT BETWEEN 1 AND 2147483647 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Identificadores o cantidades fuera de rango';
        END IF;
        SET v_i = v_i + 1;
    END WHILE;
    IF NOT EXISTS (SELECT 1 FROM usuarios WHERE id_usuario = p_usuario AND activo = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuario inexistente o inactivo';
    END IF;
    IF p_cliente IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM clientes WHERE id_cliente = p_cliente AND activo = 1
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente inexistente o inactivo';
    END IF;

    INSERT INTO ventas (folio, canal, id_cliente, id_usuario, id_direccion_envio, estado)
    VALUES (p_folio, p_canal, p_cliente, p_usuario,
            IF(p_canal = 'online', p_direccion, NULL), 'pendiente');
    SET p_venta = LAST_INSERT_ID();

    OPEN v_cursor;
    lectura: LOOP
        FETCH v_cursor INTO v_producto, v_cantidad;
        IF v_fin THEN LEAVE lectura; END IF;
        SET v_precio = NULL;
        BEGIN
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_precio = NULL;
            SELECT precio_venta INTO v_precio FROM productos
            WHERE id_producto = v_producto AND activo = 1 FOR UPDATE;
        END;
        IF v_precio IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Producto inexistente o inactivo';
        END IF;
        -- El trigger calcula el subtotal y descuenta existencias una sola vez.
        INSERT INTO detalle_ventas
            (id_venta, id_producto, cantidad, precio_unitario, subtotal)
        VALUES (p_venta, v_producto, v_cantidad, v_precio, 0);
    END LOOP;
    CLOSE v_cursor;

    SELECT SUM(subtotal) INTO v_total FROM detalle_ventas WHERE id_venta = p_venta;
    UPDATE ventas SET subtotal = v_total, total = v_total, estado = 'completada'
    WHERE id_venta = p_venta;
    INSERT INTO pagos (id_venta, monto, metodo) VALUES (p_venta, v_total, p_metodo);
    IF p_canal = 'online' THEN
        INSERT INTO envios (id_venta, empresa_paqueteria)
        VALUES (p_venta, 'Reparto local');
    END IF;
    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_clientes_sin_compras` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_clientes_sin_compras`()
    READS SQL DATA
BEGIN     SELECT         c.id_cliente,         CONCAT(c.nombre, ' ', c.apellido) AS cliente,         c.email,         c.telefono,         p.nombre AS pais,         c.fecha_registro,         DATEDIFF(CURDATE(), c.fecha_registro)             AS dias_registrado     FROM clientes c     JOIN paises p ON p.id_pais = c.id_pais     LEFT JOIN ventas v         ON v.id_cliente = c.id_cliente        AND v.estado = 'completada'     WHERE c.activo = 1       AND v.id_venta IS NULL     ORDER BY c.fecha_registro DESC, c.id_cliente; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_clientes_top` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_clientes_top`(     IN p_limite INT )
    READS SQL DATA
BEGIN     IF p_limite IS NULL OR p_limite < 1 THEN         SIGNAL SQLSTATE '45000'         SET MESSAGE_TEXT = 'El limite debe ser mayor que cero';     END IF;      SELECT         c.id_cliente,         CONCAT(c.nombre, ' ', c.apellido) AS cliente,         c.email,         p.nombre AS pais,         COUNT(v.id_venta) AS numero_compras,         SUM(v.total) AS total_gastado,         MAX(v.fecha_venta) AS ultima_compra,         c.puntos_lealtad     FROM clientes c     JOIN paises p ON p.id_pais = c.id_pais     JOIN ventas v ON v.id_cliente = c.id_cliente     WHERE v.estado = 'completada'     GROUP BY         c.id_cliente,         c.nombre,         c.apellido,         c.email,         p.id_pais,         p.nombre,         c.puntos_lealtad     ORDER BY total_gastado DESC, c.id_cliente     LIMIT p_limite; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_comparativa_mensual` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_comparativa_mensual`()
BEGIN     DECLARE v_id INT UNSIGNED;     DECLARE v_categoria VARCHAR(60);     DECLARE v_actual DECIMAL(18,2);     DECLARE v_anterior DECIMAL(18,2);     DECLARE v_variacion DECIMAL(18,2);     DECLARE v_inicio_mes DATE;     DECLARE v_fin BOOLEAN DEFAULT FALSE;      DECLARE cur CURSOR FOR         SELECT id_categoria, nombre         FROM categorias         WHERE activa = 1         ORDER BY id_categoria;      DECLARE CONTINUE HANDLER FOR NOT FOUND         SET v_fin = TRUE;      SET v_inicio_mes = CAST(         DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE     );      DROP TEMPORARY TABLE IF EXISTS tmp_p4_comparativa;      CREATE TEMPORARY TABLE tmp_p4_comparativa (         id_categoria INT UNSIGNED,         categoria VARCHAR(60),         importe_mes_actual DECIMAL(18,2),         importe_mes_anterior DECIMAL(18,2),         variacion_porcentaje DECIMAL(18,2)     );      OPEN cur;      lectura: LOOP         FETCH cur INTO v_id, v_categoria;          IF v_fin THEN             LEAVE lectura;         END IF;          SELECT COALESCE(SUM(d.subtotal), 0)         INTO v_actual         FROM detalle_ventas d         JOIN productos p ON p.id_producto = d.id_producto         JOIN ventas v ON v.id_venta = d.id_venta         WHERE p.id_categoria = v_id           AND v.estado = 'completada'           AND v.fecha_venta >= v_inicio_mes           AND v.fecha_venta < v_inicio_mes + INTERVAL 1 MONTH;          SELECT COALESCE(SUM(d.subtotal), 0)         INTO v_anterior         FROM detalle_ventas d         JOIN productos p ON p.id_producto = d.id_producto         JOIN ventas v ON v.id_venta = d.id_venta         WHERE p.id_categoria = v_id           AND v.estado = 'completada'           AND v.fecha_venta >= v_inicio_mes - INTERVAL 1 MONTH           AND v.fecha_venta < v_inicio_mes;          IF v_anterior > 0 THEN             SET v_variacion = ROUND(                 (v_actual - v_anterior) * 100 / v_anterior,                 2             );         ELSE             SET v_variacion = NULL;         END IF;          INSERT INTO tmp_p4_comparativa         VALUES (             v_id, v_categoria,             v_actual, v_anterior, v_variacion         );     END LOOP;      CLOSE cur;      SELECT *     FROM tmp_p4_comparativa     ORDER BY importe_mes_actual DESC, id_categoria;      DROP TEMPORARY TABLE tmp_p4_comparativa; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_productos_sin_venta` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_productos_sin_venta`()
    READS SQL DATA
BEGIN     SELECT         p.id_producto,         p.nombre,         p.presentacion,         c.nombre AS categoria,         m.nombre AS marca,         p.stock,         p.precio_venta     FROM productos p     JOIN categorias c         ON c.id_categoria = p.id_categoria     JOIN marcas m         ON m.id_marca = p.id_marca     WHERE p.activo = 1       AND NOT EXISTS (           SELECT 1           FROM detalle_ventas d           JOIN ventas v ON v.id_venta = d.id_venta           WHERE d.id_producto = p.id_producto             AND v.estado = 'completada'       )     ORDER BY p.nombre, p.id_producto; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_resumen_dashboard` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_resumen_dashboard`(     OUT p_ventas_hoy INT,     OUT p_ingreso_hoy DECIMAL(12,2),     OUT p_ventas_mes INT,     OUT p_ingreso_mes DECIMAL(12,2),     OUT p_clientes_total INT,     OUT p_stock_bajo INT,     OUT p_ticket_mes DECIMAL(12,2) )
    READS SQL DATA
BEGIN     DECLARE v_inicio_mes DATE;      SET v_inicio_mes = CAST(         DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE     );      SELECT COUNT(*), COALESCE(SUM(total), 0)     INTO p_ventas_hoy, p_ingreso_hoy     FROM ventas     WHERE fecha_venta >= CURDATE()       AND fecha_venta < CURDATE() + INTERVAL 1 DAY       AND estado = 'completada';      SELECT COUNT(*),            COALESCE(SUM(total), 0),            COALESCE(AVG(total), 0)     INTO p_ventas_mes, p_ingreso_mes, p_ticket_mes     FROM ventas     WHERE fecha_venta >= v_inicio_mes       AND fecha_venta < v_inicio_mes + INTERVAL 1 MONTH       AND estado = 'completada';      SELECT COUNT(*) INTO p_clientes_total     FROM clientes     WHERE activo = 1;      SELECT COUNT(*) INTO p_stock_bajo     FROM productos     WHERE activo = 1       AND stock < stock_minimo; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_stock_bajo` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_stock_bajo`()
    READS SQL DATA
BEGIN     SELECT         p.id_producto,         p.nombre,         p.presentacion,         c.nombre AS categoria,         m.nombre AS marca,         p.stock,         p.stock_minimo,         p.stock_minimo - p.stock AS faltante,         p.precio_compra,         ROUND(             (p.stock_minimo - p.stock) * p.precio_compra,             2         ) AS costo_reposicion_minima     FROM productos p     JOIN categorias c         ON c.id_categoria = p.id_categoria     JOIN marcas m         ON m.id_marca = p.id_marca     WHERE p.activo = 1       AND p.stock < p.stock_minimo     ORDER BY faltante DESC, p.id_producto; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_top_productos` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_top_productos`(     IN p_limite INT )
    READS SQL DATA
BEGIN     IF p_limite IS NULL OR p_limite < 1 THEN         SIGNAL SQLSTATE '45000'         SET MESSAGE_TEXT = 'El limite debe ser mayor que cero';     END IF;      SELECT         p.id_producto,         p.nombre,         p.presentacion,         c.nombre AS categoria,         SUM(d.cantidad) AS unidades_vendidas,         COUNT(DISTINCT d.id_venta) AS numero_ventas,         SUM(d.subtotal) AS importe_vendido     FROM detalle_ventas d     JOIN productos p         ON p.id_producto = d.id_producto     JOIN categorias c         ON c.id_categoria = p.id_categoria     JOIN ventas v         ON v.id_venta = d.id_venta     WHERE v.estado = 'completada'     GROUP BY         p.id_producto,         p.nombre,         p.presentacion,         c.id_categoria,         c.nombre     ORDER BY unidades_vendidas DESC, p.id_producto ASC     LIMIT p_limite; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_ventas_categoria` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_ventas_categoria`(     IN p_desde DATE,     IN p_hasta DATE )
    READS SQL DATA
BEGIN     DECLARE v_total_productos DECIMAL(18,2);      IF p_desde IS NULL OR p_hasta IS NULL        OR p_desde > p_hasta THEN         SIGNAL SQLSTATE '45000'         SET MESSAGE_TEXT = 'Rango de fechas invalido';     END IF;      SELECT COALESCE(SUM(d.subtotal), 0)     INTO v_total_productos     FROM detalle_ventas d     JOIN ventas v ON v.id_venta = d.id_venta     WHERE v.estado = 'completada'       AND v.fecha_venta >= p_desde       AND v.fecha_venta < DATE_ADD(p_hasta, INTERVAL 1 DAY);      SELECT         c.id_categoria,         c.nombre AS categoria,         COUNT(DISTINCT v.id_venta) AS numero_ventas,         SUM(d.cantidad) AS unidades_vendidas,         SUM(d.subtotal) AS importe_productos,         CASE             WHEN v_total_productos > 0 THEN                 ROUND(                     SUM(d.subtotal) * 100 / v_total_productos,                     2                 )             ELSE 0         END AS porcentaje_importe     FROM detalle_ventas d     JOIN productos p ON p.id_producto = d.id_producto     JOIN categorias c ON c.id_categoria = p.id_categoria     JOIN ventas v ON v.id_venta = d.id_venta     WHERE v.estado = 'completada'       AND v.fecha_venta >= p_desde       AND v.fecha_venta < DATE_ADD(p_hasta, INTERVAL 1 DAY)     GROUP BY c.id_categoria, c.nombre     ORDER BY importe_productos DESC, c.id_categoria; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_ventas_periodo` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_ventas_periodo`(     IN p_desde DATE,     IN p_hasta DATE )
    READS SQL DATA
BEGIN     IF p_desde IS NULL OR p_hasta IS NULL        OR p_desde > p_hasta THEN         SIGNAL SQLSTATE '45000'         SET MESSAGE_TEXT = 'Rango de fechas invalido';     END IF;      SELECT         DATE(fecha_venta) AS fecha,         COUNT(*) AS numero_ventas,         SUM(total) AS ingreso_total,         ROUND(AVG(total), 2) AS ticket_promedio,         COUNT(DISTINCT id_cliente) AS clientes_identificados,         SUM(canal = 'local') AS ventas_local,         SUM(canal = 'online') AS ventas_online     FROM ventas     WHERE fecha_venta >= p_desde       AND fecha_venta < DATE_ADD(p_hasta, INTERVAL 1 DAY)       AND estado = 'completada'     GROUP BY DATE(fecha_venta)     ORDER BY fecha DESC; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_reporte_ventas_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_reporte_ventas_usuario`(     IN p_desde DATE,     IN p_hasta DATE )
    READS SQL DATA
BEGIN     IF p_desde IS NULL OR p_hasta IS NULL        OR p_desde > p_hasta THEN         SIGNAL SQLSTATE '45000'         SET MESSAGE_TEXT = 'Rango de fechas invalido';     END IF;      SELECT         u.id_usuario,         u.nombre_completo,         r.nombre AS rol,         COUNT(v.id_venta) AS numero_ventas,         COALESCE(SUM(v.total), 0) AS ingreso_total,         ROUND(COALESCE(AVG(v.total), 0), 2)             AS ticket_promedio     FROM usuarios u     JOIN roles r ON r.id_rol = u.id_rol     LEFT JOIN ventas v         ON v.id_usuario = u.id_usuario        AND v.estado = 'completada'        AND v.fecha_venta >= p_desde        AND v.fecha_venta < DATE_ADD(p_hasta, INTERVAL 1 DAY)     GROUP BY         u.id_usuario,         u.nombre_completo,         r.id_rol,         r.nombre     HAVING COUNT(v.id_venta) > 0     ORDER BY ingreso_total DESC, u.id_usuario; END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-03 21:25:24

-- Reportes autorizados para el cajero.
GRANT EXECUTE
ON PROCEDURE puntopapel.sp_reporte_resumen_dashboard
TO 'pp3_rol_cajero'@'%';

GRANT EXECUTE
ON PROCEDURE puntopapel.sp_reporte_ventas_periodo
TO 'pp3_rol_cajero'@'%';

GRANT EXECUTE ON PROCEDURE puntopapel.sp_registrar_venta TO 'pp3_rol_cajero'@'%';
GRANT EXECUTE ON PROCEDURE puntopapel.sp_recibir_compra TO 'pp3_rol_almacenista'@'%';