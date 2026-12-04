<?php
declare(strict_types=1);

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

/**
 * Exige una sesión de empleado.
 */
function requireLogin(): array
{
    $usuario = $_SESSION['usuario'] ?? null;

    if (!is_array($usuario)
        || !isset(
            $usuario['id'],
            $usuario['username'],
            $usuario['rol']
        )
    ) {
        header('Location: /');
        exit;
    }

    return $usuario;
}

/**
 * Permite entrar únicamente a los roles indicados.
 */
function requireRol(array $usuario, array $rolesPermitidos): void
{
    if (!in_array($usuario['rol'], $rolesPermitidos, true)) {
        http_response_code(403);
        exit('No tienes permiso para acceder a esta sección.');
    }
}

/**
 * Genera un token para proteger los formularios.
 */
function csrfToken(): string
{
    if (empty($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
    }

    return $_SESSION['csrf'];
}

/**
 * Comprueba el token antes de procesar un formulario.
 */
function verificarCsrf(): void
{
    $recibido = $_POST['csrf'] ?? '';
    $guardado = $_SESSION['csrf'] ?? '';

    if (!is_string($recibido)
        || !is_string($guardado)
        || $guardado === ''
        || !hash_equals($guardado, $recibido)
    ) {
        http_response_code(403);
        exit('Solicitud inválida. Recarga la página e inténtalo otra vez.');
    }
}