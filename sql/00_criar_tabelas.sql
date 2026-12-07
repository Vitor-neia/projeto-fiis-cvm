-- =====================================================================
-- 00 · Criação das tabelas e carga dos dados da CVM
-- Fonte: Portal de Dados Abertos da CVM · FII: Informe Mensal Estruturado
-- Arquivos usados: inf_mensal_fii_geral_2026.csv e inf_mensal_fii_complemento_2026.csv
-- (separador ";" e codificação LATIN1)
-- =====================================================================

DROP VIEW  IF EXISTS vw_screener_fiis;
DROP TABLE IF EXISTS informe_mensal;
DROP TABLE IF EXISTS cadastro_fundo;

-- ---------------------------------------------------------------------
-- Tabela 1: cadastro do fundo (um registro por fundo por mês)
-- ---------------------------------------------------------------------
CREATE TABLE cadastro_fundo (
    tipo_fundo                VARCHAR(50),
    cnpj_fundo                VARCHAR(20),
    data_referencia           DATE,
    versao                    INTEGER,
    data_entrega              DATE,
    nome_fundo                TEXT,
    data_funcionamento        DATE,
    publico_alvo              TEXT,
    codigo_isin               VARCHAR(20),
    quantidade_cotas          NUMERIC,
    fundo_exclusivo           CHAR(1),
    cotistas_vinculo_familiar CHAR(1),
    mandato                   TEXT,
    segmento                  TEXT,
    tipo_gestao               TEXT,
    prazo_duracao             TEXT,
    data_prazo_duracao        DATE,
    encerramento_exercicio    TEXT,
    negociado_bolsa           CHAR(1),
    negociado_mbo             CHAR(1),
    negociado_mb              CHAR(1),
    administradora_bvmf       CHAR(1),
    administradora_cetip      CHAR(1),
    nome_administrador        TEXT,
    cnpj_administrador        TEXT,
    logradouro                TEXT,
    numero                    TEXT,
    complemento               TEXT,
    bairro                    TEXT,
    cidade                    TEXT,
    estado                    TEXT,
    cep                       TEXT,
    telefone1                 TEXT,
    telefone2                 TEXT,
    telefone3                 TEXT,
    site                      TEXT,
    email                     TEXT,
    PRIMARY KEY (cnpj_fundo, data_referencia)
);

-- ---------------------------------------------------------------------
-- Tabela 2: números do mês (patrimônio, cotistas, DY, rentabilidade)
-- ---------------------------------------------------------------------
CREATE TABLE informe_mensal (
    cnpj_fundo                     VARCHAR(20),
    data_referencia                DATE,
    versao                         INTEGER,
    data_info_cotistas             DATE,
    total_cotistas                 INTEGER,
    cotistas_pf                    INTEGER,
    cotistas_pj_nao_financeira     INTEGER,
    cotistas_banco                 INTEGER,
    cotistas_corretora             INTEGER,
    cotistas_outras_pj_financeiras INTEGER,
    cotistas_nao_residentes        INTEGER,
    cotistas_previdencia_aberta    INTEGER,
    cotistas_previdencia_fechada   INTEGER,
    cotistas_rpps                  INTEGER,
    cotistas_seguradoras           INTEGER,
    cotistas_capitalizacao         INTEGER,
    cotistas_fii                   INTEGER,
    cotistas_outros_fundos         INTEGER,
    cotistas_distribuidores        INTEGER,
    cotistas_outros                INTEGER,
    valor_ativo                    NUMERIC,
    patrimonio_liquido             NUMERIC,
    cotas_emitidas                 NUMERIC,
    valor_patrimonial_cota         NUMERIC,
    taxa_administracao             NUMERIC,
    taxa_custodia                  NUMERIC,
    rentabilidade_efetiva          NUMERIC,
    rentabilidade_patrimonial      NUMERIC,
    dividend_yield                 NUMERIC,
    amortizacao                    NUMERIC,
    PRIMARY KEY (cnpj_fundo, data_referencia)
);

-- ---------------------------------------------------------------------
-- Carga: os CSVs da CVM entram primeiro em tabelas de apoio (tudo texto)
-- e depois são convertidos para os tipos certos.
-- Ajuste os caminhos abaixo para onde você salvou os arquivos.
-- No pgAdmin, se o COPY der erro de permissão, use \copy no psql
-- ou a opção Import/Export Data da tabela.
-- ---------------------------------------------------------------------
CREATE TEMP TABLE stg_geral (
    tipo_fundo_classe TEXT, cnpj_fundo_classe TEXT, data_referencia TEXT, versao TEXT,
    data_entrega TEXT, nome_fundo_classe TEXT, data_funcionamento TEXT, publico_alvo TEXT,
    codigo_isin TEXT, quantidade_cotas_emitidas TEXT, fundo_exclusivo TEXT,
    cotistas_vinculo_familiar TEXT, mandato TEXT, segmento_atuacao TEXT, tipo_gestao TEXT,
    prazo_duracao TEXT, data_prazo_duracao TEXT, encerramento_exercicio_social TEXT,
    mercado_negociacao_bolsa TEXT, mercado_negociacao_mbo TEXT, mercado_negociacao_mb TEXT,
    entidade_administradora_bvmf TEXT, entidade_administradora_cetip TEXT,
    nome_administrador TEXT, cnpj_administrador TEXT, logradouro TEXT, numero TEXT,
    complemento TEXT, bairro TEXT, cidade TEXT, estado TEXT, cep TEXT, telefone1 TEXT,
    telefone2 TEXT, telefone3 TEXT, site TEXT, email TEXT
);

CREATE TEMP TABLE stg_complemento (
    cnpj_fundo_classe TEXT, data_referencia TEXT, versao TEXT, data_informacao_numero_cotistas TEXT,
    total_numero_cotistas TEXT, cotistas_pf TEXT, cotistas_pj_nao_financeira TEXT,
    cotistas_banco TEXT, cotistas_corretora TEXT, cotistas_outras_pj_financeiras TEXT,
    cotistas_nao_residentes TEXT, cotistas_previdencia_aberta TEXT,
    cotistas_previdencia_fechada TEXT, cotistas_rpps TEXT, cotistas_seguradoras TEXT,
    cotistas_capitalizacao TEXT, cotistas_fii TEXT, cotistas_outros_fundos TEXT,
    cotistas_distribuidores TEXT, cotistas_outros TEXT, valor_ativo TEXT,
    patrimonio_liquido TEXT, cotas_emitidas TEXT, valor_patrimonial_cotas TEXT,
    taxa_administracao TEXT, taxa_custodia TEXT, rentabilidade_efetiva TEXT,
    rentabilidade_patrimonial TEXT, dividend_yield TEXT, amortizacao TEXT
);

COPY stg_geral       FROM 'C:/dados_cvm/inf_mensal_fii_geral_2026.csv'
    WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'LATIN1');
COPY stg_complemento FROM 'C:/dados_cvm/inf_mensal_fii_complemento_2026.csv'
    WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'LATIN1');

INSERT INTO cadastro_fundo
SELECT
    tipo_fundo_classe,
    cnpj_fundo_classe,
    data_referencia::DATE,
    versao::INTEGER,
    NULLIF(data_entrega, '')::DATE,
    nome_fundo_classe,
    NULLIF(data_funcionamento, '')::DATE,
    publico_alvo,
    codigo_isin,
    NULLIF(quantidade_cotas_emitidas, '')::NUMERIC,
    fundo_exclusivo,
    cotistas_vinculo_familiar,
    NULLIF(mandato, ''),
    NULLIF(segmento_atuacao, ''),
    NULLIF(tipo_gestao, ''),
    prazo_duracao,
    NULLIF(data_prazo_duracao, '')::DATE,
    encerramento_exercicio_social,
    mercado_negociacao_bolsa,
    mercado_negociacao_mbo,
    mercado_negociacao_mb,
    entidade_administradora_bvmf,
    entidade_administradora_cetip,
    nome_administrador,
    cnpj_administrador,
    logradouro, numero, complemento, bairro, cidade, estado, cep,
    telefone1, telefone2, telefone3, site, email
FROM stg_geral;

INSERT INTO informe_mensal
SELECT
    cnpj_fundo_classe,
    data_referencia::DATE,
    versao::INTEGER,
    NULLIF(data_informacao_numero_cotistas, '')::DATE,
    NULLIF(total_numero_cotistas, '')::INTEGER,
    NULLIF(cotistas_pf, '')::INTEGER,
    NULLIF(cotistas_pj_nao_financeira, '')::INTEGER,
    NULLIF(cotistas_banco, '')::INTEGER,
    NULLIF(cotistas_corretora, '')::INTEGER,
    NULLIF(cotistas_outras_pj_financeiras, '')::INTEGER,
    NULLIF(cotistas_nao_residentes, '')::INTEGER,
    NULLIF(cotistas_previdencia_aberta, '')::INTEGER,
    NULLIF(cotistas_previdencia_fechada, '')::INTEGER,
    NULLIF(cotistas_rpps, '')::INTEGER,
    NULLIF(cotistas_seguradoras, '')::INTEGER,
    NULLIF(cotistas_capitalizacao, '')::INTEGER,
    NULLIF(cotistas_fii, '')::INTEGER,
    NULLIF(cotistas_outros_fundos, '')::INTEGER,
    NULLIF(cotistas_distribuidores, '')::INTEGER,
    NULLIF(cotistas_outros, '')::INTEGER,
    NULLIF(valor_ativo, '')::NUMERIC,
    NULLIF(patrimonio_liquido, '')::NUMERIC,
    NULLIF(cotas_emitidas, '')::NUMERIC,
    NULLIF(valor_patrimonial_cotas, '')::NUMERIC,
    NULLIF(taxa_administracao, '')::NUMERIC,
    NULLIF(taxa_custodia, '')::NUMERIC,
    NULLIF(rentabilidade_efetiva, '')::NUMERIC,
    NULLIF(rentabilidade_patrimonial, '')::NUMERIC,
    NULLIF(dividend_yield, '')::NUMERIC,
    NULLIF(amortizacao, '')::NUMERIC
FROM stg_complemento;

-- Conferência rápida
SELECT 'cadastro_fundo' AS tabela, COUNT(*) AS linhas FROM cadastro_fundo
UNION ALL
SELECT 'informe_mensal', COUNT(*) FROM informe_mensal;
