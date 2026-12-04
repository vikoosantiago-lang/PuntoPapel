<form method="post"
      action="/productos.php"
      class="mb-8 rounded-xl border border-[#B2B2B2]
             bg-white p-6 shadow-sm">

    <input type="hidden" name="csrf"
           value="<?= e(csrfToken()) ?>">

    <input type="hidden" name="accion" value="guardar">

    <input type="hidden" name="id"
           value="<?= (int)$formulario['id_producto'] ?>">

    <h2 class="mb-5 text-xl font-semibold">
        <?= $formulario['id_producto']
            ? 'Editar producto'
            : 'Nuevo producto' ?>
    </h2>

    <div class="grid gap-5 md:grid-cols-2">

        <?php
        $campos = [
            'codigo_barras' => ['Código de barras', 20],
            'nombre' => ['Nombre', 120],
            'presentacion' => ['Presentación', 50],
        ];
        ?>

        <?php foreach ($campos as $campo => [$etiqueta, $maximo]): ?>
            <div>
                <label for="<?= e($campo) ?>"
                       class="mb-2 block font-medium">
                    <?= e($etiqueta) ?>
                </label>

                <input id="<?= e($campo) ?>"
                       name="<?= e($campo) ?>"
                       value="<?= e((string)$formulario[$campo]) ?>"
                       maxlength="<?= $maximo ?>"
                       class="w-full rounded-lg border
                              border-[#B2B2B2] p-3"
                       required>
            </div>
        <?php endforeach; ?>

        <div>
            <label for="id_categoria"
                   class="mb-2 block font-medium">
                Categoría
            </label>

            <select id="id_categoria"
                    name="id_categoria"
                    class="w-full rounded-lg border
                           border-[#B2B2B2] p-3"
                    required>
                <option value="">Selecciona una categoría</option>

                <?php foreach ($categorias as $categoria): ?>
                    <option
                        value="<?= (int)$categoria['id_categoria'] ?>"
                        <?= (int)$formulario['id_categoria']
                            === (int)$categoria['id_categoria']
                            ? 'selected' : '' ?>>
                        <?= e($categoria['nombre']) ?>
                    </option>
                <?php endforeach; ?>
            </select>
        </div>

        <div>
            <label for="id_marca"
                   class="mb-2 block font-medium">
                Marca
            </label>

            <select id="id_marca"
                    name="id_marca"
                    class="w-full rounded-lg border
                           border-[#B2B2B2] p-3"
                    required>
                <option value="">Selecciona una marca</option>

                <?php foreach ($marcas as $marca): ?>
                    <option
                        value="<?= (int)$marca['id_marca'] ?>"
                        <?= (int)$formulario['id_marca']
                            === (int)$marca['id_marca']
                            ? 'selected' : '' ?>>
                        <?= e($marca['nombre']) ?>
                    </option>
                <?php endforeach; ?>
            </select>
        </div>

        <?php foreach ([
            'precio_compra' => 'Precio de compra',
            'precio_venta' => 'Precio de venta',
        ] as $campo => $etiqueta): ?>
            <div>
                <label for="<?= e($campo) ?>"
                       class="mb-2 block font-medium">
                    <?= e($etiqueta) ?>
                </label>

                <input id="<?= e($campo) ?>"
                       name="<?= e($campo) ?>"
                       type="number"
                       min="0.01"
                       max="99999999.99"
                       step="0.01"
                       value="<?= e((string)$formulario[$campo]) ?>"
                       class="w-full rounded-lg border
                              border-[#B2B2B2] p-3"
                       required>
            </div>
        <?php endforeach; ?>

        <div>
            <label for="stock_minimo"
                   class="mb-2 block font-medium">
                Stock mínimo
            </label>

            <input id="stock_minimo"
                   name="stock_minimo"
                   type="number"
                   min="0"
                   max="1000000"
                   step="1"
                   value="<?= e((string)$formulario['stock_minimo']) ?>"
                   class="w-full rounded-lg border
                          border-[#B2B2B2] p-3"
                   required>
        </div>

        <div class="md:col-span-2">
            <label for="descripcion"
                   class="mb-2 block font-medium">
                Descripción
            </label>

            <textarea id="descripcion"
                      name="descripcion"
                      maxlength="2000"
                      rows="3"
                      class="w-full rounded-lg border
                             border-[#B2B2B2] p-3"><?= e(
                          (string)$formulario['descripcion']
                      ) ?></textarea>
        </div>
    </div>

    <p class="my-5 text-sm text-slate-600">
        El precio de venta debe superar al precio de compra.
        Las existencias se administran mediante compras y ventas.
    </p>

    <div class="flex flex-wrap gap-3">
        <button type="submit"
                class="rounded-lg bg-[#1A202C] px-5 py-3
                       font-medium text-white hover:bg-[#2D3748]">
            Guardar producto
        </button>

        <a href="/productos.php"
           class="rounded-lg border border-[#B2B2B2] px-5 py-3">
            Cancelar
        </a>
    </div>
</form>