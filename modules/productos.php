<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../includes/helpers.php';
require_once __DIR__ . '/../repositories/productos_repository.php';

$usuario = requireLogin();

requireRol(
    $usuario,
    ['admin', 'almacenista', 'cajero', 'auditor']
);

$titulo = 'Productos';
$productos = [];
$error = '';

try {
    $pdo = conectarSegunRol($usuario['rol']);

    $productos = listarProductos($pdo, $usuario['rol']);
} catch (Throwable $e) {
    error_log($e->getMessage());
    $error = 'No se pudieron consultar los productos.';
}

require __DIR__ . '/../includes/header.php';
?>

<h1 class="mb-2 text-3xl font-bold">Productos</h1>

<p class="mb-6 text-slate-600">
    Catálogo de productos activos de PuntoPapel.
</p>

<?php if ($error !== ''): ?>

    <p role="alert" class="rounded-lg bg-red-100 p-4 text-red-800">
        <?= e($error) ?>
    </p>

<?php elseif (!$productos): ?>

    <p>No hay productos activos registrados.</p>

<?php else: ?>

    <div class="overflow-x-auto rounded-xl border bg-white shadow-sm">
        <table class="w-full text-left text-sm">
            <thead class="bg-slate-200">
                <tr>
                    <th class="p-4">ID</th>
                    <th class="p-4">Producto</th>
                    <th class="p-4">Presentación</th>
                    <th class="p-4">Categoría</th>
                    <th class="p-4">Marca</th>
                    <th class="p-4 text-right">Precio</th>
                    <th class="p-4 text-right">Stock</th>
                </tr>
            </thead>

            <tbody>
                <?php foreach ($productos as $producto): ?>
                    <tr class="border-t hover:bg-slate-50">
                        <td class="p-4">
                            <?= (int)$producto['id_producto'] ?>
                        </td>

                        <td class="p-4 font-medium">
                            <?= e($producto['nombre']) ?>
                        </td>

                        <td class="p-4">
                            <?= e($producto['presentacion']) ?>
                        </td>

                        <td class="p-4">
                            <?= e($producto['categoria']) ?>
                        </td>

                        <td class="p-4">
                            <?= e($producto['marca']) ?>
                        </td>

                        <td class="p-4 text-right">
                            <?= moneda((float)$producto['precio_venta']) ?>
                        </td>

                        <td class="p-4 text-right">
                            <?= (int)$producto['stock'] ?>
                        </td>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>

<?php endif; ?>

<?php require __DIR__ . '/../includes/footer.php'; ?>