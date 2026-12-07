--Fundos com mais cotistas, negociados na bolsa
SELECT cf.nome_fundo,
       im.cnpj_fundo,
       im.total_cotistas
FROM informe_mensal im
JOIN cadastro_fundo cf
  ON cf.cnpj_fundo      = im.cnpj_fundo
 AND cf.data_referencia = im.data_referencia
WHERE im.data_referencia = (SELECT MAX(data_referencia) FROM informe_mensal)
  AND cf.negociado_bolsa = 'S'
ORDER BY im.total_cotistas DESC
LIMIT 10;