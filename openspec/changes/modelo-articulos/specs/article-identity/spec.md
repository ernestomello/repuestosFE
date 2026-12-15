## ADDED Requirements

### Requirement: Identificador interno autogenerado e inmutable

Cada artículo SHALL tener un `id_articulo` generado por el sistema con formato `A` +
9 dígitos (por ejemplo `A000000123`). El identificador SHALL generarse en el alta y
MUST NOT ser editable por el usuario ni modificarse en una edición.

#### Scenario: Alta genera el identificador

- **WHEN** el usuario da de alta un artículo con un código de barras manual
- **THEN** el sistema genera un `id_articulo` con formato `A#########` y lo guarda
  separado del código de barras

#### Scenario: Edición no cambia el identificador

- **WHEN** el usuario edita un artículo existente y cambia su código de barras
- **THEN** el `id_articulo` del artículo permanece exactamente igual

#### Scenario: Identificador no editable

- **WHEN** el usuario opera el formulario de mantenimiento
- **THEN** no existe ningún campo visible ni flujo que permita escribir o modificar
  manualmente el `id_articulo`

#### Scenario: Identificador único

- **WHEN** se generan dos altas consecutivas
- **THEN** los dos `id_articulo` son distintos y respetan el formato `A#########`

### Requirement: Código de barras editable y único

El `codigo_barra` SHALL ser ingresado por el usuario, SHALL poder modificarse en la
edición y MUST ser único entre artículos. La unicidad SHALL validarse antes de guardar,
excluyendo el propio artículo.

#### Scenario: Cambio a un código libre

- **WHEN** el usuario cambia el código de barras a uno que no usa ningún otro artículo
- **THEN** el sistema guarda el cambio y mantiene el mismo `id_articulo`

#### Scenario: Código tomado por otro artículo

- **WHEN** el usuario intenta usar un código de barras que ya pertenece a otro artículo
- **THEN** el sistema rechaza el guardado e informa el `id_articulo` y la descripción del
  artículo en conflicto

#### Scenario: Mismo código en el propio artículo

- **WHEN** el usuario guarda un artículo sin cambiar su código de barras
- **THEN** la validación de unicidad no lo rechaza por ser su propio código

#### Scenario: Código vacío

- **WHEN** el usuario intenta guardar un artículo con código de barras vacío
- **THEN** el sistema bloquea el guardado e indica que el código no puede estar vacío

### Requirement: La edición no debe crear un artículo nuevo

Guardar un artículo existente SHALL ejecutar una actualización. El sistema MUST NOT
convertir una edición en un alta como consecuencia de cambiar el código de barras.

#### Scenario: Editar código y guardar

- **WHEN** el usuario busca un artículo existente, cambia su código de barras y presiona
  Guardar
- **THEN** el sistema actualiza ese artículo y la cantidad total de artículos no cambia

#### Scenario: Código inexistente durante la edición

- **WHEN** el usuario escribe un código de barras que no existe mientras edita un
  artículo
- **THEN** el sistema no borra el formulario, no cambia a modo alta y no crea un
  artículo nuevo

### Requirement: Búsqueda por código de barras explícita y no destructiva

La búsqueda de un artículo por código de barras SHALL ejecutarse por una acción
explícita (Enter o botón). Salir del campo de código MUST NOT disparar una búsqueda que
altere el estado del formulario.

#### Scenario: Buscar un artículo existente

- **WHEN** el usuario ingresa un código existente y presiona Enter
- **THEN** el sistema carga los datos del artículo en modo edición

#### Scenario: Código inexistente

- **WHEN** el usuario ingresa un código inexistente y presiona Enter
- **THEN** el sistema informa que no existe y sugiere presionar Nuevo, sin limpiar los
  datos ni cambiar de modo

#### Scenario: Salir del campo no busca

- **WHEN** el usuario cambia el código de barras y mueve el foco a otro campo
- **THEN** el sistema no ejecuta la búsqueda ni modifica el modo del formulario

### Requirement: Las consultas distinguen código de barras de identificador

Las consultas y reportes que reciben un código de barras SHALL resolverlo al
`id_articulo` antes de comparar contra columnas que guardan el id.

#### Scenario: Reporte de ventas por código

- **WHEN** se ejecuta `ventasPorCodigo` con el código de barras de un artículo legado
  (id igual al código)
- **THEN** el reporte devuelve sus ventas

#### Scenario: Reporte con artículo nuevo

- **WHEN** se ejecuta `ventasPorCodigo` con el código de barras de un artículo nuevo
  (id `A#########`)
- **THEN** el reporte devuelve sus ventas sin comparar el código contra el id

#### Scenario: Artículo inexistente en el reporte

- **WHEN** se ejecuta `ventasPorCodigo` con un código que no existe
- **THEN** el sistema informa que el artículo no existe y no ejecuta una consulta
  inválida

### Requirement: Compatibilidad con comprobantes históricos

Los `id_articulo` existentes MUST NOT renumerarse. Las referencias históricas que
guardan el id en `cfe_comprobante_det.codigo_barra` SHALL seguir siendo válidas.

#### Scenario: Comprobante histórico sigue vinculado

- **WHEN** se consulta el detalle de un comprobante emitido antes del cambio
- **THEN** el detalle sigue encontrando su artículo por el id histórico

#### Scenario: Artículo legado con id igual al código

- **WHEN** se vende un artículo cuyo `id_articulo` es igual a su código de barras
- **THEN** la venta guarda el mismo id de siempre y el detalle sigue funcionando

#### Scenario: Sin renumeración

- **WHEN** se aplica el cambio
- **THEN** ningún `id_articulo` existente cambia de valor
