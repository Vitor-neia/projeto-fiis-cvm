-- =====================================================================
-- 05 · DY médio e mediano por segmento
-- DY fora de 0% a 5% ao mês é tratado como erro de preenchimento e descartado.
-- A mediana é a métrica principal: é menos sensível a valores extremos.
-- =====================================================================
WITH base_filtrada AS (
    SELECT
        cf.segmento,
        im.cnpj_fundo,
        im.dividend_yield
    FROM informe_mensal im
    JOIN cadastro_fundo cf
        ON cf.cnpj_fundo = im.cnpj_fundo
       AND cf.data_referencia = im.data_referencia
    WHERE cf.negociado_bolsa = 'S'
      AND cf.publico_alvo = 'INVESTIDORES EM GERAL'
      AND im.dividend_yield BETWEEN 0 AND 0.05
),
metricas_segmento AS (
    SELECT
        segmento,
        COUNT(DISTINCT cnpj_fundo) AS qtd_fundos,
        COUNT(*)                   AS qtd_informes,
        AVG(dividend_yield)        AS dy_medio,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY dividend_yield) AS dy_mediano
    FROM base_filtrada
    GROUP BY segmento
)
SELECT
    segmento,
    qtd_fundos,
    qtd_informes,
    ROUND(dy_medio::numeric   * 100, 2) AS dy_medio_pct,
    ROUND(dy_mediano::numeric * 100, 2) AS dy_mediano_pct
FROM metricas_segmento
ORDER BY dy_mediano_pct DESC;
