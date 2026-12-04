<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/db.php';

/**
 * Busca los datos necesarios para autenticar al empleado.
 * Este resultado se usa en el servidor, no se imprime en HTML.
 */
function buscarEmpleadoParaLogin(
    PDO $pdo,
    string $username
): ?array {
    return consultarUno(
        $pdo,
        'SELECT
            u.id_usuario,
            u.username,
            u.password_hash,
            u.activo,
            r.nombre AS rol,
            r.activo AS rol_activo
         FROM usuarios u
         JOIN roles r ON r.id_rol = u.id_rol
         WHERE u.username = ?
         LIMIT 1',
        [$username]
    );
}

/**
 * Registra la fecha del último acceso.
 */
function actualizarUltimoLogin(
    PDO $pdo,
    int $idUsuario
): void {
    ejecutar(
        $pdo,
        'UPDATE usuarios
         SET ultimo_login = CURRENT_TIMESTAMP
         WHERE id_usuario = ?',
        [$idUsuario]
    );
}