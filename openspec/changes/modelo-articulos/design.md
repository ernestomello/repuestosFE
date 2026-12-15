## Context

Estado actual verificado:

- `articulo`:
  - `codigo_barra varchar(60) NOT NULL`, `UNIQUE KEY codigo_barra_UNIQUE`.
  - `id_articulo varchar(45) NOT NULL`, `PRIMARY KEY`.
  - `descripcion varchar(60)`, `dato_interno varchar(45)`.
  - Índice no-único `codigo_barra` redundante con el unique.
- 98.752 artículos; 97.658 con `id_articulo = codigo_barra`.
- Sin códigos de barras repetidos ni vacíos.
- Sin ids repetidos.
- Sin referencias históricas huérfanas en `cfe_comprobante_det`.
- `cfe_comprobante_det.codigo_barra varchar(40)` guarda el **id** del artículo.
- `articulo_compra.codigo_barra varchar(40)` también guarda el **id** (PK de esa tabla).
- Requiere `normalizar-collations` aplicado: `articulo.codigo_barra` debe ser
  `utf8mb3_spanish_ci` para poder compararlo con `id_articulo` sin Error 1267.

Flujo actual del formulario:

- `articulo.Fmg`: `Text_1` (Código de Barras) → `ONLOSTFOCUS buscarArticulo()`.
- `buscarArticulo()` (`articulos.Prg:117-157`): si el código no existe, pregunta si
  continúa; según la respuesta puede llamar `borraArticulo()` y limpiar `text_13`.
- `guardarArticulo()` (`articulos.Prg:195-253`): decide alta/edición por
  `len(text_13) != 0`; si se limpió, ejecuta `ingresoArticulo`.
- `ingresoArticulo()` (`articulos.Prg:315-340`): inserta `cCodBarra` también en
  `id_articulo`.
- `modificoArticulo()` (`articulos.Prg:343-367`): actualiza por `id_articulo` y setea
  `codigo_barra`; no toca el id.

## Goals / Non-Goals

**Goals:**

- Separar definitivamente `id_articulo` (identidad interna, autogenerada, inmutable) de
  `codigo_barra` (código comercial editable y único).
- Evitar que una edición de código de barras se convierta en un alta.
- Dar mensajes claros cuando un código de barras ya está en uso.
- Corregir los reportes/consultas que hoy mezclan código de barras con id.
- No reescribir la historia ni renumerar ids existentes.

**Non-Goals:**

- Renumerar los `id_articulo` existentes.
- Cambiar el esquema de `cfe_comprobante_det` ni el de `articulo_compra`.
- Unificar la convención de compras (`factura_proveedor_det`), que parece guardar el
  código de barras. Se documenta como deuda técnica aparte.
- Refactorizar toda la app a SQL parametrizado.
- Rediseñar por completo la pantalla de mantenimiento.

## Decisions

### Decisión 1: id autogenerado con tabla `secuencia`

Se crea una tabla dedicada:

```sql
CREATE TABLE IF NOT EXISTS `secuencia` (
  `nombre` varchar(30) NOT NULL,
  `valor` bigint NOT NULL DEFAULT 0,
  PRIMARY KEY (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;
```

Generación atómica por conexión:

```sql
UPDATE secuencia SET valor = LAST_INSERT_ID(valor + 1) WHERE nombre = 'articulo';
SELECT LAST_INSERT_ID();
```

En Harbour:

```harbour
function proximoIdArticulo()
   local oQuery, cQuery, nValor

   cQuery := "update secuencia set valor = last_insert_id(valor + 1) " + ;
             "where nombre = 'articulo'"
   oQuery := oServer:Query(cQuery)
   if oQuery:NetErr()
      MsgInfo("No se pudo generar el id de artículo: " + oQuery:Error())
      return ""
   endif

   oQuery := oServer:Query("select last_insert_id()")
   if oQuery:NetErr() .or. oQuery:LastRec() = 0
      MsgInfo("No se pudo leer el id de artículo generado")
      return ""
   endif

   nValor := oQuery:GetRow(1):FieldGet(1)
return "A" + PadL(AllTrim(Str(nValor)), 9, "0")
```

**Por qué una tabla y no `AUTO_INCREMENT`:** `id_articulo` es `varchar(45)` y ya
contiene valores alfanuméricos (códigos viejos). No se puede convertir a
`AUTO_INCREMENT` sin renumerar. Una secuencia propia evita tocar la PK y los
comprobantes históricos. Alternativa considerada: reutilizar `numerador`; se descarta
para no mezclar numeración de documentos con identidad de artículos.

### Decisión 2: formato `A` + 9 dígitos

`A000000001`, `A000000002`, etc. Ventajas:

- Se distingue a simple vista de los códigos de barras viejos.
- No colisiona con códigos numéricos ni alfanuméricos existentes en la práctica.
- Entra cómodamente en `varchar(45)` y en `cfe_comprobante_det.codigo_barra varchar(40)`.

La secuencia se siembra por encima de cualquier id existente que ya empiece con `A`:

```sql
INSERT IGNORE INTO `secuencia` (`nombre`, `valor`) VALUES ('articulo', 0);

UPDATE `secuencia`
SET `valor` = GREATEST(
  `valor`,
  (SELECT COALESCE(MAX(CAST(SUBSTRING(`id_articulo`, 2) AS UNSIGNED)), 0)
   FROM `articulo`
   WHERE `id_articulo` LIKE 'A%')
)
WHERE `nombre` = 'articulo';
```

Además, el alta verifica `existeArticulo(cId)` y, si colisiona, vuelve a pedir el
siguiente (máximo 5 intentos). Es una red de seguridad, no el mecanismo normal.

### Decisión 3: alta y edición separadas por estado

`articulo.nuevo.value` pasa a ser el estado explícito:

- `'S'` = alta.
- `'N'` = artículo existente / consulta.

`guardarArticulo()`:

- Si `nuevo == 'S'`: genera id, valida código, ejecuta `ingresoArticulo` con el id
  generado y `altaArticuloCompra` usando **ese id** como clave (no el código de barras).
- Si `nuevo == 'N'`: exige `text_13` no vacío, valida código excluyendo el propio id,
  ejecuta `modificoArticulo` (sin tocar el id) y `modificoArticuloCompra` (que ya usa el
  id como clave).

`ingresoArticulo` deja de recibir el código como id y recibe el id generado:

```harbour
function ingresoArticulo(cIdArticulo, cCodBarra, cDescripcion, ...)
   ...
   cQuery += " '" + escapaSql(cDatosInternos) + "',"
   cQuery += " " + str(nLocacion) + ", '" + escapaSql(cIdArticulo) + "')"
```

### Decisión 4: validación de código de barras con mensaje útil

Helper nuevo:

```harbour
function articuloConCodigoBarra(cCodBarra, cIdExcluir)
   local cQuery, oQuery

   cQuery := "select id_articulo, descripcion from articulo " + ;
             "where codigo_barra = '" + escapaSql(cCodBarra) + "'"
   if !Empty(cIdExcluir)
      cQuery += " and id_articulo <> '" + escapaSql(cIdExcluir) + "'"
   endif
   cQuery += " limit 1"

   oQuery := oServer:Query(cQuery)
   if oQuery:NetErr()
      MsgInfo("SQL SELECT error: " + oQuery:Error())
      return { "!ERROR", "No se pudo validar el código de barras" }
   endif
   if oQuery:LastRec() = 0
      return NIL
   endif

return { AllTrim(oQuery:GetRow(1):FieldGet(1)), ;
         AllTrim(oQuery:GetRow(1):FieldGet(2)) }
```

En `guardarArticulo`:

```harbour
local aConflicto := articuloConCodigoBarra( ;
   AllTrim(articulo.text_1.value), ;
   iif(articulo.nuevo.value == 'S', "", AllTrim(articulo.text_13.value)) )

if aConflicto != NIL
   if aConflicto[1] == "!ERROR"
      MsgInfo(aConflicto[2])
   else
      MsgInfo("El código de barras " + AllTrim(articulo.text_1.value) + ;
              " ya pertenece al artículo " + aConflicto[1] + " - " + aConflicto[2])
   endif
   articulo.text_1.SetFocus()
   return
endif
```

El `UNIQUE codigo_barra_UNIQUE` queda como respaldo ante condiciones de carrera.

### Decisión 5: búsqueda explícita y no destructiva

En `articulo.Fmg`:

- `Text_1`: `ONLOSTFOCUS Nil`, `ONENTER buscarArticulo()`.

`buscarArticulo()`:

```harbour
procedure buscarArticulo()
   local cCodigo := AllTrim(articulo.text_1.value)

   if Empty(cCodigo) .or. articulo.nuevo.value == 'S'
      return
   endif

   if existeCodigoBarras(cCodigo)
      rellenoDatosArticulo(cCodigo, "codigo_barra")
      articulo.nuevo.value := 'N'
   else
      MsgInfo("No existe un artículo con el código de barras " + cCodigo + "." + ;
              Chr(13) + "Presione Nuevo para darlo de alta.")
      articulo.text_1.SetFocus()
   endif
return
```

No limpia campos, no cambia de modo y no abre la búsqueda general automáticamente.

`nuevoArticulo()` limpia el formulario, pone `nuevo='S'` y enfoca `Text_1`.
Al abrir el mantenimiento sin artículo, queda en modo consulta (`nuevo='N'`).

### Decisión 6: consistencia de consultas

`documentosPorArticulo()` (`documentos.Prg:949`) resuelve el código de barras a id:

```harbour
local cIdArticulo := codigoArticulo(cArticulo)

if Empty(cIdArticulo)
   if existeArticulo(cArticulo)
      cIdArticulo := AllTrim(cArticulo)   // permite pasar directamente un id
   else
      return NIL
   endif
endif
...
cQuery += " and e.codigo_barra = '" + escapaSql(cIdArticulo) + "'"
```

`codigoArticulo()` se ajusta para devolver `""` si no hay filas.
`ventasPorCodigo.Prg` muestra un mensaje si `documentosPorArticulo` devuelve `NIL`.

Se mantiene la convención histórica: el detalle de comprobantes guarda el id en
`cfe_comprobante_det.codigo_barra`.

### Decisión 7: transacción en el alta

El alta debe ser atómica: secuencia + cabezal de artículo + `articulo_compra`.

Se reutilizan `iniTran()`, `finTran()` y `noTran()` (`facturacion_electronica.Prg`),
que ya son globales en el build. Como dependemos de ellos, se corrige su rama de error,
que hoy referencia una variable `cQuery` inexistente.

### Decisión 8: escape mínimo de SQL en las funciones nuevas

El proyecto concatena SQL en strings. Para las funciones nuevas de artículos se agrega:

```harbour
function escapaSql(cCadena)
   cCadena := StrTran(cCadena, "'", "''")
   cCadena := StrTran(cCadena, Chr(92), Chr(92) + Chr(92))
return cCadena
```

No se refactoriza el resto de la app en este cambio.

### Decisión 9: no renumerar ids existentes

Los 98.752 ids actuales se conservan. Los comprobantes históricos guardan esos ids en
`cfe_comprobante_det.codigo_barra`; renumerar obligaría a reescribir historia y
multiplicaría el riesgo. Los ~1.094 artículos con id distinto del código quedan igual.

## Risks / Trade-offs

- **Carrera de secuencia entre terminales** → el `UPDATE ... LAST_INSERT_ID` bloquea la
  fila y serializa; además el `UNIQUE` de barcode y el chequeo `existeArticulo` actúan
  como respaldo.
- **Colisión con ids viejos que empiecen con `A`** → la siembra toma el máximo sufijo
  numérico y el alta reintenta si `existeArticulo` da verdadero.
- **Pérdida de datos al editar** → el nuevo flujo no limpia el formulario ni cambia de
  modo; la validación ocurre antes de ejecutar el UPDATE/INSERT.
- **Código de barras realmente ocupado por un artículo legado** → se informa el id y la
  descripción del artículo en conflicto. Es un duplicado real, no un falso positivo.
- **Dependencia de `iniTran/finTran/noTran`** → se corrige su rama de error en este
  cambio.
- **Compras con otra convención** → `factura_proveedor_det` no se toca; queda como
  deuda documentada.
- **Recompilación** → los cambios en `.Prg`/`.Fmg` requieren `hbmk2` en Windows.

## Migration Plan

1. Aplicar `normalizar-collations` (prerrequisito).
2. Ejecutar `migrations/001_secuencia_articulo.sql`.
3. Ejecutar `migrations/002_verificacion.sql` y confirmar:
   - fila `articulo` en `secuencia`;
   - formato de ids existentes que empiezan con `A`;
   - sin duplicados de código de barras.
4. Si la consulta 9 de `002_verificacion.sql` devuelve filas, ejecutar
   `migrations/003_migrar_articulo_compra.sql` y resolver el merge manual de las filas
   que tengan ambas claves. Esto corrige compras legacy guardadas con el código en
   `articulo_compra.codigo_barra`.
5. Desplegar el binario recompilado.
5. Smoke tests:
   - alta de artículo (id `A#########`, código manual);
   - edición de código a uno libre (UPDATE, id sin cambios, cantidad de filas igual);
   - edición de código a uno tomado (mensaje con artículo en conflicto, sin pérdida);
   - editar sin tocar el código;
   - venta escaneando un artículo legado y uno nuevo;
   - reporte `ventasPorCodigo` con ambos;
   - emisión FE / NC.
6. Rollback: restaurar el dump previo. La tabla `secuencia` es nueva y puede eliminarse
   si se revierte antes de usarla.

## Open Questions

- Ninguna bloqueante. Decisiones de formato de id (`A#########`) y de collation
  (`utf8mb3_spanish_ci`) ya aprobadas.
