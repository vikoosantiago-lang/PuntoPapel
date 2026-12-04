<?php
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(403);
    exit('Solo se permite ejecutar desde la terminal.');
}

fwrite(STDOUT, "Escribe una contraseña de prueba (será visible): ");
$entrada = fgets(STDIN);

if ($entrada === false || trim($entrada) === '') {
    fwrite(STDERR, "La contraseña no puede estar vacía.\n");
    exit(1);
}

$password = rtrim($entrada, "\r\n");
$hash = password_hash($password, PASSWORD_DEFAULT);

fwrite(STDOUT, "Hash generado:\n" . $hash . PHP_EOL);