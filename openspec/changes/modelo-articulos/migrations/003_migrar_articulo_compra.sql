-- ============================================================================
-- RepuestosFE - modelo-articulos
-- Migra claves de articulo_compra que quedaron guardadas con el codigo de
-- barras en lugar del id_articulo.
--
-- Ejecutar SOLO si 002_verificacion.sql (consulta 9) devuelve filas.
-- Respaldo previo obligatorio. Ejecutar en ventana de mantenimiento.
-- ============================================================================

SET NAMES utf8mb3;

-- 1. Diagnóstico previo -------------------------------------------------------
SELECT ac.`codigo_barra` AS clave_vieja,
       a.`id_articulo` AS clave_nueva,
       a.`codigo_barra` AS codigo_articulo
FROM `articulo_compra` ac
JOIN `articulo` a ON a.`codigo_barra` = ac.`codigo_barra`
WHERE a.`id_articulo` <> a.`codigo_barra`
ORDER BY ac.`codigo_barra`;

-- 2. Migrar sólo las filas que NO tienen ya una fila con la clave id ----------
CREATE TEMPORARY TABLE `tmp_compra_migrar` AS
SELECT ac.`codigo_barra` AS clave_vieja,
       a.`id_articulo` AS clave_nueva
FROM `articulo_compra` ac
JOIN `articulo` a ON a.`codigo_barra` = ac.`codigo_barra`
LEFT JOIN `articulo_compra` ac2 ON ac2.`codigo_barra` = a.`id_articulo`
WHERE a.`id_articulo` <> a.`codigo_barra`
  AND ac2.`codigo_barra` IS NULL;

SELECT COUNT(*) AS filas_a_migrar FROM `tmp_compra_migrar`;

UPDATE `articulo_compra` ac
JOIN `tmp_compra_migrar` t ON t.`clave_vieja` = ac.`codigo_barra`
SET ac.`codigo_barra` = t.`clave_nueva`;

DROP TEMPORARY TABLE `tmp_compra_migrar`;

-- 3. Filas con ambas claves: requieren merge manual ---------------------------
SELECT ac.`codigo_barra` AS clave_vieja,
       a.`id_articulo` AS clave_nueva,
       ac.`fecha` AS fecha_vieja,
       ac.`descripcion` AS descripcion_vieja
FROM `articulo_compra` ac
JOIN `articulo` a ON a.`codigo_barra` = ac.`codigo_barra`
JOIN `articulo_compra` ac2 ON ac2.`codigo_barra` = a.`id_articulo`
WHERE a.`id_articulo` <> a.`codigo_barra`
ORDER BY ac.`codigo_barra`;
-- Revisar manualmente: la app usa la fila con clave id.

-- 4. Verificación posterior ---------------------------------------------------
SELECT COUNT(*) AS quedan_keyed_por_codigo
FROM `articulo_compra` ac
JOIN `articulo` a ON a.`codigo_barra` = ac.`codigo_barra`
WHERE a.`id_articulo` <> a.`codigo_barra`;
-- Esperado: 0, salvo las filas del punto 3 que se dejen para merge manual.
