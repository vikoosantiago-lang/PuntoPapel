<?php
declare(strict_types=1);
function conexionCuenta(string $cuenta): PDO {
    $secrets = require __DIR__ . '/secrets.local.php';
    if (!isset($secrets[$cuenta])) { throw new RuntimeException('Cuenta no configurada'); }
    return new PDO('mysql:host=localhost;port=3306;dbname=puntopapel;charset=utf8mb4',
        'pp3_'.$cuenta, $secrets[$cuenta], [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC,PDO::ATTR_EMULATE_PREPARES=>false]);
}
function conectarSegunRol(string $rol): PDO {
    $map=['admin'=>'admin','almacenista'=>'almacenista','cajero'=>'cajero',
          'auditor'=>'auditor','portal'=>'portal'];
    if (!isset($map[$rol])) { throw new RuntimeException('Rol no permitido'); }
    return conexionCuenta($map[$rol]);
}
function conectarParaLogin(): PDO { return conexionCuenta('login'); }
