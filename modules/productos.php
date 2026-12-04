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

$puedeModificar = in_array(
    $usuario['rol'],
    ['admin', 'almacenista'],
    true
);

$titulo = 'Productos';
$productos = [];
$categorias = [];
$marcas = [];
$error = '';
$mostrarFormulario = false;

$mensaje = $_SESSION['producto_mensaje'] ?? '';
unset($_SESSION['producto_mensaje']);

$formulario = [
    'id_producto' => 0,
    'codigo_barras' => '',
    'nombre' => '',
    'descripcion' => '',
    'id_categoria' => '',
    'id_marca' => '',
    'presentacion' => '',
    'precio_compra' => '',
    'precio_venta' => '',
    'stock_minimo' => '10',
];

function textoProducto(array $origen, string $campo): string
{
    return is_string($origen[$campo] ?? null)
        ? trim($origen[$campo])
        : '';
}

function enteroProducto(string $valor, int $minimo, int $maximo): int
{
    $numero = filter_var(
        $valor,
        FILTER_VALIDATE_INT,
        ['options' => [
            'min_range' => $minimo,
            'max_range' => $maximo,
        ]]
    );

    if ($numero === false) {
        throw new InvalidArgumentException(
            'Revisa los identificadores y el stock mínimo.'
        );
    }

    return $numero;
}

function centavosProducto(string $valor): int
{
    if (!preg_match('/^\d{1,8}(?:\.\d{1,2})?$/D', $valor)) {
        throw new InvalidArgumentException(
            'Los precios deben ser positivos y tener máximo dos decimales.'
        );
    }

    $partes = explode('.', $valor, 2);

    $centavos = (int)$partes[0] * 100
        + (int)str_pad($partes[1] ?? '', 2, '0');

    if ($centavos < 1) {
        throw new InvalidArgumentException(
            'Los precios deben ser mayores que cero.'
        );
    }

    return $centavos;
}

try {
    $pdo = conectarSegunRol($usuario['rol']);

    if ($puedeModificar) {
        $categorias = categoriasProducto($pdo);
        $marcas = marcasProducto($pdo);
    }

    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        requireRol($usuario, ['admin', 'almacenista']);
        verificarCsrf();

        $accion = textoProducto($_POST, 'accion');

        if ($accion === 'guardar') {
            $mostrarFormulario = true;

            foreach (array_keys($formulario) as $campo) {
                if ($campo !== 'id_producto') {
                    $formulario[$campo] = textoProducto($_POST, $campo);
                }
            }

            $id = enteroProducto(
                textoProducto($_POST, 'id'),
                0,
                PHP_INT_MAX
            );

            $formulario['id_producto'] = $id;

            foreach ([
                'codigo_barras' => 20,
                'nombre' => 120,
                'presentacion' => 50,
            ] as $campo => $maximo) {
                $longitud = preg_match_all(
                    '/./us',
                    $formulario[$campo]
                );

                if (
                    $longitud === false
                    || $longitud < 1
                    || $longitud > $maximo
                ) {
                    throw new InvalidArgumentException(
                        'Completa código, nombre y presentación '
                        . 'respetando sus longitudes.'
                    );
                }
            }

            $longitudDescripcion = preg_match_all(
                '/./us',
                $formulario['descripcion']
            );

            if (
                $longitudDescripcion === false
                || $longitudDescripcion > 2000
            ) {
                throw new InvalidArgumentException(
                    'La descripción admite máximo 2000 caracteres.'
                );
            }

            $formulario['id_categoria'] = enteroProducto(
                $formulario['id_categoria'],
                1,
                PHP_INT_MAX
            );

            $formulario['id_marca'] = enteroProducto(
                $formulario['id_marca'],
                1,
                PHP_INT_MAX
            );

            $formulario['stock_minimo'] = enteroProducto(
                $formulario['stock_minimo'],
                0,
                1000000
            );

            if (
                !in_array(
                    $formulario['id_categoria'],
                    array_map('intval', array_column(
                        $categorias,
                        'id_categoria'
                    )),
                    true
                )
                || !in_array(
                    $formulario['id_marca'],
                    array_map('intval', array_column(
                        $marcas,
                        'id_marca'
                    )),
                    true
                )
            ) {
                throw new InvalidArgumentException(
                    'Selecciona una categoría y una marca existentes.'
                );
            }

            $compra = centavosProducto(
                $formulario['precio_compra']
            );

            $venta = centavosProducto(
                $formulario['precio_venta']
            );

            if ($venta <= $compra) {
                throw new InvalidArgumentException(
                    'El precio de venta debe superar al de compra.'
                );
            }

            if ($id > 0) {
                if (!buscarProducto($pdo, $id)) {
                    throw new InvalidArgumentException(
                        'El producto ya no existe.'
                    );
                }

                actualizarProducto($pdo, $id, $formulario);
                $_SESSION['producto_mensaje'] =
                    'Producto actualizado correctamente.';
            } else {
                crearProducto($pdo, $formulario);
                $_SESSION['producto_mensaje'] =
                    'Producto creado correctamente con stock cero.';
            }

            redirigir('/productos.php');

        } elseif (in_array($accion, ['baja', 'activar'], true)) {
            $id = enteroProducto(
                textoProducto($_POST, 'id'),
                1,
                PHP_INT_MAX
            );

            if (!buscarProducto($pdo, $id)) {
                throw new InvalidArgumentException(
                    'El producto ya no existe.'
                );
            }

            cambiarEstadoProducto(
                $pdo,
                $id,
                $accion === 'activar'
            );

            $_SESSION['producto_mensaje'] =
                $accion === 'activar'
                    ? 'Producto reactivado correctamente.'
                    : 'Producto dado de baja. Se conserva su historial.';

            redirigir('/productos.php');

        } else {
            throw new InvalidArgumentException(
                'Acción no permitida.'
            );
        }

    } elseif ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $accion = textoProducto($_GET, 'accion');

        if (in_array($accion, ['nuevo', 'editar'], true)) {
            requireRol($usuario, ['admin', 'almacenista']);
            $mostrarFormulario = true;

            if ($accion === 'editar') {
                $id = enteroProducto(
                    textoProducto($_GET, 'id'),
                    1,
                    PHP_INT_MAX
                );

                $producto = buscarProducto($pdo, $id);

                if (!$producto) {
                    $mostrarFormulario = false;

                    throw new InvalidArgumentException(
                        'Producto no encontrado.'
                    );
                }

                $formulario = array_merge(
                    $formulario,
                    $producto
                );
            }
        }
    }

} catch (InvalidArgumentException $e) {
    $error = $e->getMessage();

} catch (PDOException $e) {
    error_log($e->getMessage());

    $error = (int)($e->errorInfo[1] ?? 0) === 1062
        ? 'Ese código de barras ya pertenece a otro producto.'
        : 'No se pudo completar la operación. Revisa la conexión y permisos.';

} catch (Throwable $e) {
    error_log($e->getMessage());
    $error = 'No se pudo completar la operación.';
}

// Consultar también después de una validación fallida.
if (isset($pdo)) {
    try {
        $productos = $puedeModificar
            ? listarProductosGestion($pdo)
            : listarProductos($pdo, $usuario['rol']);

    } catch (Throwable $e) {
        error_log($e->getMessage());
        $error = 'No se pudieron consultar los productos.';
    }
}

require __DIR__ . '/../includes/header.php';
?>

<div class="mb-6 flex flex-wrap items-center
            justify-between gap-4">

    <div>
        <h1 class="mb-2 text-3xl font-bold">
            Productos
        </h1>

        <p class="text-slate-600">
            <?= $puedeModificar
                ? 'Administración del catálogo de PuntoPapel.'
                : 'Catálogo de productos activos de PuntoPapel.' ?>
        </p>
    </div>

    <?php if ($puedeModificar): ?>
        <a href="/productos.php?accion=nuevo"
           class="rounded-lg bg-[#1A202C] px-5 py-3
                  font-medium text-white hover:bg-[#2D3748]">
            Nuevo producto
        </a>
    <?php endif; ?>
</div>

<?php if (is_string($mensaje) && $mensaje !== ''): ?>
    <p role="status"
       class="mb-5 rounded-lg bg-green-100 p-4 text-green-800">
        <?= e($mensaje) ?>
    </p>
<?php endif; ?>

<?php if ($error !== ''): ?>
    <p role="alert"
       class="mb-5 rounded-lg bg-red-100 p-4 text-red-800">
        <?= e($error) ?>
    </p>
<?php endif; ?>

<?php if ($puedeModificar && $mostrarFormulario): ?>
    <?php require __DIR__ . '/../includes/forms/producto_form.php'; ?>
<?php endif; ?>

<?php if (!$productos): ?>

    <p>No hay productos para mostrar.</p>

<?php else: ?>

    <div class="overflow-x-auto rounded-xl border
                border-[#B2B2B2] bg-white shadow-sm">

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

                    <?php if ($puedeModificar): ?>
                        <th class="p-4">Estado</th>
                        <th class="p-4">Acciones</th>
                    <?php endif; ?>
                </tr>
            </thead>

            <tbody>
                <?php foreach ($productos as $producto): ?>
                    <tr class="border-t hover:bg-[#F7FAFC]">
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

                        <?php if ($puedeModificar): ?>
                            <td class="p-4">
                                <?= (int)$producto['activo']
                                    ? 'Activo'
                                    : 'Inactivo' ?>
                            </td>

                            <td class="p-4">
                                <div class="flex flex-wrap gap-2">
                                    <a href="/productos.php?accion=editar&amp;id=<?= (int)$producto['id_producto'] ?>"
                                       class="rounded-lg border
                                              border-[#B2B2B2] px-3 py-2">
                                        Editar
                                    </a>

                                    <form method="post"
                                          action="/productos.php"
                                          onsubmit="return confirm('¿Confirmas cambiar el estado de este producto?');">

                                        <input type="hidden" name="csrf"
                                               value="<?= e(csrfToken()) ?>">

                                        <input type="hidden" name="id"
                                               value="<?= (int)$producto['id_producto'] ?>">

                                        <input type="hidden" name="accion"
                                               value="<?= (int)$producto['activo']
                                                   ? 'baja'
                                                   : 'activar' ?>">

                                        <button type="submit"
                                                class="rounded-lg bg-[#1A202C]
                                                       px-3 py-2 text-white
                                                       hover:bg-[#2D3748]">
                                            <?= (int)$producto['activo']
                                                ? 'Dar de baja'
                                                : 'Reactivar' ?>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        <?php endif; ?>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>

<?php endif; ?>

<?php require __DIR__ . '/../includes/footer.php'; ?>