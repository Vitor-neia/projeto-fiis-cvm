# Fundos Imobiliários: DY alto significa bom investimento?

Análise dos 380 fundos imobiliários (FIIs) negociados na bolsa brasileira e abertos ao público geral, com dados abertos da CVM tratados em **PostgreSQL** e apresentados num dashboard em **Power BI**.

![Aba Alertas do dashboard](img/03_alertas.png)

## Principais conclusões

- **Dividendo alto não garante bom retorno.** 29 fundos tiveram DY mediano de 0,90% ao mês, mas tiveram queda de mais de 5% no valor da cota. O retorno total mediano deles foi de **-0,9%** no período, contra **+9,8%** dos 33 pagadores consistentes, com DY mediano parecido (0,97% ao mês).
- **Os fundos de papel pagam mais e concentram tanto os destaques quanto os alertas.** Os segmentos "Outros" e "Multicategoria" (onde estão a maioria dos fundos de recebíveis e de fundos) têm os maiores DYs medianos (0,85% e 0,64% ao mês) e as maiores fatias de fundos em alerta. Shoppings e Escritórios são mais "regulares": 92,9% e 85,7% dos fundos não se destacam nem para o bem nem para o mal.
- **Vários dos fundos em alerta são fundos de fundos (FoF).** Eles registram as cotas que possuem a preço de mercado, então a cota cai quando o mercado de FIIs cai, mesmo sem problema na gestão.
- **O interesse do investidor pessoa física segue crescendo.** Só o FII Maxi Renda ganhou 181 mil cotistas entre janeiro e setembro de 2026 (+13%).

## Dashboard

| Aba | Pergunta que responde |
|---|---|
| **Visão Geral** | Como é o mercado de FIIs? Patrimônio por segmento e fundos que mais ganharam cotistas |
| **Dividendos** | Quem paga bem e com regularidade? DY por segmento, perfil dos fundos e ranking de pagadores consistentes |
| **Alertas** | DY alto significa bom investimento? DY × variação da cota, fundo a fundo |
| **Screener** | Ferramenta para filtrar os fundos por segmento, perfil, DY e patrimônio |

<p float="left">
  <img src="img/01_visao_geral.png" width="49%" />
  <img src="img/02_dividendos.png" width="49%" />
</p>
<p float="left">
  <img src="img/03_alertas.png" width="49%" />
  <img src="img/04_screener.png" width="49%" />
</p>

O arquivo do Power BI e a versão em PDF estão na pasta [`dashboard/`](dashboard/).

## Arquitetura

```
Portal de Dados Abertos da CVM          PostgreSQL                              Power BI
(Informe Mensal FII, CSV)      ──►   cadastro_fundo  ─┐                  ──►   4 abas
                                     informe_mensal  ─┴─► vw_screener_fiis      (Import)
```

- **Fonte:** [Portal de Dados Abertos da CVM](https://dados.cvm.gov.br/dataset/fii-doc-inf_mensal), Informe Mensal Estruturado dos FIIs, janeiro a setembro de 2026.
- **Modelagem:** duas tabelas ligadas pela chave composta `cnpj_fundo` + `data_referencia`.
- **Camada de análise:** a view `vw_screener_fiis` consolida um registro por fundo (DY médio, estabilidade, variação da cota, retorno total, crescimento de cotistas) e classifica cada fundo num perfil.

## Consultas SQL

| Arquivo | O que faz | Técnicas |
|---|---|---|
| [`00_criar_tabelas.sql`](sql/00_criar_tabelas.sql) | Cria as tabelas e carrega os CSVs da CVM | `COPY`, tabelas de apoio, conversão de tipos |
| [`01_tamanho_do_mercado.sql`](sql/01_tamanho_do_mercado.sql) | Fundos, cotistas e patrimônio no último mês | agregação, subconsulta |
| [`02_maiores_fundos.sql`](sql/02_maiores_fundos.sql) | Top 10 por patrimônio e participação no mercado | `SUM() OVER ()` |
| [`03_fundos_mais_populares.sql`](sql/03_fundos_mais_populares.sql) | Top 10 por número de cotistas | join por chave composta |
| [`04_crescimento_cotistas.sql`](sql/04_crescimento_cotistas.sql) | Quem mais ganhou cotistas no período | `FIRST_VALUE`, `LAST_VALUE`, `ROW_NUMBER` |
| [`05_dy_por_segmento.sql`](sql/05_dy_por_segmento.sql) | DY médio e mediano por segmento | `PERCENTILE_CONT` |
| [`06_dy_alto_estavel.sql`](sql/06_dy_alto_estavel.sql) | Ranking de DY alto e estável | `STDDEV`, coeficiente de variação, `RANK` |
| [`07_pagadores_corroem_patrimonio.sql`](sql/07_pagadores_corroem_patrimonio.sql) | Fundos que pagam bem mas perdem valor | janelas, `CASE`, retorno total |
| [`08_vw_screener_fiis.sql`](sql/08_vw_screener_fiis.sql) | View que alimenta o dashboard | `CREATE VIEW`, CTEs, `WINDOW` |

## Decisões de tratamento dos dados

- **Universo:** só fundos negociados em bolsa e abertos ao público geral, que é o que o investidor pessoa física consegue comprar.
- **Outliers de DY:** valores fora de 0% a 5% ao mês (há registros de até 1.019%) foram tratados como erro de preenchimento. Nas consultas por segmento eles são descartados; na view, viram `NULL` para não distorcer as médias sem quebrar a série do fundo.
- **Mediana em vez de média:** a mediana do DY por segmento é pouco afetada por valores extremos. As duas aparecem nas consultas para comparação.
- **Estabilidade pelo coeficiente de variação** (desvio-padrão ÷ média): mede a oscilação em relação ao que o fundo paga. Pelo desvio-padrão puro, um fundo que paga quase nada pareceria o mais estável.
- **Amortização:** fundos que devolveram capital aos cotistas ficam numa categoria própria. A cota deles cai porque o dinheiro foi para o investidor, não por perda.
- **Grupamentos e desdobramentos de cotas:** variações de cota acima de ±50% no período (há um caso de quase +10.000%) indicam mudança no número de cotas, não ganho ou perda real. Esses fundos ficam fora das abas Alertas e Screener.
- **Critérios dos perfis:**
  - *Destaque:* DY médio ≥ 0,7% ao mês (cerca de 8,7% ao ano), coeficiente de variação ≤ 0,25 e cota preservada.
  - *Alerta:* DY médio ≥ 0,7% ao mês e queda da cota maior que 5%.
  - *Histórico incompleto:* fundos sem informe em todos os meses do período.

## Limitações

- **O DY da CVM é calculado sobre o valor patrimonial da cota, não sobre o preço de mercado.** Quem compra a cota na bolsa acima do valor patrimonial recebe um DY menor do que o mostrado.
- **Parte dos fundos não preenche o DY no informe da CVM.** 98 dos 380 fundos (26%) informam DY = 0 em todos os meses, mesmo pagando rendimentos (ex.: vários fundos de CRI). Isso puxa para baixo as medianas por segmento, principalmente em Residencial e Multicategoria. A análise de alertas e destaques não é afetada, porque esses fundos não entram em nenhum dos dois grupos.
- **O retorno total é aproximado** (dividendos somados + variação da cota patrimonial), sem reinvestimento nem preço de mercado.
- **Só 9 meses de dados** (jan–set/2026): as conclusões valem para esse período.
- **Os critérios de perfil são escolhas do autor.** Outros cortes mudariam a quantidade de fundos em cada grupo.
- **A classificação de segmento da CVM é genérica:** "Multicategoria" e "Outros" reúnem fundos muito diferentes entre si.

## Como reproduzir

1. Baixe os dados da CVM seguindo as instruções em [`dados/LEIAME.md`](dados/LEIAME.md).
2. No PostgreSQL, ajuste os caminhos dos arquivos e rode `sql/00_criar_tabelas.sql`.
3. Rode `sql/08_vw_screener_fiis.sql` para criar a view.
4. As consultas 01 a 07 podem ser rodadas em qualquer ordem.
5. Abra `dashboard/projeto_fundos_imobiliarios.pbix` no Power BI Desktop e atualize a conexão com o seu banco (*Página Inicial → Transformar dados → Configurações da fonte de dados*).

## Próximos passos

- Automatizar a coleta com um script Python usando a API do portal da CVM (CKAN).
- Ampliar o histórico para 2023–2026.
- Incluir cotações de mercado para calcular P/VP e o DY sobre o preço.

## Autor

**Vitor Augusto Neias** · Estudante de Tecnologia em Ciência de Dados (Fatec Ourinhos)

[Portfólio](https://vitorneiadata.com.br) · [GitHub](https://github.com/Vitor-neia) · vitoraugustoneias@gmail.com
