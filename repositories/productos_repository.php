<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/db.php';

function listarProductos(PDO $pdo, string $rol): array
{
    if ($rol === 'cajero') {
        return consultarTodos(
            $pdo,
            'SELECT id_producto, nombre, presentacion,
                    categoria, marca, precio_venta, stock
             FROM v_pp3_catalogo
             ORDER BY nombre, id_producto'
        );
    }

    return consultarTodos(
        $pdo,
        'SELECT p.id_producto, p.nombre, p.presentacion,
                c.nombre AS categoria,
                m.nombre AS marca,
                p.precio_venta, p.stock
         FROM productos p
         JOIN categorias c ON c.id_categoria = p.id_categoria
         JOIN marcas m ON m.id_marca = p.id_marca
         WHERE p.activo = 1
         ORDER BY p.nombre, p.id_producto'
    );
}