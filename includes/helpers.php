<?php
declare(strict_types=1);

/**
 * Escapa texto para mostrarlo de forma segura en HTML.
 */
function e(?string $texto): string
{
    return htmlspecialchars(
        $texto ?? '',
        ENT_QUOTES | ENT_SUBSTITUTE,
        'UTF-8'
    );
}

/**
 * Presenta un importe con dos decimales.
 */
function moneda(float $importe): string
{
    return '$' . number_format($importe, 2, '.', ',');
}

/**
 * Redirige unicamente a rutas internas de la aplicacion.
 */
function redirigir(string $ruta): void
{
    if (
        !str_starts_with($ruta, '/')
        || str_starts_with($ruta, '//')
        || str_contains($ruta, '\\')
        || preg_match('/[\x00-\x20\x7F]/', $ruta)
    ) {
        throw new InvalidArgumentException('Ruta interna inválida.');
    }

    header('Location: ' . $ruta);
    exit;
}