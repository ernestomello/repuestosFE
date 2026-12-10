-- ============================================================================
-- RepuestosFE - normalizar-collations
-- Verificación previa y posterior. Ejecutar en la base seleccionada (local o producción).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- A. PRECHECK: guardar estos resultados ANTES de convertir
-- ----------------------------------------------------------------------------

SELECT 'articulo' AS tabla, COUNT(*) AS filas FROM `articulo`
UNION ALL SELECT 'cfe_comprobante_cab', COUNT(*) FROM `cfe_comprobante_cab`
UNION ALL SELECT 'cliente', COUNT(*) FROM `cliente`
UNION ALL SELECT 'recibo_proveedor_cab', COUNT(*) FROM `recibo_proveedor_cab`
UNION ALL SELECT 'proveedor', COUNT(*) FROM `proveedor`;

SELECT TABLE_NAME, COLUMN_NAME, COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('articulo','cfe_comprobante_cab','cliente','recibo_proveedor_cab')
  AND COLLATION_NAME IS NOT NULL
ORDER BY COLLATION_NAME, TABLE_NAME, COLUMN_NAME;

-- ----------------------------------------------------------------------------
-- B. POSTCHECK: después de convertir
-- ----------------------------------------------------------------------------

-- B.1 No deben quedar columnas general_ci en las tablas convertidas.
SELECT TABLE_NAME, COLUMN_NAME, COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('articulo','cfe_comprobante_cab','cliente','recibo_proveedor_cab')
  AND COLLATION_NAME IS NOT NULL
  AND COLLATION_NAME <> 'utf8mb3_spanish_ci';
-- Esperado: 0 filas.

-- B.2 Defaults de tabla alineados.
SELECT TABLE_NAME, TABLE_COLLATION
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('articulo','cfe_comprobante_cab','cliente','recibo_proveedor_cab','proveedor');
-- Esperado: utf8mb3_spanish_ci en todas.

-- B.3 Conteos iguales a los prechecks.
SELECT 'articulo' AS tabla, COUNT(*) AS filas FROM `articulo`
UNION ALL SELECT 'cfe_comprobante_cab', COUNT(*) FROM `cfe_comprobante_cab`
UNION ALL SELECT 'cliente', COUNT(*) FROM `cliente`
UNION ALL SELECT 'recibo_proveedor_cab', COUNT(*) FROM `recibo_proveedor_cab`
UNION ALL SELECT 'proveedor', COUNT(*) FROM `proveedor`;

-- B.4 Comparaciones que antes daban Error 1267.
SELECT COUNT(*) AS coincidencias_cb_id
FROM `articulo` a
JOIN `articulo` b ON a.codigo_barra = b.id_articulo;

SELECT COUNT(*) AS coincidencias_detalle
FROM `articulo` a
JOIN `cfe_comprobante_det` d ON a.codigo_barra = d.codigo_barra;

SELECT COUNT(*) AS coincidencias_serie
FROM `cfe_comprobante_cab` c
JOIN `cfe_referencias_det` r ON c.serieCFE = r.serieCFE;

-- B.5 Muestras con acentos y ñ (revisar visualmente).
SELECT `id_articulo`, `descripcion`
FROM `articulo`
WHERE `descripcion` REGEXP '[áéíóúÁÉÍÓÚñÑüÜ]'
LIMIT 20;
