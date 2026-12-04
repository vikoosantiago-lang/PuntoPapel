<?php
declare(strict_types=1);

require_once __DIR__ . '/../../includes/helpers.php';
require_once __DIR__ . '/../../repositories/portal_repository.php';

$productos = [];
$error = '';

try {
    $productos = consultarCatalogoPublico();
} catch (Throwable $e) {
    error_log($e->getMessage());
    $error = 'El catálogo no está disponible en este momento.';
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Catálogo | PuntoPapel</title>

    <script src="https://cdn.tailwindcss.com"></script>
</head>

<body class="min-h-screen bg-[#F7FAFC] text-[#1A202C]">

<header class="bg-[#1A202C] text-white">
    <div class="mx-auto flex max-w-7xl flex-wrap items-center
                justify-between gap-4 px-6 py-5">

        <h1 class="text-2xl font-bold">PuntoPapel</h1>

        <a href="/" class="hover:underline">
            Acceso para empleados
        </a>
    </div>
</header>

<main class="mx-auto max-w-7xl px-6 py-8">

    <h2 class="mb-2 text-3xl font-bold">
        Catálogo de productos
    </h2>

    <p class="mb-8 text-[#1A202C]">
        Consulta nuestros productos y precios.
        Las existencias pueden cambiar.
    </p>

    <?php if ($error !== ''): ?>

        <p role="alert"
           class="rounded-lg bg-red-100 p-4 text-red-800">
            <?= e($error) ?>
        </p>

    <?php elseif (!$productos): ?>

        <p>No hay productos disponibles en el catálogo.</p>

    <?php else: ?>

        <div class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">

            <?php foreach ($productos as $producto): ?>

                <article class="rounded-xl border border-[#B2B2B2]
                                bg-white p-6 shadow-sm">

                    <p class="mb-2 text-sm text-[#1A202C]">
                        <?= e($producto['categoria']) ?>
                    </p>

                    <h3 class="mb-3 text-xl font-semibold">
                        <?= e($producto['nombre']) ?>
                    </h3>

                    <p class="text-[#1A202C]">
                        <?= e($producto['presentacion']) ?>
                    </p>

                    <p class="mt-1 text-sm text-[#1A202C]">
                        Marca: <?= e($producto['marca']) ?>
                    </p>

                    <p class="mt-5 text-2xl font-bold text-[#1A202C]">
                        <?= moneda((float)$producto['precio_venta']) ?>
                    </p>

                    <p class="mt-2 text-sm">
                        <?= (int)$producto['stock'] > 0
                            ? 'Disponible'
                            : 'Agotado' ?>
                    </p>

                </article>

            <?php endforeach; ?>

        </div>

    <?php endif; ?>

</main>

<footer class="mt-8 border-t border-[#B2B2B2] bg-white
               p-5 text-center text-sm text-[#1A202C]">
    PuntoPapel · Catálogo público
</footer>

</body>
</html>