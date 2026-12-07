-- =====================================================================
-- 04 · Fundos que mais ganharam cotistas entre o primeiro e o último mês
-- Corte de 10 mil cotistas no início para fundos minúsculos não dominarem o ranking
-- =====================================================================
WITH serie AS (
    SELECT
        im.cnpj_fundo,
        cf.nome_fundo,
        im.data_referencia,
        im.total_cotistas
    FROM informe_mensal im
    JOIN cadastro_fundo cf
        ON cf.cnpj_fundo = im.cnpj_fundo
       AND cf.data_referencia = im.data_referencia
    WHERE cf.negociado_bolsa = 'S'
      AND cf.publico_alvo = 'INVESTIDORES EM GERAL'
),
calc AS (
    SELECT
        cnpj_fundo,
        LAST_VALUE(nome_fundo)      OVER w AS nome_fundo,
        FIRST_VALUE(total_cotistas) OVER w AS cotistas_inicio,
        LAST_VALUE(total_cotistas)  OVER w AS cotistas_fim,
        ROW_NUMBER() OVER (PARTITION BY cnpj_fundo ORDER BY data_referencia DESC) AS rn
    FROM serie
    WINDOW w AS (PARTITION BY cnpj_fundo ORDER BY data_referencia
                 ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
)
SELECT
    nome_fundo,
    cnpj_fundo,
    cotistas_inicio,
    cotistas_fim,
    cotistas_fim - cotistas_inicio AS novos_cotistas,
    ROUND(100.0 * (cotistas_fim - cotistas_inicio) / NULLIF(cotistas_inicio, 0), 1) AS crescimento_pct
FROM calc
WHERE rn = 1
  AND cotistas_inicio >= 10000
ORDER BY novos_cotistas DESC
LIMIT 10;
