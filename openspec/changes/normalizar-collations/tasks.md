## 0. Rama de trabajo

- [x] 0.1 Confirmar que `master` está limpio (`git status`).
- [x] 0.2 Crear la rama: `git switch -c fix/articulos-collations master`.
- [x] 0.3 Confirmar que `master` no se modifica y que la rama nueva es la activa.

## 1. Preparación

- [ ] 1.1 Confirmar ventana de mantenimiento y que no haya usuarios conectados.
- [ ] 1.2 Generar respaldo completo de `comercio_fe` (`mysqldump --single-transaction --routines --triggers --events`).
- [ ] 1.3 Registrar conteos por tabla: `articulo`, `cfe_comprobante_cab`, `cliente`, `recibo_proveedor_cab`, `proveedor`.
- [ ] 1.4 Guardar el inventario actual de collations en un archivo de control.
- [ ] 1.5 Probar la restauración del respaldo en una base temporal (verificación del rollback).

## 2. Conversión de collations

- [ ] 2.1 Ejecutar `ALTER TABLE articulo CONVERT TO CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;`
- [ ] 2.2 Ejecutar `ALTER TABLE cfe_comprobante_cab CONVERT TO CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;`
- [ ] 2.3 Ejecutar `ALTER TABLE cliente CONVERT TO CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;`
- [ ] 2.4 Ejecutar `ALTER TABLE recibo_proveedor_cab CONVERT TO CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;`
- [ ] 2.5 Ejecutar `ALTER TABLE proveedor DEFAULT CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;`
- [ ] 2.6 (Opcional) Eliminar el índice redundante: `ALTER TABLE articulo DROP INDEX codigo_barra;`

## 3. Verificación de esquema y datos

- [ ] 3.1 Confirmar que no quedan columnas `utf8mb3_general_ci` en las tablas convertidas.
- [ ] 3.2 Confirmar que los conteos por tabla coinciden con los prechecks.
- [ ] 3.3 Ejecutar las comparaciones antes fallidas (código de barras vs id, detalle, serie CFE) sin Error 1267.
- [ ] 3.4 Verificar muestras de descripciones con acentos y ñ.
- [ ] 3.5 Verificar que los índices y la PK de `articulo` siguen presentes.

## 4. Smoke tests de la aplicación

- [ ] 4.1 Abrir Mantenimiento de Repuestos y buscar un artículo existente.
- [ ] 4.2 Guardar una edición sin cambiar el código de barras.
- [ ] 4.3 Registrar una venta escaneando un código de barras y verificar el detalle.
- [ ] 4.4 Emitir un comprobante FE de prueba y descargar/imprimir el PDF.
- [ ] 4.5 Ejecutar el reporte `ventasPorCodigo` sobre un artículo.
- [ ] 4.6 Emitir una nota de crédito de prueba y verificar la referencia.

## 5. Cierre

- [ ] 5.1 Documentar el resultado de la conversión y los conteos finales.
- [ ] 5.2 Confirmar el estado de `openspec validate normalizar-collations --strict`.
- [ ] 5.3 Archivar el cambio con `openspec archive normalizar-collations` una vez validado en producción.
