<?php
declare(strict_types=1);

require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/helpers.php';

$usuario = requireLogin();
$titulo = $titulo ?? 'PuntoPapel';

$rutaActual = parse_url(
    $_SERVER['REQUEST_URI'],
    PHP_URL_PATH
);

$enlaces = [
    ['/panel.php', 'Inicio'],
    ['/productos.php', 'Productos'],
];

if (in_array($usuario['rol'], ['admin', 'cajero'], true)) {
    $enlaces[] = ['/ventas.php', 'Ventas'];
    $enlaces[] = ['/ventas_nueva.php', 'Nueva venta'];
    $enlaces[] = ['/reportes.php', 'Reportes'];
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1">

    <title><?= e($titulo) ?> | PuntoPapel</title>

    <link rel="stylesheet" href="/assets/css/styles.css">
</head>

<body class="min-h-screen bg-[#F7FAFC] text-[#1A202C]">

<header class="bg-[#1A202C] text-white">
    <div class="mx-auto flex max-w-7xl flex-wrap
                items-center justify-between gap-5 px-6 py-5">

        <a href="/panel.php"
           class="flex items-center gap-3">

            <span class="flex h-12 w-12 shrink-0
                         items-center justify-center rounded-xl
                         bg-[#F7FAFC] text-lg font-bold
                         text-[#1A202C]">
                PP
            </span>

            <div>
                <span class="block text-2xl font-bold tracking-tight">
                    PuntoPapel
                </span>

                <span class="block text-xs text-[#A0AEC0]">
                    Sistema de papelería
                </span>
            </div>
        </a>

        <div class="flex max-w-full items-center gap-3 rounded-xl
                    border border-[#A0AEC0]/40 px-4 py-2">

            <span class="flex h-10 w-10 shrink-0
                         items-center justify-center rounded-full
                         bg-[#A0AEC0] font-bold text-[#1A202C]">
                <?= e(strtoupper(substr($usuario['username'], 0, 1))) ?>
            </span>

            <div class="min-w-0">
                <p class="break-all text-sm font-semibold">
                    <?= e($usuario['username']) ?>
                </p>

                <p class="text-xs capitalize text-[#A0AEC0]">
                    <?= e($usuario['rol']) ?>
                </p>
            </div>
        </div>
    </div>
</header>

<nav aria-label="Navegación principal"
     class="border-b border-[#B2B2B2] bg-white shadow-sm">

    <div class="mx-auto flex max-w-7xl flex-wrap
                items-center justify-between gap-3 px-6 py-3">

        <div class="flex flex-wrap gap-2">

            <?php foreach ($enlaces as [$ruta, $etiqueta]): ?>
                <?php $activo = $rutaActual === $ruta; ?>

                <a href="<?= e($ruta) ?>"
                   <?= $activo ? 'aria-current="page"' : '' ?>
                   class="rounded-lg px-4 py-2 text-sm
                          font-medium transition-colors
                          focus-visible:outline
                          focus-visible:outline-2
                          focus-visible:outline-offset-2
                          focus-visible:outline-[#1A202C]
                          <?= $activo
                              ? 'bg-[#1A202C] text-white'
                              : 'text-[#1A202C] hover:bg-[#F7FAFC]' ?>">
                    <?= e($etiqueta) ?>
                </a>

            <?php endforeach; ?>

        </div>

        <form method="post" action="/salir.php">

            <input type="hidden"
                   name="csrf"
                   value="<?= e(csrfToken()) ?>">

            <button type="submit"
                    class="rounded-lg border border-[#B2B2B2]
                           px-4 py-2 text-sm font-medium
                           text-[#1A202C] transition-colors
                           hover:bg-[#F7FAFC]
                           focus-visible:outline
                           focus-visible:outline-2
                           focus-visible:outline-offset-2
                           focus-visible:outline-[#1A202C]">
                Cerrar sesión
            </button>

        </form>
    </div>
</nav>

<main class="mx-auto max-w-7xl px-6 py-8">