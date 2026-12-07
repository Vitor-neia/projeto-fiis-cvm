-- =====================================================================
-- 08 · View consolidada que alimenta o dashboard (uma linha por fundo)
-- Classifica cada fundo em: Destaque, Alerta, Amortizou, Histórico incompleto ou Regular.
-- DY fora de 0% a 5% ao mês vira NULL (não entra nas médias, mas a linha continua na série).
-- =====================================================================
DROP VIEW IF EXISTS vw_screener_fiis;

CREATE OR REPLACE VIEW vw_screener_fiis AS
WITH total_meses AS (
    SELECT COUNT(DISTINCT data_referencia) AS qtd FROM informe_mensal
),
serie_base AS (
    SELECT
        im.cnpj_fundo,
        cf.nome_fundo,
        cf.segmento,
        cf.publico_alvo,
        im.data_referencia,
        im.total_cotistas,
        im.patrimonio_liquido,
        CASE WHEN im.dividend_yield BETWEEN 0 AND 0.05 THEN im.dividend_yield END AS dividend_yield,
        COALESCE(im.amortizacao, 0) AS amortizacao,
        im.patrimonio_liquido / NULLIF(im.cotas_emitidas, 0) AS vpc
    FROM informe_mensal im
    JOIN cadastro_fundo cf
        ON cf.cnpj_fundo = im.cnpj_fundo
        AND cf.data_referencia = im.data_referencia
    WHERE cf.negociado_bolsa = 'S'
      AND im.patrimonio_liquido > 0
      AND im.cotas_emitidas > 0
),
metricas_consolidadas AS (
    SELECT DISTINCT
        cnpj_fundo,
        LAST_VALUE(nome_fundo)         OVER w AS nome_fundo,
        LAST_VALUE(segmento)           OVER w AS segmento,
        LAST_VALUE(publico_alvo)       OVER w AS publico_alvo,
        LAST_VALUE(data_referencia)    OVER w AS ultima_data_referencia,
        COUNT(*)                       OVER p AS meses_historico,
        FIRST_VALUE(total_cotistas)    OVER w AS cotistas_inicio,
        LAST_VALUE(total_cotistas)     OVER w AS cotistas_atual,
        LAST_VALUE(patrimonio_liquido) OVER w AS patrimonio_liquido_atual,
        AVG(dividend_yield)            OVER p AS dy_medio_mensal,
        STDDEV(dividend_yield)         OVER p AS dy_desvio_padrao,
        SUM(dividend_yield)            OVER p AS dy_acumulado,
        SUM(amortizacao)               OVER p AS amortizacao_acumulada,
        FIRST_VALUE(vpc)               OVER w AS vpc_inicio,
        LAST_VALUE(vpc)                OVER w AS vpc_atual
    FROM serie_base
    WINDOW
        p AS (PARTITION BY cnpj_fundo),
        w AS (PARTITION BY cnpj_fundo
              ORDER BY data_referencia
              ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
)
SELECT
    m.cnpj_fundo,
    m.nome_fundo,
    m.segmento,
    m.publico_alvo,
    m.ultima_data_referencia,
    m.meses_historico,
    m.cotistas_atual,
    (m.cotistas_atual - m.cotistas_inicio) AS saldo_novos_cotistas,
    ROUND(100.0 * (m.cotistas_atual - m.cotistas_inicio) / NULLIF(m.cotistas_inicio, 0), 1) AS crescimento_cotistas_pct,
    ROUND(m.patrimonio_liquido_atual::numeric / 1000000, 2) AS pl_milhoes,
    ROUND(m.dy_medio_mensal::numeric * 100, 2) AS dy_medio_mensal_pct,
    ROUND(m.dy_desvio_padrao::numeric * 100, 2) AS dy_volatilidade_pct,
    ROUND((m.dy_desvio_padrao / NULLIF(m.dy_medio_mensal, 0))::numeric, 2) AS coef_variacao_dy,
    ROUND(m.amortizacao_acumulada::numeric * 100, 2) AS amortizacao_acumulada_pct,
    ROUND(m.vpc_inicio::numeric, 2) AS vpc_inicio,
    ROUND(m.vpc_atual::numeric, 2) AS vpc_atual,
    ROUND((100.0 * (m.vpc_atual - m.vpc_inicio) / NULLIF(m.vpc_inicio, 0))::numeric, 1) AS variacao_vpc_pct,
    ROUND(((m.dy_acumulado * 100) + (100.0 * (m.vpc_atual - m.vpc_inicio) / NULLIF(m.vpc_inicio, 0)))::numeric, 1) AS retorno_total_estimado_pct,
    CASE
        WHEN m.meses_historico < t.qtd THEN 'Histórico incompleto'
        WHEN m.amortizacao_acumulada > 0 THEN 'Amortizou cotas no período'
        WHEN m.dy_medio_mensal >= 0.007 AND m.vpc_atual < m.vpc_inicio * 0.95 THEN 'Alerta: DY alto com queda patrimonial'
        WHEN m.dy_medio_mensal >= 0.007
         AND m.dy_desvio_padrao / NULLIF(m.dy_medio_mensal, 0) <= 0.25
         AND m.vpc_atual >= m.vpc_inicio THEN 'Destaque: pagador consistente'
        ELSE 'Regular'
    END AS perfil_fundo
FROM metricas_consolidadas m
CROSS JOIN total_meses t;
