## ADDED Requirements

### Requirement: Collation única para columnas de texto comparables

El esquema `comercio_fe` SHALL usar `utf8mb3_spanish_ci` en todas las columnas de
texto que participan en comparaciones o joins entre columnas. En particular, las
columnas de `articulo`, `cfe_comprobante_cab`, `cliente` y `recibo_proveedor_cab` que
hoy están en `utf8mb3_general_ci` SHALL quedar en `utf8mb3_spanish_ci`.

#### Scenario: Inventario sin columnas general_ci

- **WHEN** se consulta `information_schema.COLUMNS` para las tablas convertidas
- **THEN** no aparece ninguna columna con `COLLATION_NAME = 'utf8mb3_general_ci'`

#### Scenario: Comparación código de barras contra id

- **WHEN** se ejecuta una consulta que compara `articulo.codigo_barra` con
  `articulo.id_articulo`
- **THEN** la consulta se ejecuta sin `Error Code: 1267`

#### Scenario: Join de detalle de comprobante

- **WHEN** se une `articulo.codigo_barra` con `cfe_comprobante_det.codigo_barra`
- **THEN** la consulta se ejecuta sin `Error Code: 1267`

#### Scenario: Comparación de series CFE

- **WHEN** se compara `cfe_comprobante_cab.serieCFE` con
  `cfe_referencias_det.serieCFE`
- **THEN** la consulta se ejecuta sin `Error Code: 1267`

### Requirement: Preservación de datos en la conversión

La conversión de collation SHALL preservar el contenido de todas las filas y los
caracteres españoles (acentos, ñ, diéresis) sin cambios.

#### Scenario: Conteos invariantes

- **WHEN** se comparan los conteos por tabla antes y después de la conversión
- **THEN** los conteos son idénticos

#### Scenario: Acentos y ñ correctos

- **WHEN** se leen descripciones y nombres que contienen acentos o ñ
- **THEN** los caracteres se devuelven sin mojibake ni reemplazos

### Requirement: Conversión reversible

La conversión SHALL poder revertirse restaurando un respaldo completo previo de la base.

#### Scenario: Restauración del respaldo

- **WHEN** se restaura el respaldo previo en una base temporal
- **THEN** el esquema y los datos quedan en el estado anterior a la conversión

#### Scenario: Rollback documentado

- **WHEN** la verificación posterior falla
- **THEN** existe un procedimiento documentado para restaurar el respaldo en la base productiva

### Requirement: Operaciones de la aplicación siguen funcionando

Después de la conversión, las operaciones que dependen de comparaciones de texto SHALL
seguir funcionando sin cambios de código Harbour.

#### Scenario: Mantenimiento y venta

- **WHEN** se busca un artículo, se registra una venta y se emite un comprobante FE
- **THEN** las operaciones completan sin errores de collation

#### Scenario: Reporte por código

- **WHEN** se ejecuta el reporte `ventasPorCodigo` sobre un artículo existente
- **THEN** el reporte devuelve resultados sin `Error Code: 1267`
