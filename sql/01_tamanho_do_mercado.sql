-- =====================================================================
-- 01 · Tamanho do mercado no último mês disponível
-- Universo: fundos negociados em bolsa, público geral
-- Obs.: total_cotistas soma POSIÇÕES. Um investidor com 5 FIIs conta 5 vezes.
-- =====================================================================
SELECT
    COUNT(DISTINCT im.cnpj_fundo)                     AS total_fundos,
    SUM(im.total_cotistas)                            AS posicoes_cotistas,
    ROUND(SUM(im.patrimonio_liquido) / 1e9, 1)        AS patrimonio_bilhoes
FROM informe_mensal im
JOIN cadastro_fundo cf
    ON cf.cnpj_fundo = im.cnpj_fundo
   AND cf.data_referencia = im.data_referencia
WHERE im.data_referencia = (SELECT MAX(data_referencia) FROM informe_mensal)
  AND cf.negociado_bolsa = 'S'
  AND cf.publico_alvo = 'INVESTIDORES EM GERAL';
