<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/db.php';

function listarVentas(PDO $pdo): array
{
    return consultarTodos(
        $pdo,
        "SELECT
            v.id_venta,
            v.folio,
            v.fecha_venta,
            COALESCE(
                CONCAT(c.nombre, ' ', c.apellido),
                'Público general'
            ) AS cliente,
            v.canal,
            v.total,
            v.estado
         FROM ventas v
         LEFT JOIN v_pp3_clientes c
             ON c.id_cliente = v.id_cliente
         ORDER BY v.fecha_venta DESC, v.id_venta DESC
         LIMIT 100"
    );
}
/**
 * Registra una venta local de un producto.
 * El precio y el total los calcula el procedimiento.
 */
function registrarVentaLocal(
    PDO $pdo,
    string $folio,
    int $idUsuario,
    int $idProducto,
    int $cantidad,
    string $metodo
): int {
    if ($idUsuario < 1 || $idProducto < 1 || $cantidad < 1) {
        throw new InvalidArgumentException(
            'El usuario, producto y cantidad deben ser válidos.'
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

    $productos = json_encode(
        [
            [
                'id_producto' => $idProducto,
                'cantidad' => $cantidad,
            ],
        ],
        JSON_THROW_ON_ERROR
    );

    // Evita recuperar un identificador de una llamada anterior.
    $pdo->exec('SET @p5_venta = NULL');

    $consulta = $pdo->prepare(
        'CALL sp_registrar_venta(
            ?, ?, ?, ?, ?, ?, ?, @p5_venta
        )'
    );

    try {
        $consulta->execute([
            $folio,
            $idUsuario,
            null,
            null,
            'local',
            $productos,
            $metodo,
        ]);
    } finally {
        $consulta->closeCursor();
    }

    $resultado = consultarUno(
        $pdo,
        'SELECT @p5_venta AS id_venta'
    );

    $idVenta = (int)($resultado['id_venta'] ?? 0);

    if ($idVenta < 1) {
        throw new RuntimeException(
            'No se obtuvo el identificador de la venta.'
        );
    }

    return $idVenta;
}