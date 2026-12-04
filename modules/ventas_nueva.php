<?php
declare(strict_types=1);

require_once __DIR__
    . '/../repositories/ventas_transaccion_repository.php';
require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../includes/helpers.php';
require_once __DIR__ . '/../repositories/productos_repository.php';
require_once __DIR__ . '/../repositories/ventas_repository.php';

$usuario = requireLogin();
requireRol($usuario, ['admin', 'cajero']);

$titulo = 'Nueva venta';
$productos = [];
$error = '';
$mensaje = $_SESSION['venta_mensaje'] ?? '';
unset($_SESSION['venta_mensaje']);

$productoSeleccionado = '';
$cantidadTexto = '1';
$metodo = 'efectivo';
$folioVenta = '';

$_SESSION['folios_venta'] ??= [];

function datoVenta(string $campo, string $valorInicial = ''): string
{
    $valor = $_POST[$campo] ?? $valorInicial;

    return is_string($valor) ? $valor : '';
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verificarCsrf();

    $folioVenta = datoVenta('folio');
    $productoSeleccionado = datoVenta('id_producto');
    $cantidadTexto = datoVenta('cantidad', '1');
    $metodo = datoVenta('metodo', 'efectivo');

    if (!isset($_SESSION['folios_venta'][$folioVenta])) {
        http_response_code(400);
        exit('Formulario vencido. Abre Nueva venta otra vez.');
    }
} else {
    $folioVenta = 'PV-' . bin2hex(random_bytes(8));
    $_SESSION['folios_venta'][$folioVenta] = true;

    // Conserva únicamente los últimos 20 formularios abiertos.
    if (count($_SESSION['folios_venta']) > 20) {
        array_shift($_SESSION['folios_venta']);
    }
}

try {
    $pdo = conectarSegunRol($usuario['rol']);
    $productos = listarProductos($pdo, $usuario['rol']);

    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $idProducto = filter_var(
            $productoSeleccionado,
            FILTER_VALIDATE_INT,
            ['options' => ['min_range' => 1]]
        );

        $cantidad = filter_var(
            $cantidadTexto,
            FILTER_VALIDATE_INT,
            ['options' => ['min_range' => 1, 'max_range' => 10000]]
        );

        if ($idProducto === false || $cantidad === false) {
            throw new InvalidArgumentException(
                'Selecciona un producto y una cantidad válida.'
            );
        }

        if (!in_array(
            $metodo,
            ['efectivo', 'tarjeta', 'transferencia'],
            true
        )) {
            throw new InvalidArgumentException(
                'Selecciona un método de pago válido.'
            );
        }

        $productoElegido = null;

        foreach ($productos as $producto) {
            if ((int)$producto['id_producto'] === $idProducto) {
                $productoElegido = $producto;
                break;
            }
        }

        if ($productoElegido === null) {
            throw new InvalidArgumentException(
                'El producto seleccionado no está disponible.'
            );
        }

        // Recupera una venta ya guardada con este mismo formulario.
        $existente = consultarUno(
            $pdo,
            'SELECT id_venta
             FROM ventas
             WHERE folio = ? AND id_usuario = ?',
            [$folioVenta, (int)$usuario['id']]
        );

        if ($existente !== null) {
            $idVenta = (int)$existente['id_venta'];
        } else {
            if ($cantidad > (int)$productoElegido['stock']) {
                throw new InvalidArgumentException(
                    'La cantidad supera las existencias disponibles.'
                );
            }

            $idVenta = registrarVentaLocalConTransaccion(
                $pdo,
                $folioVenta,
                (int)$usuario['id'],
                $idProducto,
                $cantidad,
                $metodo
            );
        }

        unset($_SESSION['folios_venta'][$folioVenta]);

        $_SESSION['venta_mensaje'] =
            'Venta registrada correctamente. ID: '
            . $idVenta . '. Folio: ' . $folioVenta;

        redirigir('/ventas_nueva.php');
    }
} catch (InvalidArgumentException $e) {
    $error = $e->getMessage();
} catch (Throwable $e) {
    error_log($e->getMessage());

    $error = 'No se pudo confirmar la venta. '
           . 'Revisa el historial antes de intentar con otro formulario.';
}

require __DIR__ . '/../includes/header.php';
?>

<h1 class="mb-2 text-3xl font-bold">Nueva venta</h1>

<p class="mb-6 text-slate-600">
    Registra una venta local de un producto al público general.
</p>

<?php if ($mensaje !== ''): ?>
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

<?php if ($productos): ?>
    <?php require __DIR__ . '/../includes/forms/venta_form.php'; ?>
<?php else: ?>
    <p>No hay productos disponibles para cargar el formulario.</p>
<?php endif; ?>

<?php require __DIR__ . '/../includes/footer.php'; ?>

