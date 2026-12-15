## 1. Base de datos

- [ ] 1.1 Verificar que `normalizar-collations` esté aplicado y validado.
- [ ] 1.2 Ejecutar `CREATE TABLE secuencia` y sembrarla con `migrations/001_secuencia_articulo.sql`.
- [ ] 1.3 Confirmar que no existen ids que colisionen con el formato `A#########` (revisar `id_articulo LIKE 'A%'`).
- [ ] 1.4 Ejecutar `migrations/002_verificacion.sql` y guardar resultados.
- [ ] 1.5 Documentar el valor inicial de `secuencia.valor` para `articulo`.
- [ ] 1.6 Ejecutar la consulta 9 de `002_verificacion.sql`; si devuelve filas, ejecutar `003_migrar_articulo_compra.sql` y revisar el merge manual del punto 3.

## 2. Helpers de modelo

- [x] 2.1 Implementar `proximoIdArticulo()` con `UPDATE ... LAST_INSERT_ID` + `SELECT LAST_INSERT_ID()`.
- [x] 2.2 Implementar `escapaSql()` para comillas simples y backslash.
- [x] 2.3 Implementar `articuloConCodigoBarra(cCodBarra, cIdExcluir)` que devuelve id/descripción o `NIL`.
- [x] 2.4 Ajustar `codigoArticulo()` para devolver `""` cuando no hay filas.
- [x] 2.5 Ajustar `existeArticulo()` y `existeCodigoBarras()` para usar `AllTrim()` y `escapaSql()`.
- [x] 2.6 Corregir la rama de error de `iniTran()`, `noTran()` y `finTran()` (variable `cQuery` inexistente).

## 3. Alta de artículos

- [x] 3.1 Cambiar `ingresoArticulo()` para recibir `cIdArticulo` y escribir ese id en la última columna.
- [x] 3.2 Eliminar la copia de `cCodBarra` en `id_articulo`.
- [x] 3.3 Generar el id con `proximoIdArticulo()` antes del INSERT; reintentar hasta 5 veces si `existeArticulo()` da verdadero.
- [x] 3.4 Validar el código de barras antes del INSERT con `articuloConCodigoBarra()`.
- [x] 3.5 Envolver secuencia + `ingresoArticulo` + `altaArticuloCompra` en `iniTran()`/`finTran()` con rollback.
- [x] 3.6 Mejorar el mensaje de error de duplicado: distinguir código de barras (UNIQUE) de id (PRIMARY).
- [x] 3.7 Llamar `altaArticuloCompra(cIdArticulo, ...)` con el id generado, no con el código de barras.

## 4. Edición de artículos

- [x] 4.1 `modificoArticulo()`: no tocar nunca `id_articulo`; sólo actualizar campos editables y `codigo_barra`.
- [x] 4.2 Validar el código de barras excluyendo el propio id (`articuloConCodigoBarra(codigo, text_13)`).
- [x] 4.3 Envolver `modificoArticulo` + `modificoArticuloCompra` en transacción.
- [x] 4.4 Asegurar que un fallo de validación no limpia ni modifica el formulario.

## 5. Flujo del formulario

- [x] 5.1 `articulo.Fmg`: quitar `ONLOSTFOCUS buscarArticulo()` de `Text_1`.
- [x] 5.2 `articulo.Fmg`: agregar `ONENTER buscarArticulo()` en `Text_1`.
- [x] 5.3 Reescribir `buscarArticulo()` para que no limpie campos ni cambie de modo; mostrar mensaje si no existe.
- [x] 5.4 `guardarArticulo()`: decidir alta/edición por `articulo.nuevo.value`, no por `text_13`.
- [x] 5.5 Si `nuevo == 'N'` y `text_13` está vacío: mensaje "Seleccione un artículo o presione Nuevo" y no guardar.
- [x] 5.6 `nuevoArticulo()`: limpiar, poner `nuevo='S'` y enfocar `Text_1`.
- [x] 5.7 `mantenimientoArticulo()`: inicializar `nuevo='N'` cuando se abre sin artículo.
- [x] 5.8 Ajustar `borraArticulo()`/`rellenoDatosArticulo()` para que el estado quede consistente.
- [x] 5.9 Cuidar la codificación al editar `articulo.Fmg` (contiene acentos en codificación ANSI/ESWIN; no guardar como UTF-8).

## 6. Consistencia de consultas

- [x] 6.1 `documentosPorArticulo()`: resolver código de barras a id con `codigoArticulo()`; aceptar también un id directo.
- [x] 6.2 `ventasPorCodigo.Prg`: manejar el caso "artículo inexistente" sin error.
- [x] 6.3 Revisar que `factcliente` siga guardando el id en `cfe_comprobante_det.codigo_barra` (sin cambios de esquema).
- [x] 6.4 Verificar que los joins de `facturacion_electronica.Prg` por `a.id_articulo = d.codigo_barra` sigan funcionando con ids `A#########`.

## 7. Verificación y pruebas

- [x] 7.1 Ejecutar `openspec validate modelo-articulos --strict`.
- [ ] 7.2 Alta de artículo de prueba: id `A#########`, código manual, `articulo_compra` creado.
- [ ] 7.3 Editar el código de barras a uno libre: UPDATE, id sin cambios, filas totales sin cambios.
- [ ] 7.4 Editar el código a uno tomado: mensaje con id y descripción del artículo en conflicto; no se pierde la edición.
- [ ] 7.5 Editar un artículo sin tocar el código: guarda correctamente.
- [ ] 7.6 Intentar guardar un código vacío: bloqueado por `controloArticulo()`.
- [ ] 7.7 Escanear en venta un artículo legado (id = código) y uno nuevo (id `A#########`).
- [ ] 7.8 Reporte `ventasPorCodigo` con ambos artículos.
- [ ] 7.9 Emitir FE y NC de prueba.
- [ ] 7.10 Recompilar con `hbmk2` y ejecutar la app completa.

## 8. Cierre

- [ ] 8.1 Actualizar la documentación de convención: detalle de comprobantes guarda id; `codigo_barra` es editable y único.
- [ ] 8.2 Archivar `modelo-articulos` con `openspec archive modelo-articulos` una vez validado en producción.
- [ ] 8.3 Registrar la deuda técnica de compras (`factura_proveedor_det`) como cambio futuro.
