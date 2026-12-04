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
                c.nombre AS categoria, m.nombre AS marca,
                p.precio_venta, p.stock
         FROM productos p
         JOIN categorias c ON c.id_categoria = p.id_categoria
         JOIN marcas m ON m.id_marca = p.id_marca
         WHERE p.activo = 1
         ORDER BY p.nombre, p.id_producto'
    );
}

function listarProductosGestion(PDO $pdo): array
{
    return consultarTodos(
        $pdo,
        'SELECT p.id_producto, p.nombre, p.presentacion,
                c.nombre AS categoria, m.nombre AS marca,
                p.precio_venta, p.stock, p.activo
         FROM productos p
         JOIN categorias c ON c.id_categoria = p.id_categoria
         JOIN marcas m ON m.id_marca = p.id_marca
         ORDER BY p.activo DESC, p.nombre, p.id_producto'
    );
}

function buscarProducto(PDO $pdo, int $id): ?array
{
    return consultarUno(
        $pdo,
        'SELECT id_producto, codigo_barras, nombre, descripcion,
                id_categoria, id_marca, presentacion,
                precio_compra, precio_venta,
                stock, stock_minimo, activo
         FROM productos
         WHERE id_producto = ?',
        [$id]
    );
}

function categoriasProducto(PDO $pdo): array
{
    return consultarTodos(
        $pdo,
        'SELECT id_categoria, nombre
         FROM categorias
         ORDER BY nombre'
    );
}

function marcasProducto(PDO $pdo): array
{
    return consultarTodos(
        $pdo,
        'SELECT id_marca, nombre
         FROM marcas
         ORDER BY nombre'
    );
}

function crearProducto(PDO $pdo, array $datos): void
{
    ejecutar(
        $pdo,
        'INSERT INTO productos (
            codigo_barras, nombre, descripcion,
            id_categoria, id_marca, presentacion,
            precio_compra, precio_venta,
            stock, stock_minimo, activo
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0, ?, 1)',
        [
            $datos['codigo_barras'],
            $datos['nombre'],
            $datos['descripcion'],
            $datos['id_categoria'],
            $datos['id_marca'],
            $datos['presentacion'],
            $datos['precio_compra'],
            $datos['precio_venta'],
            $datos['stock_minimo'],
        ]
    );
}

function actualizarProducto(
    PDO $pdo,
    int $id,
    array $datos
): void {
    ejecutar(
        $pdo,
        'UPDATE productos
         SET codigo_barras = ?,
             nombre = ?,
             descripcion = ?,
             id_categoria = ?,
             id_marca = ?,
             presentacion = ?,
             precio_compra = ?,
             precio_venta = ?,
             stock_minimo = ?
         WHERE id_producto = ?',
        [
            $datos['codigo_barras'],
            $datos['nombre'],
            $datos['descripcion'],
            $datos['id_categoria'],
            $datos['id_marca'],
            $datos['presentacion'],
            $datos['precio_compra'],
            $datos['precio_venta'],
            $datos['stock_minimo'],
            $id,
        ]
    );
}

function cambiarEstadoProducto(
    PDO $pdo,
    int $id,
    bool $activo
): void {
    ejecutar(
        $pdo,
        'UPDATE productos SET activo = ? WHERE id_producto = ?',
        [$activo ? 1 : 0, $id]
    );
}