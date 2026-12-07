-- =====================================================================
-- 06 · Fundos com DY alto e estável
-- Estabilidade medida pelo coeficiente de variação (desvio ÷ média):
-- mede a oscilação em relação ao que o fundo paga, então um fundo que
-- paga quase nada não aparece como "estável".
-- =====================================================================
WITH base_dy AS (
    SELECT
        im.cnpj_fundo,
        cf.nome_fundo,
        cf.segmento,
        im.data_referencia,
        im.dividend_yield
    FROM informe_mensal im
    JOIN cadastro_fundo cf
        ON cf.cnpj_fundo = im.cnpj_fundo
       AND cf.data_referencia = im.data_referencia
    WHERE cf.negociado_bolsa = 'S'
      AND cf.publico_alvo = 'INVESTIDORES EM GERAL'
      AND im.dividend_yield BETWEEN 0 AND 0.05
),
estatisticas_fundo AS (
    SELECT
        cnpj_fundo,
        MAX(nome_fundo) AS nome_fundo,
        MAX(segmento)   AS segmento,
        COUNT(*)        AS meses_historico,
        AVG(dividend_yield)    AS dy_medio,
        STDDEV(dividend_yield) AS dy_desvio_padrao,
        STDDEV(dividend_yield) / NULLIF(AVG(dividend_yield), 0) AS coef_variacao
    FROM base_dy
    GROUP BY cnpj_fundo
    HAVING COUNT(*) = (SELECT COUNT(DISTINCT data_referencia) FROM informe_mensal)  -- todos os meses
       AND AVG(dividend_yield) >= 0.007                                             -- DY mínimo de 0,7% a.m.
),
ranking AS (
    SELECT
        *,
        RANK() OVER (ORDER BY dy_medio DESC)     AS pos_retorno,
        RANK() OVER (ORDER BY coef_variacao ASC) AS pos_estabilidade
    FROM estatisticas_fundo
)
SELECT
    nome_fundo,
    cnpj_fundo,
    segmento,
    meses_historico,
    ROUND(dy_medio::numeric * 100, 2)         AS dy_medio_pct,
    ROUND(dy_desvio_padrao::numeric * 100, 2) AS volatilidade_dy_pct,
    ROUND(coef_variacao::numeric, 2)          AS coef_variacao,
    pos_retorno,
    pos_estabilidade,
    pos_retorno + pos_estabilidade            AS pontuacao_final
FROM ranking
ORDER BY pontuacao_final ASC, dy_medio DESC
LIMIT 15;
