USE analisis_inventario;

SHOW TABLES;

SELECT DATABASE();
SELECT COUNT(*)
FROM inventario_raw;
CREATE TABLE inventario_limpio LIKE inventario_raw;
INSERT INTO inventario_limpio
SELECT *
FROM inventario_raw;
SELECT COUNT(*) AS total_registros
FROM inventario_limpio;
SELECT
    (SELECT COUNT(*) FROM inventario_raw) AS registros_originales,
    (SELECT COUNT(*) FROM inventario_limpio) AS registros_limpios;
SELECT
    SUM(`Order` IS NULL) AS nulos_order,
    SUM(File_Type IS NULL) AS nulos_file_type,
    SUM(SKU_number IS NULL) AS nulos_sku,
    SUM(SoldFlag IS NULL) AS nulos_soldflag,
    SUM(SoldCount IS NULL) AS nulos_soldcount,
    SUM(MarketingType IS NULL) AS nulos_marketingtype,
    SUM(ReleaseNumber IS NULL) AS nulos_releasenumber,
    SUM(New_Release_Flag IS NULL) AS nulos_new_release_flag,
    SUM(StrengthFactor IS NULL) AS nulos_strengthfactor,
    SUM(PriceReg IS NULL) AS nulos_pricereg,
    SUM(ReleaseYear IS NULL) AS nulos_releaseyear,
    SUM(ItemCount IS NULL) AS nulos_itemcount,
    SUM(LowUserPrice IS NULL) AS nulos_lowuserprice,
    SUM(LowNetPrice IS NULL) AS nulos_lownetprice
FROM inventario_limpio;
SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT `Order`) AS ordenes_unicas
FROM inventario_limpio;
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    COUNT(DISTINCT SKU_number) AS sku_unicos
FROM inventario_limpio
GROUP BY File_Type;
SELECT COUNT(*) AS diferencias
FROM inventario_raw r
JOIN inventario_limpio l
    ON r.`Order` = l.`Order`
WHERE NOT (
    r.File_Type <=> l.File_Type
    AND r.SKU_number <=> l.SKU_number
    AND r.SoldFlag <=> l.SoldFlag
    AND r.SoldCount <=> l.SoldCount
    AND r.MarketingType <=> l.MarketingType
    AND r.ReleaseNumber <=> l.ReleaseNumber
    AND r.New_Release_Flag <=> l.New_Release_Flag
    AND r.StrengthFactor <=> l.StrengthFactor
    AND r.PriceReg <=> l.PriceReg
    AND r.ReleaseYear <=> l.ReleaseYear
    AND r.ItemCount <=> l.ItemCount
    AND r.LowUserPrice <=> l.LowUserPrice
    AND r.LowNetPrice <=> l.LowNetPrice
);
DESCRIBE inventario_limpio;
SELECT
    SoldFlag,
    COUNT(*) AS total_registros,
    COUNT(CASE
        WHEN SoldCount REGEXP '^[0-9]+$' THEN 1
    END) AS valores_numericos,
    COUNT(CASE
        WHEN SoldCount = 'NA' THEN 1
    END) AS valores_NA,
    COUNT(CASE
        WHEN SoldCount IS NULL THEN 1
    END) AS valores_NULL
FROM inventario_limpio
GROUP BY SoldFlag;
ALTER TABLE inventario_limpio
ADD COLUMN SoldCount_num INT;
UPDATE inventario_limpio
SET SoldCount_num = CAST(SoldCount AS UNSIGNED)
WHERE SoldCount REGEXP '^[0-9]+$';
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    COUNT(SoldCount_num) AS valores_convertidos,
    SUM(SoldCount_num IS NULL) AS valores_null
FROM inventario_limpio
GROUP BY File_Type;
SELECT
    SoldFlag,
    COUNT(*) AS total_registros,
    COUNT(SoldCount_num) AS valores_numericos,
    SUM(SoldCount_num = 0) AS valores_cero,
    SUM(SoldCount_num > 0) AS valores_mayores_cero
FROM inventario_limpio
GROUP BY SoldFlag;
SHOW COLUMNS FROM inventario_limpio;
SELECT
    MarketingType,
    COUNT(*) AS total_registros
FROM inventario_limpio
GROUP BY MarketingType
ORDER BY MarketingType;
SELECT
    File_Type,
    COUNT(*) AS total_registros
FROM inventario_limpio
GROUP BY File_Type
ORDER BY File_Type;
SELECT
    File_Type,
    New_Release_Flag,
    COUNT(*) AS total_registros
FROM inventario_limpio
GROUP BY File_Type, New_Release_Flag
ORDER BY File_Type, New_Release_Flag;
SELECT
    File_Type,
    SoldFlag,
    COUNT(*) AS total_registros
FROM inventario_limpio
GROUP BY File_Type, SoldFlag
ORDER BY File_Type, SoldFlag;
SELECT
    File_Type,
    SoldFlag,
    COUNT(*) AS total_registros,
    COUNT(SoldCount_num) AS valores_numericos,
    SUM(SoldCount_num = 0) AS valores_cero,
    SUM(SoldCount_num > 0) AS valores_mayores_cero
FROM inventario_limpio
GROUP BY File_Type, SoldFlag
ORDER BY File_Type, SoldFlag;
SELECT
    File_Type,
    ReleaseNumber,
    COUNT(*) AS total_registros
FROM inventario_limpio
GROUP BY File_Type, ReleaseNumber
ORDER BY File_Type, ReleaseNumber;
SELECT
    File_Type,
    ReleaseYear,
    COUNT(*) AS total_registros
FROM inventario_limpio
GROUP BY File_Type, ReleaseYear
ORDER BY File_Type, ReleaseYear;
SELECT *
FROM inventario_limpio
WHERE ReleaseYear = 0;
SELECT `Order`, ReleaseYear
FROM inventario_raw
WHERE `Order` = 153592;
UPDATE inventario_limpio
SET ReleaseYear = NULL
WHERE `Order` = 153592
  AND ReleaseYear = 0;
  SELECT
    `Order`,
    File_Type,
    ReleaseYear
FROM inventario_limpio
WHERE `Order` = 153592;
SELECT
    File_Type,
    ReleaseYear,
    COUNT(*) AS total_registros
FROM inventario_limpio
WHERE ReleaseYear < 1950
  AND ReleaseYear IS NOT NULL
GROUP BY File_Type, ReleaseYear
ORDER BY File_Type, ReleaseYear;
SELECT
    File_Type,
    ItemCount,
    COUNT(*) AS total_registros
FROM inventario_limpio
WHERE ItemCount = 0
GROUP BY File_Type, ItemCount;
SELECT
    File_Type,
    MIN(StrengthFactor) AS valor_minimo,
    MAX(StrengthFactor) AS valor_maximo,
    AVG(StrengthFactor) AS promedio,
    COUNT(*) AS total_registros
FROM inventario_limpio
GROUP BY File_Type;
SELECT
    `Order`,
    File_Type,
    SKU_number,
    StrengthFactor,
    PriceReg,
    ReleaseYear,
    ItemCount
FROM inventario_limpio
ORDER BY StrengthFactor DESC
LIMIT 10;
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    SUM(StrengthFactor >= 1000000) AS desde_1_millon,
    SUM(StrengthFactor >= 100000000) AS desde_100_millones,
    SUM(StrengthFactor >= 1000000000) AS desde_1_mil_millones,
    SUM(StrengthFactor >= 9000000000) AS desde_9_mil_millones
FROM inventario_limpio
GROUP BY File_Type;
SELECT
    MIN(StrengthFactor) AS minimo,
    MAX(StrengthFactor) AS maximo,
    AVG(StrengthFactor) AS promedio,
    COUNT(*) AS total_registros,
    SUM(StrengthFactor >= 9000000000) AS sobre_9_mil_millones
FROM inventario_limpio
WHERE File_Type = 'Active';
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    SUM(PriceReg = 0) AS precios_cero,
    SUM(PriceReg > 0) AS precios_mayores_cero,
    MIN(PriceReg) AS precio_minimo,
    MAX(PriceReg) AS precio_maximo,
    AVG(PriceReg) AS precio_promedio
FROM inventario_limpio
GROUP BY File_Type;
SELECT
    `Order`,
    File_Type,
    SKU_number,
    PriceReg,
    LowUserPrice,
    LowNetPrice,
    ReleaseYear,
    ItemCount
FROM inventario_limpio
WHERE PriceReg = 0
LIMIT 10;
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    SUM(LowUserPrice = 0) AS valores_cero,
    SUM(LowUserPrice > 0) AS valores_mayores_cero,
    MIN(LowUserPrice) AS valor_minimo,
    MAX(LowUserPrice) AS valor_maximo,
    AVG(LowUserPrice) AS promedio
FROM inventario_limpio
GROUP BY File_Type;
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    SUM(LowNetPrice = 0) AS valores_cero,
    SUM(LowNetPrice > 0) AS valores_mayores_cero,
    MIN(LowNetPrice) AS valor_minimo,
    MAX(LowNetPrice) AS valor_maximo,
    AVG(LowNetPrice) AS promedio
FROM inventario_limpio
GROUP BY File_Type;
SELECT
    COUNT(*) AS total_registros,
    COUNT(DISTINCT `Order`) AS ordenes_unicas,
    SUM(ReleaseYear IS NULL) AS releaseyear_null,
    COUNT(SoldCount_num) AS soldcount_convertidos
FROM inventario_limpio;
-- Analizar los registros por tipo de archivo

-- Analizar la distribución de registros por File_Type.
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM inventario_limpio),
        2
    ) AS porcentaje
FROM inventario_limpio
GROUP BY File_Type;
-- Analizar la distribución de SoldFlag.
SELECT
    File_Type,
    SoldFlag,
    COUNT(*) AS total_registros,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY File_Type),
        2
    ) AS porcentaje
FROM inventario_limpio
GROUP BY File_Type, SoldFlag
ORDER BY File_Type, SoldFlag;
-- Analizar cantidades vendidas (SoldCount_num)
SELECT
    SoldFlag,
    COUNT(*) AS total_registros,
    SUM(SoldCount_num) AS unidades_vendidas,
    ROUND(AVG(SoldCount_num), 2) AS promedio_unidades,
    MIN(SoldCount_num) AS minimo,
    MAX(SoldCount_num) AS maximo
FROM inventario_limpio
WHERE File_Type = 'Historical'
GROUP BY SoldFlag;
-- Análisis 4: Comparar precios por tipo de archivo.
SELECT
    File_Type,
    ROUND(AVG(PriceReg), 2) AS promedio_PriceReg,
    ROUND(AVG(LowUserPrice), 2) AS promedio_LowUserPrice,
    ROUND(AVG(LowNetPrice), 2) AS promedio_LowNetPrice
FROM inventario_limpio
GROUP BY File_Type;
-- Análisis 5: distribución de años de lanzamiento
SELECT
    File_Type,
    MIN(ReleaseYear) AS anio_minimo,
    MAX(ReleaseYear) AS anio_maximo,
    ROUND(AVG(ReleaseYear), 2) AS promedio_anio,
    COUNT(ReleaseYear) AS registros_con_anio,
    SUM(ReleaseYear IS NULL) AS registros_sin_anio
FROM inventario_limpio
GROUP BY File_Type;

-- Analizar otras variables relevantes y relaciones entre ellas.

-- Analizar MarketingType.
SELECT
    File_Type,
    MarketingType,
    COUNT(*) AS total_registros,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY File_Type),
        2
    ) AS porcentaje
FROM inventario_limpio
GROUP BY File_Type, MarketingType
ORDER BY File_Type, MarketingType;
-- Análisis 7: distribución de New_Release_Flag
SELECT
    File_Type,
    New_Release_Flag,
    COUNT(*) AS total_registros,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY File_Type),
        2
    ) AS porcentaje
FROM inventario_limpio
GROUP BY File_Type, New_Release_Flag
ORDER BY File_Type, New_Release_Flag;
-- Análisis 8: comportamiento de ItemCount
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    ROUND(AVG(ItemCount), 2) AS promedio_itemcount,
    MIN(ItemCount) AS minimo,
    MAX(ItemCount) AS maximo,
    SUM(ItemCount = 0) AS registros_cero,
    SUM(ItemCount) AS total_itemcount
FROM inventario_limpio
GROUP BY File_Type;
-- Análisis 9: comportamiento de StrengthFactor
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    ROUND(AVG(StrengthFactor), 2) AS promedio,
    MIN(StrengthFactor) AS minimo,
    MAX(StrengthFactor) AS maximo
FROM inventario_limpio
GROUP BY File_Type;
-- Análisis 10: comportamiento de ReleaseNumber
SELECT
    File_Type,
    COUNT(*) AS total_registros,
    ROUND(AVG(ReleaseNumber), 2) AS promedio,
    MIN(ReleaseNumber) AS minimo,
    MAX(ReleaseNumber) AS maximo,
    SUM(ReleaseNumber = 0) AS registros_cero
FROM inventario_limpio
GROUP BY File_Type;
-- Análisis 11: relación entre New_Release_Flag y ventas
SELECT
    New_Release_Flag,
    COUNT(*) AS total_registros,
    SUM(SoldFlag = '1') AS registros_vendidos,
    ROUND(
        SUM(SoldFlag = '1') * 100.0 / COUNT(*),
        2
    ) AS porcentaje_vendidos,
    SUM(SoldCount_num) AS unidades_vendidas
FROM inventario_limpio
WHERE File_Type = 'Historical'
GROUP BY New_Release_Flag
ORDER BY New_Release_Flag;
