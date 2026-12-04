-- Actividad 3. Root reinstala los siete triggers conocidos con DEFINER dedicado.
-- No ejecutar durante ventas concurrentes. No cambia procedimientos ni filas.
-- Integrante 2. Ejecutar como administrador después del seed.
USE puntopapel;
DELIMITER $$

DROP TRIGGER IF EXISTS tr_validar_venta_online$$
CREATE DEFINER='pp3_trigger'@'localhost' TRIGGER tr_validar_venta_online BEFORE INSERT ON ventas
FOR EACH ROW
BEGIN
    IF NEW.canal = 'online' AND (
        NEW.id_cliente IS NULL OR NEW.id_direccion_envio IS NULL OR
        NOT EXISTS (SELECT 1 FROM direcciones_cliente
                    WHERE id_direccion = NEW.id_direccion_envio
                      AND id_cliente = NEW.id_cliente AND activa = 1)
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente o direccion online invalida';
    END IF;
    IF NEW.canal = 'local' AND NEW.costo_envio <> 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Venta local sin costo de envio';
    END IF;
END$$

DROP TRIGGER IF EXISTS tr_validar_venta_actualizada$$
CREATE DEFINER='pp3_trigger'@'localhost' TRIGGER tr_validar_venta_actualizada BEFORE UPDATE ON ventas
FOR EACH ROW
BEGIN
    IF NEW.canal = 'online' AND (
        NEW.id_cliente IS NULL OR NEW.id_direccion_envio IS NULL OR
        NOT EXISTS (SELECT 1 FROM direcciones_cliente
                    WHERE id_direccion = NEW.id_direccion_envio
                      AND id_cliente = NEW.id_cliente AND activa = 1)
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cliente o direccion online invalida';
    END IF;
    IF NEW.canal = 'local' AND NEW.costo_envio <> 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Venta local sin costo de envio';
    END IF;
END$$

DROP TRIGGER IF EXISTS tr_validar_detalle_venta$$
CREATE DEFINER='pp3_trigger'@'localhost' TRIGGER tr_validar_detalle_venta BEFORE INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    IF NEW.cantidad = 0 OR NEW.precio_unitario <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cantidad y precio deben ser positivos';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM ventas
                   WHERE id_venta = NEW.id_venta AND estado = 'pendiente') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La venta debe estar pendiente al agregar productos';
    END IF;
    SET NEW.subtotal = ROUND(NEW.cantidad * NEW.precio_unitario, 2);
END$$

DROP TRIGGER IF EXISTS tr_descontar_stock_venta$$
CREATE DEFINER='pp3_trigger'@'localhost' TRIGGER tr_descontar_stock_venta AFTER INSERT ON detalle_ventas
FOR EACH ROW
BEGIN
    -- UPDATE condicional bloquea el producto y evita sobreventa concurrente.
    UPDATE productos SET stock = stock - NEW.cantidad
    WHERE id_producto = NEW.id_producto AND activo = 1 AND stock >= NEW.cantidad;
    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Producto inactivo o stock insuficiente';
    END IF;
END$$

DROP TRIGGER IF EXISTS tr_alerta_stock$$
CREATE DEFINER='pp3_trigger'@'localhost' TRIGGER tr_alerta_stock AFTER UPDATE ON productos
FOR EACH ROW
BEGIN
    IF NEW.stock < NEW.stock_minimo THEN
        IF EXISTS (SELECT 1 FROM alertas_stock
                   WHERE id_producto = NEW.id_producto AND atendida = 0) THEN
            UPDATE alertas_stock
            SET stock_actual = NEW.stock, stock_minimo = NEW.stock_minimo,
                fecha_alerta = CURRENT_TIMESTAMP
            WHERE id_producto = NEW.id_producto AND atendida = 0;
        ELSE
            INSERT INTO alertas_stock (id_producto, stock_actual, stock_minimo)
            VALUES (NEW.id_producto, NEW.stock, NEW.stock_minimo);
        END IF;
    ELSE
        UPDATE alertas_stock SET atendida = 1
        WHERE id_producto = NEW.id_producto AND atendida = 0;
    END IF;
END$$

DROP TRIGGER IF EXISTS tr_auditar_precio$$
CREATE DEFINER='pp3_trigger'@'localhost' TRIGGER tr_auditar_precio AFTER UPDATE ON productos
FOR EACH ROW
BEGIN
    IF OLD.precio_venta <> NEW.precio_venta OR OLD.precio_compra <> NEW.precio_compra THEN
        INSERT INTO auditoria (usuario_bd, tabla_afectada, accion, id_registro, detalle)
        VALUES (USER(), 'productos', 'CAMBIO_PRECIO', NEW.id_producto,
                CONCAT('Venta ', OLD.precio_venta, ' -> ', NEW.precio_venta,
                       '. Compra ', OLD.precio_compra, ' -> ', NEW.precio_compra));
    END IF;
END$$

DROP TRIGGER IF EXISTS tr_auditar_stock$$
CREATE DEFINER='pp3_trigger'@'localhost' TRIGGER tr_auditar_stock AFTER UPDATE ON productos
FOR EACH ROW
BEGIN
    IF OLD.stock <> NEW.stock THEN
        INSERT INTO auditoria (usuario_bd, tabla_afectada, accion, id_registro, detalle)
        VALUES (USER(), 'productos', 'CAMBIO_STOCK', NEW.id_producto,
                CONCAT('Stock ', OLD.stock, ' -> ', NEW.stock));
    END IF;
END$$

DELIMITER ;
SHOW TRIGGERS;
