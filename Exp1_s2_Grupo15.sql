-- CASO 1:
SELECT 
    -- N factura
    numfactura AS "N° Factura",
    -- Fecha emision
    TO_CHAR(fecha, 'DD "de" Month YYYY', 'NLS_DATE_LANGUAGE=SPANISH') AS "Fecha Emisión",
    -- Rut cliente
    LPAD(rutcliente, 10, '0') AS "RUT Cliente",
    -- Monto neto
    '$' || TO_CHAR(ROUND(neto), '999999') AS "Monto Neto",
    -- Monto iva
    '$' || TO_CHAR(ROUND(iva), '999999') AS "Monto IVA",
    -- Total factura
    '$' || TO_CHAR(ROUND(total), '999999') || ' ' || 
    CASE 
        WHEN total BETWEEN 0 AND 50000 THEN 'Bajo'
        WHEN total BETWEEN 50001 AND 100000 THEN 'Medio'
        WHEN total > 100000 THEN 'Alto'
    END AS "Total Factura",
    -- Monto
    CASE 
        WHEN total BETWEEN 0 AND 50000 THEN 'Bajo'
        WHEN total BETWEEN 50001 AND 100000 THEN 'Medio'
        WHEN total > 100000 THEN 'Alto'
    END AS "Categoría Monto",
    -- Forma de pago
    CASE codpago
    WHEN 1 THEN 'EFECTIVO'
        WHEN 2 THEN 'TARJETA DEBITO'
        WHEN 3 THEN 'TARJETA CREDITO'
        ELSE 'CHEQUE'
    END AS "Forma de pago"
FROM FACTURA
WHERE EXTRACT(YEAR FROM fecha) = EXTRACT(YEAR FROM SYSDATE) - 1
ORDER BY fecha DESC, neto DESC;

-- CASO 2
SELECT 
    -- Rut
    LPAD(rutcliente, 10, '*') AS "RUT",
    -- Cliente
    nombre AS "NOMBRE",
    -- Telefono
    NVL(TO_CHAR(telefono), 'Sin telefono') AS "TELEFONO",
    -- Comuna
    NVL(TO_CHAR(codcomuna), 'Sin comuna') AS "COMUNA",
    -- estado
    estado AS "ESTADO",
    -- Estado credito
    CASE
        WHEN (saldo / credito) * 100 < 50 THEN
            'Bueno ( $' || TO_CHAR(credito - saldo, '999999') || ')'
        WHEN (saldo / credito) * 100 BETWEEN 50 AND 80 THEN
            'Regular ( $' || TO_CHAR(saldo, '999999') || ')'
        ELSE
            'Crítico'
    END AS "ESTADO CRÉDITO",        
    -- Dominio correo
    CASE
        WHEN mail IS NULL THEN
            'Correo no registrado'
        ELSE
            SUBSTR(mail, INSTR(mail, '@') + 1)
    END AS "DOMINIO CORREO"            
FROM CLIENTE
WHERE estado = 'A' AND credito > 0
ORDER BY nombre ASC;

-- CASO 3
SELECT
    -- ID
    codproducto AS "ID",
    -- Descripcioon
    descripcion AS "Descripcion de producto",
    -- Mostrar valor de compra en dolares y nulos
    NVL(TO_CHAR(valorcompradolar) || ' USD', 'Sin registro') AS "COMPRA EN USD",
    -- Conversion de valor de compra de dolares a peso
    CASE
        WHEN valorcompradolar IS NULL THEN 'Sin registro'
        ELSE '$' || TO_CHAR(ROUND(valorcompradolar * &TIPOCAMBIO_DOLAR)) || ' PESOS'
    END AS "USD convertido",        
    -- Stock
    totalstock AS "Stock",
    -- Alerta de stock
    CASE
        WHEN totalstock IS NULL THEN 'Sin datos'
        WHEN totalstock < &UMBRAL_BAJO THEN '¡ALERTA stock muy bajo!'
        WHEN totalstock BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO THEN '¡Reabastecer pronto!'
        ELSE 'OK'
    END AS "Alerta Stock",    
    -- Precio oferta
    CASE
        WHEN totalstock > 80 THEN '$' || TO_CHAR(ROUND(vunitario * 0.9))
        ELSE 'N/A'
    END AS "Precio Oferta"
FROM PRODUCTO
WHERE UPPER(descripcion) LIKE '%ZAPATO%'
    AND UPPER(procedencia) = 'I'
ORDER BY codproducto DESC;