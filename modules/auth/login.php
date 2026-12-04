<?php
declare(strict_types=1);

require_once __DIR__ . '/../../includes/auth.php';
require_once __DIR__ . '/../../includes/helpers.php';
require_once __DIR__ . '/../../repositories/auth_repository.php';

if (isset($_SESSION['usuario'])) {
    redirigir('/panel.php');
}

$error = '';
$username = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verificarCsrf();

    $username = is_string($_POST['username'] ?? null)
        ? trim($_POST['username'])
        : '';

    $password = is_string($_POST['password'] ?? null)
        ? $_POST['password']
        : '';

    if ($username === '' || $password === '') {
        $error = 'Escribe tu usuario y contraseña.';
    } else {
        try {
            $pdo = conectarParaLogin();

            $empleado = buscarEmpleadoParaLogin($pdo, $username);

            if (
                !$empleado
                || !(int)$empleado['activo']
                || !(int)$empleado['rol_activo']
                || !password_verify(
                    $password,
                    $empleado['password_hash']
                )
                || !in_array(
                    $empleado['rol'],
                    ['admin', 'almacenista', 'cajero', 'auditor'],
                    true
                )
            ) {
                $error = 'Usuario o contraseña incorrectos.';
            } else {
                // Comprueba la conexión técnica del perfil.
                $conexionPerfil = conectarSegunRol($empleado['rol']);

                actualizarUltimoLogin(
                    $pdo,
                    (int)$empleado['id_usuario']
                );

                // Elimina datos de cualquier sesión anterior.
                $_SESSION = [];

                session_regenerate_id(true);

                $_SESSION['usuario'] = [
                    'id' => (int)$empleado['id_usuario'],
                    'username' => $empleado['username'],
                    'rol' => $empleado['rol'],
                ];

                redirigir('/panel.php');
            }
        } catch (Throwable $e) {
            error_log($e->getMessage());

            $error = 'No se pudo iniciar sesión. '
                   . 'Revisa que MySQL esté encendido.';
        }
    }
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Iniciar sesión | PuntoPapel</title>

    <script src="https://cdn.tailwindcss.com"></script>
</head>

<body class="flex min-h-screen items-center justify-center
             bg-[#F7FAFC] px-4 py-8 text-[#1A202C]">

    <main class="w-full max-w-md rounded-2xl border
                 border-[#B2B2B2] bg-white p-8 shadow-sm">

        <h1 class="text-center text-3xl font-bold text-[#1A202C]">
            PuntoPapel
        </h1>

        <p class="mb-8 mt-2 text-center text-[#1A202C]">
            Acceso para empleados
        </p>

        <?php if ($error !== ''): ?>

            <p role="alert"
               class="mb-5 rounded-lg bg-red-100 p-4 text-red-800">
                <?= e($error) ?>
            </p>

        <?php endif; ?>

        <form method="post" action="/" class="space-y-5">

            <input type="hidden" name="csrf"
                   value="<?= e(csrfToken()) ?>">

            <div>
                <label for="username"
                       class="mb-2 block font-medium">
                    Usuario
                </label>

                <input id="username"
                       name="username"
                       type="text"
                       value="<?= e($username) ?>"
                       autocomplete="username"
                       maxlength="50"
                       class="w-full rounded-lg border
                              border-[#B2B2B2] p-3
                              focus:border-[#1A202C]
                              focus:outline-none
                              focus:ring-2 focus:ring-[#A0AEC0]"
                       required>
            </div>

            <div>
                <label for="password"
                       class="mb-2 block font-medium">
                    Contraseña
                </label>

                <input id="password"
                       name="password"
                       type="password"
                       autocomplete="current-password"
                       class="w-full rounded-lg border
                              border-[#B2B2B2] p-3
                              focus:border-[#1A202C]
                              focus:outline-none
                              focus:ring-2 focus:ring-[#A0AEC0]"
                       required>
            </div>

            <button type="submit"
                    class="w-full rounded-lg bg-[#1A202C]
                           px-5 py-3 font-medium text-white
                           hover:bg-[#1A202C]/90">
                Iniciar sesión
            </button>

        </form>

        <div class="mt-6 text-center">
            <a href="/catalogo.php"
               class="font-medium text-[#1A202C] hover:underline">
                Consultar catálogo  para clientes 
            </a>
        </div>

        <p class="mt-6 text-center text-sm text-[#1A202C]">
            Sistema de papelería
        </p>

    </main>

</body>
</html>