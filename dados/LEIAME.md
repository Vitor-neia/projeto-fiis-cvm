# Dados

Os arquivos de dados não ficam no repositório por causa do tamanho. Eles são públicos e podem ser baixados direto da CVM.

## Onde baixar

- **Página do conjunto de dados:** [FII: Documentos: Informe Mensal Estruturado](https://dados.cvm.gov.br/dataset/fii-doc-inf_mensal)
- **Arquivo usado (2026):** https://dados.cvm.gov.br/dados/FII/DOC/INF_MENSAL/DADOS/inf_mensal_fii_2026.zip
- **Dicionário de dados:** https://dados.cvm.gov.br/dados/FII/DOC/INF_MENSAL/META/meta_inf_mensal_fii.zip

## Arquivos usados do ZIP

| Arquivo | Tabela no banco | Conteúdo |
|---|---|---|
| `inf_mensal_fii_geral_2026.csv` | `cadastro_fundo` | Cadastro do fundo: nome, segmento, público-alvo, administrador, se é negociado em bolsa |
| `inf_mensal_fii_complemento_2026.csv` | `informe_mensal` | Números do mês: patrimônio, cotistas por tipo, valor da cota, DY, rentabilidade |

O ZIP também traz o arquivo `inf_mensal_fii_ativo_passivo_2026.csv`, que não foi usado neste projeto.

## Formato

- Separador: `;`
- Codificação: `LATIN1` (ISO-8859-1)
- Percentuais em decimal: `0.0065` = 0,65%
- Período analisado: janeiro a setembro de 2026 (versão baixada em dezembro de 2026)

Depois de baixar e descompactar, ajuste os caminhos em `sql/00_criar_tabelas.sql` e rode o script.
