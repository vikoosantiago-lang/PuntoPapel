<?php
declare(strict_types=1);

/**
 * Registra una venta local mediante una transacción PDO.
 * Cada elemento contiene id_producto y cantidad como enteros.
 */
function registrarVentaConTransaccion(
    PDO $pdo,
    string $folio,
    int $idUsuario,
    array $productos,
    string $metodo
): int {
    if ($pdo->inTransaction()) {
        throw new LogicException(
            'Ya existe una transacción abierta.'
        );
    }

    if ($folio === '' || strlen($folio) > 20) {
        throw new InvalidArgumentException(
            'El folio debe contener entre 1 y 20 caracteres.'
        );
    }

    if ($idUsuario < 1 || !$productos) {
        throw new InvalidArgumentException(
            'Indica un usuario y al menos un producto.'
        );
    }

    if (!in_array(
        $metodo,
        ['efectivo', 'tarjeta', 'transferencia'],
        true
    )) {
        throw new InvalidArgumentException(
            'Método de pago no permitido.'
        );
    }

    // Validar y agrupar productos repetidos.
    $cantidades = [];

    foreach ($productos as $producto) {
        if (
            !is_array($producto)
            || !isset(
                $producto['id_producto'],
                $producto['cantidad']
            )
            || !is_int($producto['id_producto'])
            || !is_int($producto['cantidad'])
            || $producto['id_producto'] < 1
            || $producto['cantidad'] < 1
            || $producto['cantidad'] > 10000
        ) {
            throw new InvalidArgumentException(
                'Producto o cantidad inválidos.'
            );
        }

        $id = $producto['id_producto'];

        $cantidades[$id] = ($cantidades[$id] ?? 0)
            + $producto['cantidad'];

        if ($cantidades[$id] > 10000) {
            throw new InvalidArgumentException(
                'La cantidad máxima por producto es 10000.'
            );
        }
    }

    // Mantener un orden uniforme al procesar productos.
    ksort($cantidades, SORT_NUMERIC);

    try {
        $pdo->beginTransaction();

        // 1. Crear la cabecera como pendiente.
        $stmt = $pdo->prepare(
            "INSERT INTO ventas (
                folio,
                canal,
                id_cliente,
                id_usuario,
                id_direccion_envio,
                subtotal,
                total,
                estado
            ) VALUES (
                :folio,
                'local',
                NULL,
                :usuario,
                NULL,
                0,
                0,
                'pendiente'
            )"
        );

        try {
            $stmt->execute([
                ':folio' => $folio,
                ':usuario' => $idUsuario,
            ]);
        } finally {
            $stmt->closeCursor();
        }

        $idVenta = (int)$pdo->lastInsertId();

        // 2. Consultar el precio desde el catálogo autorizado.
        $consultaPrecio = $pdo->prepare(
            "SELECT precio_venta
             FROM v_pp3_catalogo
             WHERE id_producto = :producto"
        );

        $insertarDetalle = $pdo->prepare(
            "INSERT INTO detalle_ventas (
                id_venta,
                id_producto,
                cantidad,
                precio_unitario,
                subtotal
            ) VALUES (
                :venta,
                :producto,
                :cantidad,
                :precio,
                0
            )"
        );

        try {
            foreach ($cantidades as $idProducto => $cantidad) {
                try {
                    $consultaPrecio->execute([
                        ':producto' => $idProducto,
                    ]);

                    $producto = $consultaPrecio->fetch(
                        PDO::FETCH_ASSOC
                    );
                } finally {
                    $consultaPrecio->closeCursor();
                }

                if ($producto === false) {
                    throw new RuntimeException(
                        'Producto inexistente o inactivo.'
                    );
                }

                try {
                    $insertarDetalle->execute([
                        ':venta' => $idVenta,
                        ':producto' => $idProducto,
                        ':cantidad' => $cantidad,
                        ':precio' => $producto['precio_venta'],
                    ]);
                } finally {
                    $insertarDetalle->closeCursor();
                }

                // Los triggers calculan el subtotal y
                // descuentan stock. No se descuenta en PHP.
            }
        } finally {
            $consultaPrecio->closeCursor();
            $insertarDetalle->closeCursor();
        }

        // 3. Calcular el total en MySQL usando DECIMAL.
        $stmt = $pdo->prepare(
            "SELECT SUM(subtotal)
             FROM detalle_ventas
             WHERE id_venta = :venta"
        );

        try {
            $stmt->execute([':venta' => $idVenta]);
            $total = $stmt->fetchColumn();
        } finally {
            $stmt->closeCursor();
        }

        if ($total === false || $total === null) {
            throw new RuntimeException(
                'No se pudo calcular el total.'
            );
        }

        // 4. Actualizar los importes de la venta.
        $stmt = $pdo->prepare(
            "UPDATE ventas
             SET subtotal = :subtotal,
                 total = :total
             WHERE id_venta = :venta
               AND estado = 'pendiente'"
        );

        try {
            $stmt->execute([
                ':subtotal' => $total,
                ':total' => $total,
                ':venta' => $idVenta,
            ]);
        } finally {
            $stmt->closeCursor();
        }

        // 5. Registrar el pago.
        $stmt = $pdo->prepare(
            "INSERT INTO pagos (
                id_venta,
                monto,
                metodo
            ) VALUES (
                :venta,
                :monto,
                :metodo
            )"
        );

        try {
            $stmt->execute([
                ':venta' => $idVenta,
                ':monto' => $total,
                ':metodo' => $metodo,
            ]);
        } finally {
            $stmt->closeCursor();
        }

        // 6. Marcar la venta como completada.
        $stmt = $pdo->prepare(
            "UPDATE ventas
             SET estado = 'completada'
             WHERE id_venta = :venta
               AND estado = 'pendiente'"
        );

        try {
            $stmt->execute([':venta' => $idVenta]);

            if ($stmt->rowCount() !== 1) {
                throw new RuntimeException(
                    'No se pudo completar la venta.'
                );
            }
        } finally {
            $stmt->closeCursor();
        }

        // 7. Confirmar todas las operaciones.
        $pdo->commit();

        return $idVenta;

    } catch (Throwable $e) {
        // Deshacer también los cambios de los triggers.
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }

        // El módulo mostrará el mensaje correspondiente.
        throw $e;
    }
}

/**
 * Adaptador para el formulario actual de un solo producto.
 */
function registrarVentaLocalConTransaccion(
    PDO $pdo,
    string $folio,
    int $idUsuario,
    int $idProducto,
    int $cantidad,
    string $metodo
): int {
    return registrarVentaConTransaccion(
        $pdo,
        $folio,
        $idUsuario,
        [
            [
                'id_producto' => $idProducto,
                'cantidad' => $cantidad,
            ],
        ],
        $metodo
    );
}