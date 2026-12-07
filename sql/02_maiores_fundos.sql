-- =====================================================================
-- 02 · Os 10 maiores fundos por patrimônio e sua fatia do mercado
-- Universo: fundos negociados em bolsa, público geral, último mês
-- =====================================================================
WITH ultimo_mes AS (
    SELECT
        cf.nome_fundo,
        im.patrimonio_liquido
    FROM informe_mensal im
    JOIN cadastro_fundo cf
        ON cf.cnpj_fundo = im.cnpj_fundo
       AND cf.data_referencia = im.data_referencia
    WHERE im.data_referencia = (SELECT MAX(data_referencia) FROM informe_mensal)
      AND cf.negociado_bolsa = 'S'
      AND cf.publico_alvo = 'INVESTIDORES EM GERAL'
)
SELECT
    nome_fundo,
    ROUND(patrimonio_liquido / 1e9, 2)                                        AS patrimonio_bilhoes,
    ROUND(100.0 * patrimonio_liquido / SUM(patrimonio_liquido) OVER (), 2)   AS participacao_pct
FROM ultimo_mes
ORDER BY patrimonio_liquido DESC
LIMIT 10;
