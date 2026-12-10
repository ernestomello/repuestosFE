-- ============================================================================
-- RepuestosFE - modelo-articulos
-- Verificación posterior a la creación de la secuencia.
-- ============================================================================

-- 1. La fila de secuencia existe y tiene un valor válido -----------------------
SELECT `nombre`, `valor`,
       CONCAT('A', LPAD(`valor` + 1, 9, '0')) AS proximo_id
FROM `secuencia`
WHERE `nombre` = 'articulo';
-- Esperado: 1 fila, nombre='articulo', proximo_id con formato A#########.

-- 2. ¿El próximo id colisiona con uno existente? ------------------------------
SELECT CONCAT('A', LPAD(`valor` + 1, 9, '0')) AS proximo_id,
       EXISTS(
         SELECT 1 FROM `articulo`
         WHERE `id_articulo` = CONCAT('A', LPAD(`secuencia`.`valor` + 1, 9, '0'))
       ) AS colisiona
FROM `secuencia`
WHERE `nombre` = 'articulo';
-- Esperado: colisiona = 0.

-- 3. Ids existentes que ya usan el prefijo A ----------------------------------
SELECT `id_articulo`, `codigo_barra`, `descripcion`
FROM `articulo`
WHERE `id_articulo` LIKE 'A%'
ORDER BY `id_articulo`
LIMIT 50;
-- Revisar formatos inesperados antes de dar de alta artículos nuevos.

-- 4. Integridad de códigos de barras -----------------------------------------
SELECT `codigo_barra`, COUNT(*) AS repeticiones
FROM `articulo`
GROUP BY `codigo_barra`
HAVING COUNT(*) > 1;
-- Esperado: 0 filas (existe UNIQUE codigo_barra_UNIQUE).

SELECT COUNT(*) AS codigos_vacios
FROM `articulo`
WHERE `codigo_barra` IS NULL OR TRIM(`codigo_barra`) = '';
-- Esperado: 0.

-- 5. Integridad de ids --------------------------------------------------------
SELECT `id_articulo`, COUNT(*) AS repeticiones
FROM `articulo`
GROUP BY `id_articulo`
HAVING COUNT(*) > 1;
-- Esperado: 0 filas (id_articulo es PK).

-- 6. Referencias históricas siguen válidas ------------------------------------
SELECT COUNT(*) AS referencias_huerfanas
FROM `cfe_comprobante_det` d
LEFT JOIN `articulo` a ON a.`id_articulo` = d.`codigo_barra`
WHERE a.`id_articulo` IS NULL
  AND d.`codigo_barra` <> '0';
-- Esperado: 0. Se excluyen las líneas genéricas con '0' que no referencian artículo.

-- 7. Tamaño y formato de ids existentes ---------------------------------------
SELECT MIN(CHAR_LENGTH(`id_articulo`)) AS largo_min,
       MAX(CHAR_LENGTH(`id_articulo`)) AS largo_max
FROM `articulo`;
-- Referencia: el nuevo formato mide 10 caracteres (A + 9 dígitos).

-- 8. Vista rápida de artículos con id distinto del código ---------------------
SELECT `id_articulo`, `codigo_barra`, `descripcion`
FROM `articulo`
WHERE `id_articulo` <> `codigo_barra`
ORDER BY `id_articulo`
LIMIT 30;

-- 9. Filas de articulo_compra que parecen keyed por código, no por id ----------
SELECT ac.`codigo_barra` AS clave_vieja,
       a.`id_articulo` AS clave_nueva,
       a.`codigo_barra` AS codigo_articulo
FROM `articulo_compra` ac
JOIN `articulo` a ON a.`codigo_barra` = ac.`codigo_barra`
WHERE a.`id_articulo` <> a.`codigo_barra`
LIMIT 50;
-- Si devuelve filas, ejecutar 003_migrar_articulo_compra.sql antes de usar la app.

-- 10. Filas huérfanas de articulo_compra --------------------------------------
SELECT COUNT(*) AS compras_huerfanas
FROM `articulo_compra` ac
LEFT JOIN `articulo` a ON a.`id_articulo` = ac.`codigo_barra`
LEFT JOIN `articulo` b ON b.`codigo_barra` = ac.`codigo_barra`
WHERE a.`id_articulo` IS NULL
  AND b.`id_articulo` IS NULL;
-- Esperado: 0.

-- 11. Códigos con espacios al inicio/fin --------------------------------------
SELECT COUNT(*) AS codigos_con_espacios
FROM `articulo`
WHERE `codigo_barra` <> TRIM(`codigo_barra`);
-- Esperado: 0. La app guarda con AllTrim.
