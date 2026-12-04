<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../includes/helpers.php';

$usuario = requireLogin();
$titulo = 'Panel de inicio';

require __DIR__ . '/../includes/header.php';
?>

<h1 class="mb-2 text-3xl font-bold">
    Panel de inicio
</h1>

<p class="mb-8 text-slate-600">
    Bienvenido, <?= e($usuario['username']) ?>.
    Selecciona una sección para continuar.
</p>

<div class="grid gap-6 md:grid-cols-2">

    <section class="rounded-xl border bg-white p-6 shadow-sm">
        <h2 class="mb-3 text-xl font-semibold">
            Productos
        </h2>

        <p class="mb-5 text-slate-600">
            Consulta los productos, sus precios y existencias.
        </p>

        <a href="/productos.php"
           class="inline-block rounded-lg bg-[#1A202C]
                  px-5 py-2 text-white transition-colors
                  hover:bg-[#2D3748]">
            Consultar productos
        </a>
    </section>

    <?php if (in_array(
        $usuario['rol'],
        ['admin', 'cajero'],
        true
    )): ?>

        <section class="rounded-xl border bg-white p-6 shadow-sm">
            <h2 class="mb-3 text-xl font-semibold">
                Reportes
            </h2>

            <p class="mb-5 text-slate-600">
                Revisa las ventas mediante los procedimientos
                almacenados de PuntoPapel.
            </p>

            <a href="/reportes.php"
               class="inline-block rounded-lg bg-[#1A202C]
                      px-5 py-2 text-white transition-colors
                      hover:bg-[#2D3748]">
                Consultar reportes
            </a>
        </section>

    <?php endif; ?>

</div>

<?php require __DIR__ . '/../includes/footer.php'; ?>