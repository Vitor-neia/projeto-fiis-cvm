-- =====================================================================
-- 07 · Fundos que pagam bem, mas perdem valor patrimonial
-- Retorno total aproximado = DY acumulado + variação do valor da cota.
-- Fundos que amortizaram cotas ficam de fora: a cota cai porque o
-- capital foi devolvido ao cotista, não porque houve perda.
-- =====================================================================
WITH base_vpc AS (
    SELECT
        im.cnpj_fundo,
        cf.nome_fundo,
        cf.segmento,
        im.data_referencia,
        im.dividend_yield,
        COALESCE(im.amortizacao, 0) AS amortizacao,
        im.patrimonio_liquido / NULLIF(im.cotas_emitidas, 0) AS vpc
    FROM informe_mensal im
    JOIN cadastro_fundo cf
        ON cf.cnpj_fundo = im.cnpj_fundo
       AND cf.data_referencia = im.data_referencia
    WHERE cf.negociado_bolsa = 'S'
      AND cf.publico_alvo = 'INVESTIDORES EM GERAL'
      AND im.dividend_yield BETWEEN 0 AND 0.05
      AND im.patrimonio_liquido > 0
      AND im.cotas_emitidas > 0
),
serie AS (
    SELECT
        cnpj_fundo,
        nome_fundo,
        segmento,
        data_referencia,
        dividend_yield,
        amortizacao,
        FIRST_VALUE(vpc) OVER w AS vpc_inicio,
        LAST_VALUE(vpc)  OVER w AS vpc_fim
    FROM base_vpc
    WINDOW w AS (PARTITION BY cnpj_fundo ORDER BY data_referencia
                 ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
),
resumo AS (
    SELECT
        cnpj_fundo,
        MAX(nome_fundo)    AS nome_fundo,
        MAX(segmento)      AS segmento,
        COUNT(*)           AS meses,
        SUM(dividend_yield) AS dy_acumulado,
        SUM(amortizacao)    AS amortizacao_acumulada,
        MAX(vpc_inicio)     AS vpc_inicio,
        MAX(vpc_fim)        AS vpc_fim
    FROM serie
    GROUP BY cnpj_fundo
    HAVING COUNT(*) = (SELECT COUNT(DISTINCT data_referencia) FROM informe_mensal)
)
SELECT
    nome_fundo,
    cnpj_fundo,
    segmento,
    meses,
    ROUND(dy_acumulado::numeric * 100, 2)                               AS dy_acumulado_pct,
    ROUND((vpc_fim / vpc_inicio - 1)::numeric * 100, 2)                 AS variacao_vpc_pct,
    ROUND((dy_acumulado + vpc_fim / vpc_inicio - 1)::numeric * 100, 2)  AS retorno_total_aprox_pct,
    CASE
        WHEN vpc_fim / vpc_inicio - 1 < -0.05 THEN 'Alerta: cota caiu mais de 5%'
        WHEN vpc_fim / vpc_inicio - 1 < 0     THEN 'Atenção: cota em queda'
        ELSE 'Patrimônio preservado'
    END AS classificacao
FROM resumo
WHERE dy_acumulado >= 0.063          -- média de 0,7% a.m. nos 9 meses (mesmo corte da 06)
  AND amortizacao_acumulada = 0      -- exclui quem devolveu capital
ORDER BY variacao_vpc_pct ASC
LIMIT 15;
