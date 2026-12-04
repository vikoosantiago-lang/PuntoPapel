<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../includes/helpers.php';
require_once __DIR__ . '/../repositories/reportes_repository.php';

$usuario = requireLogin();
requireRol($usuario, ['admin', 'cajero']);

$titulo = 'Reportes';
$disponibles = reportesDisponibles($usuario['rol']);

function leerFiltro(string $nombre, string $valorInicial): string
{
    $valor = $_GET[$nombre] ?? $valorInicial;

    return is_string($valor) ? $valor : '';
}

function fechaValida(string $valor): bool
{
    $fecha = DateTimeImmutable::createFromFormat('!Y-m-d', $valor);

    return $fecha !== false
        && $fecha->format('Y-m-d') === $valor;
}

$reporte = leerFiltro('reporte', 'resumen');
$desde = leerFiltro('desde', '2025-01-01');
$hasta = leerFiltro('hasta', '2026-12-31');
$limiteTexto = leerFiltro('limite', '5');

$filas = [];
$error = '';

$limite = filter_var(
    $limiteTexto,
    FILTER_VALIDATE_INT,
    ['options' => ['min_range' => 1, 'max_range' => 100]]
);

if (!isset($disponibles[$reporte])) {
    http_response_code(403);
    $error = 'No tienes permiso para consultar ese reporte.';
} elseif (
    !fechaValida($desde)
    || !fechaValida($hasta)
    || $desde > $hasta
    || $hasta >= '9999-12-31'
) {
    $error = 'Selecciona un rango de fechas válido.';
} elseif ($limite === false) {
    $error = 'El límite debe ser un entero entre 1 y 100.';
} else {
    try {
        $pdo = conectarSegunRol($usuario['rol']);

        $filas = obtenerReporte(
            $pdo,
            $usuario['rol'],
            $reporte,
            $desde,
            $hasta,
            $limite
        );
    } catch (Throwable $e) {
        error_log($e->getMessage());
        $error = 'No se pudo consultar el reporte.';
    }
}

require __DIR__ . '/../includes/header.php';
?>

<h1 class="mb-2 text-3xl font-bold">Reportes</h1>

<p class="mb-6 text-slate-600">
    Consulta los procedimientos almacenados de PuntoPapel.
</p>

<form method="get"
      action="/reportes.php"
      class="mb-6 grid gap-4 rounded-xl border bg-white p-6
             shadow-sm md:grid-cols-2 lg:grid-cols-4">

    <div>
        <label for="reporte" class="mb-2 block font-medium">
            Reporte
        </label>

        <select id="reporte" name="reporte"
                class="w-full rounded-lg border p-2">
            <?php foreach ($disponibles as $clave => $nombre): ?>
                <option value="<?= e($clave) ?>"
                    <?= $reporte === $clave ? 'selected' : '' ?>>
                    <?= e($nombre) ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>

    <div>
        <label for="desde" class="mb-2 block font-medium">
            Desde
        </label>

        <input id="desde" name="desde" type="date"
               value="<?= e($desde) ?>"
               class="w-full rounded-lg border p-2" required>
    </div>

    <div>
        <label for="hasta" class="mb-2 block font-medium">
            Hasta
        </label>

        <input id="hasta" name="hasta" type="date"
               value="<?= e($hasta) ?>"
               class="w-full rounded-lg border p-2" required>
    </div>

    <div>
        <label for="limite" class="mb-2 block font-medium">
            Límite para Top
        </label>

        <input id="limite" name="limite" type="number"
               min="1" max="100"
               value="<?= e($limiteTexto) ?>"
               class="w-full rounded-lg border p-2" required>
    </div>

    <div class="md:col-span-2 lg:col-span-4">
        <button type="submit"
        class="rounded-lg bg-[#1A202C] px-5 py-3
               font-medium text-white transition-colors
               hover:bg-[#2D3748]">
    Consultar
</button>
    </div>
</form>

<p class="mb-6 text-sm text-slate-600">
    Las fechas se aplican a ventas por periodo, categoría
    y empleado. El límite se aplica a los dos reportes Top.
    El resumen y la comparativa usan la fecha del servidor.
    Los demás reportes consultan el estado o historial
    correspondiente sin filtrar por estas fechas.
</p>

<?php if ($error !== ''): ?>

    <p role="alert" class="rounded-lg bg-red-100 p-4 text-red-800">
        <?= e($error) ?>
    </p>

<?php else: ?>

    <h2 class="mb-4 text-xl font-semibold">
        <?= e($disponibles[$reporte]) ?>
    </h2>

    <?php if (!$filas): ?>

        <p class="rounded-lg border bg-white p-4">
            No hay resultados para esta consulta.
        </p>

    <?php else: ?>

        <div class="overflow-x-auto rounded-xl border
                    bg-white shadow-sm">
            <table class="w-full text-left text-sm">
                <thead class="bg-slate-200">
                    <tr>
                        <?php foreach (array_keys($filas[0]) as $columna): ?>
                            <th class="whitespace-nowrap p-4">
                                <?= e(ucfirst(str_replace('_', ' ', $columna))) ?>
                            </th>
                        <?php endforeach; ?>
                    </tr>
                </thead>

                <tbody>
                    <?php foreach ($filas as $fila): ?>
                        <tr class="border-t hover:bg-slate-50">
                            <?php foreach ($fila as $valor): ?>
                                <td class="whitespace-nowrap p-4">
                                    <?= $valor === null
                                        ? '—'
                                        : e((string)$valor) ?>
                                </td>
                            <?php endforeach; ?>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>

    <?php endif; ?>

<?php endif; ?>

<?php require __DIR__ . '/../includes/footer.php'; ?>