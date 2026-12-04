<?php
declare(strict_types=1);

require_once __DIR__ . '/../includes/db.php';

/**
 * Reportes permitidos para cada perfil.
 */
function reportesDisponibles(string $rol): array
{
    $reportes = [
        'resumen' => 'Resumen del sistema',
        'periodo' => 'Ventas por periodo',
        'top_productos' => 'Productos más vendidos',
        'stock_bajo' => 'Productos con stock bajo',
        'categorias' => 'Ventas por categoría',
        'top_clientes' => 'Clientes con mayor gasto',
        'empleados' => 'Ventas por empleado',
        'sin_venta' => 'Productos sin ventas',
        'sin_compras' => 'Clientes sin compras',
        'comparativa' => 'Comparativa mensual',
    ];

    if ($rol === 'admin') {
        return $reportes;
    }

    if ($rol === 'cajero') {
        return [
            'resumen' => $reportes['resumen'],
            'periodo' => $reportes['periodo'],
        ];
    }

    return [];
}

/**
 * Ejecuta solamente procedimientos incluidos en la lista.
 */
function obtenerReporte(
    PDO $pdo,
    string $rol,
    string $reporte,
    string $desde,
    string $hasta,
    int $limite
): array {
    $permitidos = reportesDisponibles($rol);

    if (!isset($permitidos[$reporte])) {
        throw new InvalidArgumentException('Reporte no permitido.');
    }

    if ($reporte === 'resumen') {
        $consulta = $pdo->prepare(
            'CALL sp_reporte_resumen_dashboard(
                @p5_vh, @p5_ih, @p5_vm, @p5_im,
                @p5_clientes, @p5_stock, @p5_ticket
            )'
        );

        try {
            $consulta->execute();
        } finally {
            $consulta->closeCursor();
        }

        return consultarTodos(
            $pdo,
            'SELECT
                @p5_vh AS ventas_hoy,
                @p5_ih AS ingreso_hoy,
                @p5_vm AS ventas_mes,
                @p5_im AS ingreso_mes,
                @p5_clientes AS clientes_activos,
                @p5_stock AS productos_stock_bajo,
                @p5_ticket AS ticket_promedio_mes'
        );
    }

    // Las sentencias son fijas: no se recibe SQL del navegador.
    $consultas = [
        'periodo' => [
            'CALL sp_reporte_ventas_periodo(?, ?)',
            [$desde, $hasta],
        ],
        'top_productos' => [
            'CALL sp_reporte_top_productos(?)',
            [$limite],
        ],
        'stock_bajo' => [
            'CALL sp_reporte_stock_bajo()',
            [],
        ],
        'categorias' => [
            'CALL sp_reporte_ventas_categoria(?, ?)',
            [$desde, $hasta],
        ],
        'top_clientes' => [
            'CALL sp_reporte_clientes_top(?)',
            [$limite],
        ],
        'empleados' => [
            'CALL sp_reporte_ventas_usuario(?, ?)',
            [$desde, $hasta],
        ],
        'sin_venta' => [
            'CALL sp_reporte_productos_sin_venta()',
            [],
        ],
        'sin_compras' => [
            'CALL sp_reporte_clientes_sin_compras()',
            [],
        ],
        'comparativa' => [
            'CALL sp_reporte_comparativa_mensual()',
            [],
        ],
    ];

    [$sql, $parametros] = $consultas[$reporte];

    return consultarTodos($pdo, $sql, $parametros);
}
