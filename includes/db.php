<?php
declare(strict_types=1);

require_once __DIR__ . '/../config/database.php';

/**
 * Consulta varias filas usando parámetros preparados.
 */
function consultarTodos(
    PDO $pdo,
    string $sql,
    array $parametros = []
): array {
    $consulta = $pdo->prepare($sql);

    try {
        $consulta->execute($parametros);

        return $consulta->fetchAll(PDO::FETCH_ASSOC);
    } finally {
        $consulta->closeCursor();
    }
}

/**
 * Consulta una sola fila.
 * Devuelve null cuando no encuentra resultados.
 */
function consultarUno(
    PDO $pdo,
    string $sql,
    array $parametros = []
): ?array {
    $consulta = $pdo->prepare($sql);

    try {
        $consulta->execute($parametros);

        $fila = $consulta->fetch(PDO::FETCH_ASSOC);

        return $fila === false ? null : $fila;
    } finally {
        $consulta->closeCursor();
    }
}

/**
 * Ejecuta una sentencia de escritura.
 * Devuelve la cantidad de filas afectadas.
 */
function ejecutar(
    PDO $pdo,
    string $sql,
    array $parametros = []
): int {
    $consulta = $pdo->prepare($sql);

    try {
        $consulta->execute($parametros);

        return $consulta->rowCount();
    } finally {
        $consulta->closeCursor();
    }
}