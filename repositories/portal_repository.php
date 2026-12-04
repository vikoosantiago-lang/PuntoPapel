<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/db.php';

function consultarCatalogoPublico(): array
{
    $pdo = conexionCuenta('portal');

    return consultarTodos(
        $pdo,
        'SELECT
            id_producto,
            nombre,
            presentacion,
            categoria,
            marca,
            precio_venta,
            stock
         FROM v_pp3_catalogo
         ORDER BY nombre, id_producto'
    );
}