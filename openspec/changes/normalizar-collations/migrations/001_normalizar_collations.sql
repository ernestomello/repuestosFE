-- ============================================================================
-- RepuestosFE - normalizar-collations
-- Convierte las columnas de texto con utf8mb3_general_ci a utf8mb3_spanish_ci.
--
-- REQUISITOS ANTES DE EJECUTAR:
--   1. Respaldo completo de comercio_fe.
--   2. Ventana de mantenimiento, sin usuarios conectados.
--   3. MySQL 8.0.x (verificado 8.0.46).
--
-- NOTA: en MySQL el DDL hace COMMIT implícito; no se puede envolver en una
-- transacción. El rollback es por restauración del respaldo.
-- ============================================================================

SET NAMES utf8mb3;

-- ----------------------------------------------------------------------------
-- 1. Tablas con columnas en utf8mb3_general_ci
-- ----------------------------------------------------------------------------
ALTER TABLE `articulo`
  CONVERT TO CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;

ALTER TABLE `cfe_comprobante_cab`
  CONVERT TO CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;

ALTER TABLE `cliente`
  CONVERT TO CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;

ALTER TABLE `recibo_proveedor_cab`
  CONVERT TO CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;

-- ----------------------------------------------------------------------------
-- 2. Alinear default de tabla (sus columnas ya son utf8mb3_spanish_ci)
-- ----------------------------------------------------------------------------
ALTER TABLE `proveedor`
  DEFAULT CHARACTER SET utf8mb3 COLLATE utf8mb3_spanish_ci;

-- ----------------------------------------------------------------------------
-- 3. Opcional: eliminar índice redundante (existe codigo_barra_UNIQUE)
--    Descomentar sólo si se decide hacerlo en esta ventana.
-- ----------------------------------------------------------------------------
-- ALTER TABLE `articulo` DROP INDEX `codigo_barra`;

-- ----------------------------------------------------------------------------
-- 4. No se convierten:
--    - cotizacion_moneda: sin columnas de texto.
--    - diferencia_saldo: sin columnas de texto.
-- ----------------------------------------------------------------------------
