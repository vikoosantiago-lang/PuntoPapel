<?php
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(403);
    exit('Esta prueba solo se ejecuta en terminal.');
}

require_once __DIR__ . '/../config/database.php';
require_once __DIR__
    . '/../repositories/ventas_transaccion_repository.php';

$pdo = conectarSegunRol('cajero');
$folio = 'RB-' . bin2hex(random_bytes(8));

function consultarStocksPrueba(PDO $pdo): array
{
    $stmt = $pdo->query(
        "SELECT id_producto, stock
         FROM v_pp3_catalogo
         WHERE id_producto IN (8, 9)
         ORDER BY id_producto"
    );

    try {
        return $stmt->fetchAll(PDO::FETCH_KEY_PAIR);
    } finally {
        $stmt->closeCursor();
    }
}

$antes = consultarStocksPrueba($pdo);

if (
    count($antes) !== 2
    || (int)$antes[8] < 1
    || (int)$antes[9] >= 10000
) {
    exit("Los productos no cumplen las condiciones de prueba.\n");
}

echo "Folio de prueba: $folio\n";
echo "Stock inicial producto 8: {$antes[8]}\n";
echo "Stock inicial producto 9: {$antes[9]}\n";

$errorEsperado = false;

try {
    registrarVentaConTransaccion(
        $pdo,
        $folio,
        1,
        [
            [
                'id_producto' => 8,
                'cantidad' => 1,
            ],
            [
                'id_producto' => 9,
                'cantidad' => (int)$antes[9] + 1,
            ],
        ],
        'efectivo'
    );

    echo "\nFALLO DE PRUEBA: la venta se confirmó inesperadamente.\n";

} catch (PDOException $e) {
    echo "\nError recibido: {$e->getMessage()}\n";

    $errorEsperado =
        ($e->errorInfo[0] ?? '') === '45000'
        && (int)($e->errorInfo[1] ?? 0) === 1644
        && stripos($e->getMessage(), 'stock insuficiente') !== false;

} catch (Throwable $e) {
    echo "\nError diferente al esperado: {$e->getMessage()}\n";
}

$despues = consultarStocksPrueba($pdo);

$stmt = $pdo->prepare(
    "SELECT
        COUNT(*) AS ventas,
        (SELECT COUNT(*)
         FROM detalle_ventas d
         INNER JOIN ventas v ON v.id_venta = d.id_venta
         WHERE v.folio = :folio_detalles) AS detalles,
        (SELECT COUNT(*)
         FROM pagos p
         INNER JOIN ventas v ON v.id_venta = p.id_venta
         WHERE v.folio = :folio_pagos) AS pagos
     FROM ventas
     WHERE folio = :folio_venta"
);

try {
    $stmt->execute([
        ':folio_detalles' => $folio,
        ':folio_pagos' => $folio,
        ':folio_venta' => $folio,
    ]);

    $conteos = $stmt->fetch(PDO::FETCH_ASSOC);
} finally {
    $stmt->closeCursor();
}

echo "\nStock final producto 8: {$despues[8]}\n";
echo "Stock final producto 9: {$despues[9]}\n";
echo "Ventas del folio: {$conteos['ventas']}\n";
echo "Detalles del folio: {$conteos['detalles']}\n";
echo "Pagos del folio: {$conteos['pagos']}\n";
echo 'Transacción abierta: '
    . ($pdo->inTransaction() ? 'SI' : 'NO') . "\n";

$correcto =
    $errorEsperado
    && $antes == $despues
    && (int)$conteos['ventas'] === 0
    && (int)$conteos['detalles'] === 0
    && (int)$conteos['pagos'] === 0
    && !$pdo->inTransaction();

echo $correcto
    ? "\nROLLBACK COMPROBADO.\n"
    : "\nREVISAR: la prueba no cumple todos los resultados esperados.\n";