-- ============================================================================
-- RepuestosFE - modelo-articulos
-- Crea y siembra la secuencia para el id_articulo autogenerado.
--
-- REQUISITOS:
--   1. normalizar-collations aplicado.
--   2. Respaldo previo de comercio_fe.
--   3. Ejecutar en ventana de mantenimiento.
--
-- FORMATO DE ID: 'A' + 9 dígitos (ej. A000000123)
-- ============================================================================

SET NAMES utf8mb3;

-- 1. Tabla de secuencia -------------------------------------------------------
CREATE TABLE IF NOT EXISTS `secuencia` (
  `nombre` varchar(30) NOT NULL,
  `valor` bigint NOT NULL DEFAULT 0,
  PRIMARY KEY (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

-- 2. Fila para artículos ------------------------------------------------------
INSERT IGNORE INTO `secuencia` (`nombre`, `valor`) VALUES ('articulo', 0);

-- 3. Sembrar por encima de cualquier id existente que ya empiece con 'A' ----
--    (si no hay ninguno, queda en 0 y el primer id será A000000001)
UPDATE `secuencia`
SET `valor` = GREATEST(
  `valor`,
  (SELECT COALESCE(MAX(CAST(SUBSTRING(`id_articulo`, 2) AS UNSIGNED)), 0)
   FROM `articulo`
   WHERE `id_articulo` LIKE 'A%')
)
WHERE `nombre` = 'articulo';

-- 4. Mostrar el estado inicial ------------------------------------------------
SELECT `nombre`, `valor`,
       CONCAT('A', LPAD(`valor` + 1, 9, '0')) AS proximo_id
FROM `secuencia`
WHERE `nombre` = 'articulo';

-- ----------------------------------------------------------------------------
-- Nota: no se modifica ningún id existente ni ninguna tabla histórica.
-- ----------------------------------------------------------------------------
