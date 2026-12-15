## Context

`comercio_fe` corre en MySQL 8.0.46 con default `utf8mb3_spanish_ci`. El inventario de
`information_schema` muestra que la mayoría de las tablas usa esa collation, pero un
conjunto acotado de columnas quedó en `utf8mb3_general_ci`, probablemente porque se
crearon en un servidor anterior con `CHARACTER SET utf8` (alias de `utf8mb3` con
collation default `general_ci`).

Columnas afectadas:

| Tabla | Columnas `utf8mb3_general_ci` |
|---|---|
| `articulo` | `codigo_barra`, `descripcion` |
| `cfe_comprobante_cab` | `adenda`, `descripcion`, `serieCFE` |
| `cliente` | `celular`, `correo_electronico`, `direccion_particular`, `nombre`, `razon_social`, `telefono_2`, `telefono_3` |
| `recibo_proveedor_cab` | `numero_recibo`, `tipo_documento` |

Casos especiales:

- `proveedor` tiene default de tabla `latin1` pero **todas** sus columnas de texto ya
  son `utf8mb3_spanish_ci`. No aporta al 1267.
- `cotizacion_moneda` y `diferencia_saldo` tienen default `latin1` pero **no tienen
  columnas de texto** (sólo int/decimal/date). No aportan al 1267.

El problema se manifiesta al comparar dos columnas `IMPLICIT` de distinta collation,
por ejemplo:

```sql
-- Error 1267
SELECT COUNT(*) FROM articulo WHERE codigo_barra = id_articulo;
SELECT COUNT(*) FROM articulo a JOIN cfe_comprobante_det d
  ON a.codigo_barra = d.codigo_barra;
```

Las comparaciones columna-vs-literal no fallan porque el literal tiene menor
precedencia y se coacciona a la collation de la columna. Por eso la app puede seguir
funcionando en algunos flujos y fallar en otros.

## Goals / Non-Goals

**Goals:**

- Dejar una única collation (`utf8mb3_spanish_ci`) en todas las columnas de texto que
  participan en comparaciones o joins.
- Eliminar el Error 1267 sin parchear consultas con `COLLATE`.
- Preservar íntegramente los datos y el ordenamiento en español.
- No requerir cambios de código Harbour ni recompilación.
- Dejar scripts de verificación y rollback reproducibles.

**Non-Goals:**

- Migrar a `utf8mb4` (se evalúa como cambio futuro; el `libmysql.dll` viejo de la app
  agrega riesgo).
- Cambiar el charset de conexión (`SET NAMES`) en esta etapa.
- Cambiar nombres de tablas/columnas, tipos ni índices funcionales.
- Refactorizar consultas o el modelo de artículos (eso es `modelo-articulos`).

## Decisions

### Decisión 1: collation canónica `utf8mb3_spanish_ci`

Es el default de la base, la collation mayoritaria, respeta el ordenamiento en español
y evita el riesgo de `utf8mb4` con el cliente MySQL antiguo que usa la aplicación.

Alternativas consideradas:

- `utf8mb3_general_ci`: implicaría convertir todas las tablas (la mayoría) y perdería
  el ordenamiento español.
- `utf8mb4_0900_ai_ci` / `utf8mb4_spanish_ci`: mejor a futuro, pero reescribe más,
  agranda índices y depende del soporte del cliente viejo. Se deja para un cambio
  posterior.

### Decisión 2: convertir sólo tablas con columnas en `general_ci`

Se ejecuta `ALTER TABLE ... CONVERT TO CHARACTER SET utf8mb3 COLLATE
utf8mb3_spanish_ci` en `articulo`, `cfe_comprobante_cab`, `cliente` y
`recibo_proveedor_cab`. No se convierten las demás tablas porque ya están en la
collation objetivo.

Para `proveedor` alcanza con alinear el default de tabla (sus columnas ya son
`utf8mb3_spanish_ci`):

```sql
ALTER TABLE `proveedor`
  DEFAULT CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;
```

`cotizacion_moneda` y `diferencia_saldo` no se tocan: no tienen columnas de texto.

### Decisión 3: no cambiar la conexión en esta etapa

La app conecta con `TMySQLServer` sin `SET NAMES` (`menu.prg:279-313`). Hoy los acentos
se ven bien, así que cambiar el charset de conexión podría introducir regresiones de
visualización en HMG. El Error 1267 es columna-vs-columna y no depende de la conexión.
Si aparecen problemas de acentos, se evalúa `SET NAMES utf8mb3` como cambio separado y
probado en copia.

### Decisión 4: respaldo y verificación obligatorios

- Respaldo completo antes de ejecutar.
- Verificación de conteos antes/después.
- Verificación de collations con `information_schema`.
- Pruebas de comparaciones que antes fallaban.
- Prueba de acentos y descripciones.

### Decisión 5: índice redundante (opcional)

`articulo` tiene `UNIQUE KEY codigo_barra_UNIQUE (codigo_barra)` y además
`KEY codigo_barra (codigo_barra)`. El segundo es redundante. Se puede eliminar como
higiene, en el mismo cambio o después, sin impacto funcional:

```sql
ALTER TABLE `articulo` DROP INDEX `codigo_barra`;
```

## Risks / Trade-offs

- **Reconstrucción de tablas / bloqueo** → ejecutar en ventana de mantenimiento, con
  respaldo y sin usuarios conectados. `articulo` tiene ~98.752 filas; el resto son
  tablas pequeñas.
- **Conversión de acentos** → los datos ya están en UTF-8 (`utf8mb3`), no en latin1;
  no hay conversión de bytes desde latin1 en estas tablas. Verificar muestras con
  acentos y ñ después de convertir.
- **Claves foráneas** → las FK existentes son numéricas o entre columnas ya
  `spanish_ci` (`detalle.numero_factura`→`cabezal.numero_factura`,
  `factura_cliente_cab.tipo_documento`→`documento.id_documento`). No se convierten
  columnas de FK de texto, por lo que no se rompe compatibilidad.
- **Límite de índices** → `utf8mb3` usa hasta 3 bytes/carácter; los índices existentes
  (`varchar(60)`, `varchar(255)`) quedan muy por debajo del límite InnoDB (3072 bytes).
- **Rollback** → restaurar el dump. El cambio no modifica datos, así que un rollback
  por dump es seguro aunque implique ventana.

## Migration Plan

1. **Prechecks**
   - Respaldo completo.
   - Guardar conteos por tabla.
   - Guardar inventario de collations.
2. **Conversión** (script `migrations/001_normalizar_collations.sql`)
   - `SET NAMES utf8mb3;`
   - `ALTER TABLE` de las 4 tablas + default de `proveedor`.
   - Opcional: drop del índice redundante.
3. **Verificación** (script `migrations/002_verificacion.sql`)
   - 0 columnas `utf8mb3_general_ci` en las tablas convertidas.
   - Conteos iguales a los prechecks.
   - Comparaciones antes fallidas ahora exitosas.
   - Muestras de acentos/ñ correctas.
4. **Smoke tests de la app**
   - Mantenimiento de artículos: buscar y guardar.
   - Venta: escanear un artículo y ver el detalle.
   - Emisión FE / NC de un comprobante de prueba.
   - Reporte `ventasPorCodigo` sobre un artículo.
5. **Cierre**
   - Documentar resultado y, si se usó, el drop del índice redundante.

**Rollback:** restaurar el dump completo. No hay migración de datos que revertir.

## Open Questions

- Ninguna bloqueante. La migración a `utf8mb4` queda explícitamente fuera de alcance y
  se evaluará en un cambio futuro.
