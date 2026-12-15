## Why

El mantenimiento de artículos no distingue correctamente el identificador interno
(`id_articulo`) del código de barras (`codigo_barra`):

- La migración dejó `id_articulo = codigo_barra` en 97.658 de 98.752 artículos (98,9%).
- Al editar un artículo y cambiar el código de barras, el `ONLOSTFOCUS` de `Text_1`
  ejecuta `buscarArticulo()`. Como el código nuevo no existe, el flujo ofrece "continuar
  ingresando", limpia el id oculto y `guardarArticulo()` termina ejecutando un **alta**
  en lugar de una edición.
- El alta vuelve a copiar el código de barras en `id_articulo`; si ese valor ya es el id
  de otro artículo, MySQL devuelve duplicado y la app muestra "Articulo ya Existe con
  ese CODIGO DE BARRAS".
- `documentosPorArticulo()` recibe un código de barras pero compara contra
  `cfe_comprobante_det.codigo_barra`, que guarda el **id**. Hoy funciona sólo por
  casualidad para los artículos con id = código de barras.

Se necesita separar de forma definitiva ambas identidades, sin reescribir la historia.

## What Changes

- Crear la tabla `secuencia` para generar ids de artículo de forma atómica.
- Generar `id_articulo` con formato `A` + 9 dígitos (ej. `A000000123`) en el alta.
- Hacer el `id_articulo` **inmutable**: la edición nunca lo modifica.
- Validar unicidad de `codigo_barra` excluyendo el propio artículo, con mensaje que
  identifique el artículo en conflicto.
- Corregir el flujo del formulario:
  - quitar la búsqueda automática en `ONLOSTFOCUS`;
  - buscar en forma explícita (Enter/botón);
  - decidir alta/edición por estado, no por si el id oculto está vacío;
  - no borrar ni cambiar de modo cuando un código no existe.
- Corregir consultas que mezclan código de barras e id, empezando por
  `documentosPorArticulo()`.
- **No renumerar** los `id_articulo` existentes.
- Mantener la convención histórica: `cfe_comprobante_det.codigo_barra` guarda el id.

## Capabilities

### New Capabilities

- `article-identity`: identidad estable de artículos, código de barras editable y único,
  y flujo de alta/edición sin ambigüedad.

### Modified Capabilities

- Ninguna. No existen specs previas en `openspec/specs/`.

## Impact

- **Código:** `articulos.Prg`, `articulo.Fmg`, `documentos.Prg`,
  `ventasPorCodigo.Prg`; helpers nuevos en `articulos.Prg`.
- **Base de datos:** tabla nueva `secuencia` y su fila inicial; sin cambios en
  `articulo` ni en tablas históricas.
- **Build:** recompilar con `hbmk2` en Windows/HMG.
- **Datos:** no se renumera nada; no se tocan comprobantes históricos.
- **Dependencia:** requiere el cambio `normalizar-collations` aplicado primero.
