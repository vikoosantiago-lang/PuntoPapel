<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../includes/helpers.php';
require_once __DIR__ . '/../repositories/ventas_repository.php';

$usuario = requireLogin();
requireRol($usuario, ['admin', 'cajero']);

$titulo = 'Historial de ventas';
$ventas = [];
$error = '';

try {
    $pdo = conectarSegunRol($usuario['rol']);
    $ventas = listarVentas($pdo);
} catch (Throwable $e) {
    error_log($e->getMessage());
    $error = 'No se pudieron consultar las ventas.';
}

require __DIR__ . '/../includes/header.php';
?>

<h1 class="mb-2 text-3xl font-bold">
    Historial de ventas
</h1>

<p class="mb-6 text-slate-600">
    Las 100 ventas más recientes, incluidas las pendientes
    y canceladas.
</p>

<?php if ($error !== ''): ?>

    <p role="alert" class="rounded-lg bg-red-100 p-4 text-red-800">
        <?= e($error) ?>
    </p>

<?php elseif (!$ventas): ?>

    <p>No hay ventas registradas.</p>

<?php else: ?>

    <div class="overflow-x-auto rounded-xl border bg-white shadow-sm">
        <table class="w-full text-left text-sm">
            <thead class="bg-slate-200">
                <tr>
                    <th class="p-4">Folio</th>
                    <th class="p-4">Fecha</th>
                    <th class="p-4">Cliente</th>
                    <th class="p-4">Canal</th>
                    <th class="p-4 text-right">Total</th>
                    <th class="p-4">Estado</th>
                </tr>
            </thead>

            <tbody>
                <?php foreach ($ventas as $venta): ?>
                    <tr class="border-t hover:bg-slate-50">
                        <td class="whitespace-nowrap p-4 font-medium">
                            <?= e($venta['folio']) ?>
                        </td>

                        <td class="whitespace-nowrap p-4">
                            <?= e($venta['fecha_venta']) ?>
                        </td>

                        <td class="p-4">
                            <?= e($venta['cliente']) ?>
                        </td>

                        <td class="p-4">
                            <?= e($venta['canal']) ?>
                        </td>

                        <td class="whitespace-nowrap p-4 text-right">
                            <?= moneda((float)$venta['total']) ?>
                        </td>

                        <td class="p-4">
                            <?= e($venta['estado']) ?>
                        </td>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>

<?php endif; ?>

<?php require __DIR__ . '/../includes/footer.php'; ?>