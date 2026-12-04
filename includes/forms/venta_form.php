<form method="post"
      action="/ventas_nueva.php"
      class="space-y-5 rounded-xl border bg-white p-6 shadow-sm">

    <input type="hidden" name="csrf"
           value="<?= e(csrfToken()) ?>">

    <input type="hidden" name="folio"
           value="<?= e($folioVenta) ?>">

    <div>
        <label for="id_producto" class="mb-2 block font-medium">
            Producto
        </label>

        <select id="id_producto" name="id_producto"
                class="w-full rounded-lg border p-3" required>

            <option value="">Selecciona un producto</option>

            <?php foreach ($productos as $producto): ?>
                <?php if ((int)$producto['stock'] > 0): ?>
                    <option
                        value="<?= (int)$producto['id_producto'] ?>"
                        <?= (string)$producto['id_producto']
                            === $productoSeleccionado
                            ? 'selected' : '' ?>>

                        <?= e($producto['nombre']) ?>
                        · <?= moneda((float)$producto['precio_venta']) ?>
                        · Stock: <?= (int)$producto['stock'] ?>

                    </option>
                <?php endif; ?>
            <?php endforeach; ?>

        </select>
    </div>

    <div>
        <label for="cantidad" class="mb-2 block font-medium">
            Cantidad
        </label>

        <input id="cantidad" name="cantidad" type="number"
               min="1" max="10000" step="1"
               value="<?= e($cantidadTexto) ?>"
               class="w-full rounded-lg border p-3" required>
    </div>

    <div>
        <label for="metodo" class="mb-2 block font-medium">
            Método de pago
        </label>

        <select id="metodo" name="metodo"
                class="w-full rounded-lg border p-3" required>

            <?php foreach ([
                'efectivo' => 'Efectivo',
                'tarjeta' => 'Tarjeta',
                'transferencia' => 'Transferencia',
            ] as $clave => $nombre): ?>

                <option value="<?= e($clave) ?>"
                    <?= $metodo === $clave ? 'selected' : '' ?>>
                    <?= e($nombre) ?>
                </option>

            <?php endforeach; ?>

        </select>
    </div>

    <p class="text-sm text-slate-600">
        Venta local al público general.
        Al confirmar, se registrarán la venta y el pago,
        y se descontará el inventario.
        El precio final lo calculará la base de datos.
    </p>

    <div class="flex flex-wrap gap-3">
        <button type="submit"
        class="rounded-lg bg-[#1A202C] px-5 py-3
               font-medium text-white transition-colors
               hover:bg-[#2D3748]">
    Confirmar venta y pago
</button>

        <a href="/ventas.php"
   class="inline-block rounded-lg border border-[#B2B2B2]
          bg-white px-5 py-3 font-medium text-[#1A202C]
          transition-colors hover:bg-[#F7FAFC]">
    Volver al historial
</a>
    </div>
</form>