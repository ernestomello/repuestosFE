## Why

MySQL 8.0.46 devuelve `Error Code: 1267. Illegal mix of collations
(utf8mb3_general_ci,IMPLICIT) and (utf8mb3_spanish_ci,IMPLICIT)` al comparar columnas
de texto del esquema `comercio_fe`. La base tiene default `utf8mb3_spanish_ci`, pero
varias columnas fueron creadas en un servidor anterior con `utf8` (que resuelve a
`utf8mb3_general_ci`). Esa mezcla impide joins y comparaciones entre columnas y bloquea
el cambio de modelo de artículos, donde es necesario comparar `codigo_barra` con
`id_articulo`.

## What Changes

- Convertir a `utf8mb3_spanish_ci` todas las columnas de texto de:
  - `articulo` (`codigo_barra`, `descripcion`)
  - `cfe_comprobante_cab` (`adenda`, `descripcion`, `serieCFE`)
  - `cliente` (`celular`, `correo_electronico`, `direccion_particular`, `nombre`,
    `razon_social`, `telefono_2`, `telefono_3`)
  - `recibo_proveedor_cab` (`numero_recibo`, `tipo_documento`)
- Alinear el default de tabla de `proveedor` a `utf8mb3_spanish_ci` (sus columnas ya
  están en esa collation).
- No convertir `cotizacion_moneda` ni `diferencia_saldo`: no tienen columnas de texto.
- Agregar scripts de verificación previa y posterior.
- **Opcional (higiene):** eliminar el índice no-único `articulo.codigo_barra`,
  redundante con `codigo_barra_UNIQUE`.

## Capabilities

### New Capabilities

- `database-collations`: consistencia de collations del esquema para permitir
  comparaciones y joins entre columnas de texto sin Error 1267.

### Modified Capabilities

- Ninguna. No existen specs previas en `openspec/specs/`.

## Impact

- **Esquema:** tablas `articulo`, `cfe_comprobante_cab`, `cliente`,
  `recibo_proveedor_cab` y default de `proveedor`.
- **Código Harbour:** sin cambios. El cambio es exclusivamente de base de datos.
- **Operación:** requiere respaldo y ventana de mantenimiento; las tablas se reconstruyen.
- **Datos:** no cambia la semántica ni el contenido; sólo charset/collation.
- **Dependencia:** es prerrequisito del cambio `modelo-articulos`.
