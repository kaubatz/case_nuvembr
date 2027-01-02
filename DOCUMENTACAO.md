# Pipeline NuvemBR: CSV → DuckDB → dbt → Airflow

Registro de como o projeto foi construído com o Claude Code: prompts, resultados, arquivos e como refazer. Construído em 01/01/2027.

## 1. Visão geral

```
case_nuvembr/00dados/*.csv
  → receber_csv      identifica, guarda o original e registra metadados
  → validar_csv      aponta problemas de qualidade
  → carregar_raw     schema raw: cópia fiel, tudo texto
  → dbt_staging      schema stg: tipos, datas, correções
  → dbt_intermediate schema intermediate: cruzamentos e regras de negócio
  → dbt_marts        schema marts: dimensões, fatos e KPIs
```

O Airflow executa essas seis etapas em ordem, no DAG `nuvembr`. O banco é o arquivo `nuvembr.duckdb`.

As regras de negócio vêm do case original em SQL Server (`case_nuvembr/`), que também serviu de gabarito para conferir os números.

## 2. Prompts usados e resultados

Os prompts estão como foram digitados.

| # | Prompt | Resultado |
|---|---|---|
| 1 | `python para ler o csv das pasta 00dados` | `ler_csv.py`, primeira versão com DuckDB |
| 2 | `use o pandas` | `ler_csv.py` reescrito com pandas |
| 3 | `insta;ar pandas` | Ambiente virtual `.venv` com pandas |
| 4 | `é o python3` | Orientação: ativar o `.venv` e usar `python3` |
| 5 | `rodar com f5` | `.vscode/launch.json` |
| 6 | `Recebe o CSV, identifica o arquivo, registra metadados e salva o arquivo original.` | `receber_csv.py`; 7 arquivos recebidos |
| 7 | `Data quality Valida colunas, tipos, encoding, campos obrigatórios, duplicidades e integridade.` | `validar_csv.py`; 317 problemas encontrados |
| 8 | `Carrega os dados brutos para uma tabela RAW no duckdb` | `carregar_raw.py`; 7 tabelas no schema `raw` |
| 9 | `organizar os arquivos py dentro de uma pasta` | Scripts movidos para `ingestao/` |
| 10 | `agora implementar 4. dbt — Staging` / `Padroniza nomes, tipos, datas, valores e normaliza os dados.` | 7 views no schema `stg`, testadas em uma cópia do banco |
| 11 | `pode usar a base certa para inserir` | Staging criada no `nuvembr.duckdb` |
| 12 | `5. dbt — Intermediate` | 6 views no schema `intermediate` |
| 13 | `6. dbt — Marts` | 9 tabelas e 5 views no schema `marts` |
| 14 | `agora englobar todo processo dentro de um ariflow` | DAG `nuvembr` e `airflow/iniciar.sh` |
| 15 | `rodar o air flow` | Servidor local em http://localhost:8080 |
| 16 | `usuário e senha` | Consulta ao login local (ver seção 5) |
| 17 | `dentro desse air flow, se eu precisar configurar um nova dag como deve ser feita?` | Explicação resumida na seção 7 |
| 18 | `criar um .md documentando quais prompts usados, os resultados e passo a passo explicativo, listar arquivos, demonstrar como refazer` | Este documento |

O texto do prompt 10 foi enviado uma segunda vez, depois do 11, e interrompido; nada mudou.

## 3. Passo a passo explicado

### 3.1 Receber (`ingestao/receber_csv.py`)
- Identifica o tipo pelo **cabeçalho**, não pelo nome do arquivo. Cabeçalho desconhecido é recusado.
- Guarda o original, sem alterações, em `recebidos/<tipo>/`.
- Registra nome, tipo, data, tamanho, linhas, colunas e hash SHA-256 em `recebidos/metadados.jsonl`.
- O mesmo conteúdo não é recebido duas vezes.

### 3.2 Validar (`ingestao/validar_csv.py`)
Valida o último arquivo recebido de cada tipo. Não corrige nada; detalha cada problema em `recebidos/qualidade.csv`.

| Arquivo | Problema | Qtd. | Código no case |
|---|---|---|---|
| `consumo_diario` | Linhas duplicadas | 298 | DQ-01 |
| `faturas` | Líquido diferente de bruto − créditos | 11 | DQ-04 |
| `billing_contas` | `cliente_id` vazio | 6 | DQ-05 |
| `billing_contas` | CNPJ com pontos | 2 | DQ-05 |

Só arquivo ausente ou vazio, encoding e colunas erradas **impedem a carga**. Os problemas acima seguem adiante porque a staging os trata.

### 3.3 Carregar a raw (`ingestao/carregar_raw.py`)
Recria as 7 tabelas com tudo em texto. É uma transação só: se um arquivo falhar, a carga anterior continua inteira.

| Tabela | Linhas |
|---|---|
| `raw.billing_contas` | 93 |
| `raw.consumo_diario` | 91.396 |
| `raw.creditos` | 80 |
| `raw.crm_clientes` | 90 |
| `raw.crm_segmento_historico` | 98 |
| `raw.faturas` | 785 |
| `raw.tickets` | 371 |

### 3.4 Staging (`dbt_nuvembr/models/staging/`)
Uma view por tabela. Além de converter tipos:
- remove as 298 linhas duplicadas do consumo (ficam 91.098);
- converte TB-dia para GB-dia (× 1024) e calcula a receita;
- recalcula o líquido das faturas;
- recupera pelo CNPJ o cliente das 6 contas vazias;
- passa a abertura dos tickets de UTC para UTC−3.

### 3.5 Intermediate (`dbt_nuvembr/models/intermediate/`)
Cruza as tabelas: associa cliente e segmento da época a cada evento, marca anomalias, compara o consumo medido com o faturado e monta a base de churn e NRR.

### 3.6 Marts (`dbt_nuvembr/models/marts/`)
Modelo estrela para consumo em BI.
- **Dimensões:** `dim_data`, `dim_cliente`, `dim_conta`, `dim_produto`
- **Fatos:** `fato_consumo_diario`, `fato_fatura`, `fato_credito`, `fato_ticket`, `fato_conciliacao_mensal`
- **Métricas:** `vw_kpis_mensais`, `vw_receita_mensal`, `vw_cliente_mes`, `vw_concentracao_clientes`, `vw_suporte_mensal`

### 3.7 Orquestração (`airflow/dags/nuvembr.py`)
Seis tarefas em sequência, com uma nova tentativa após 1 minuto. As tarefas de dbt também rodam os testes: se um falhar, as camadas seguintes não executam.

## 4. Resultados finais

| Indicador | Case original | Este pipeline |
|---|---|---|
| Receita líquida do período | R$ 16.516.892,94 | R$ 16.516.892,94 |
| Receita líquida em outubro | R$ 2,50 mi | R$ 2.496.143,52 |
| NRR de outubro | 124% | 123,6% |
| Clientes ativos em outubro | 81 | 81 |
| Clientes que saíram no período | 9 | 9 |
| Inadimplência | R$ 555,9 mil | R$ 555.936,11 |
| Receita não faturada | R$ 102.771,02 | R$ 102.771,03 |
| Peso dos 10 maiores clientes | 58% | 57,8% |

A diferença de 1 centavo na receita não faturada não teve a causa identificada.

**Testes:** 138 no dbt e 5 nos scripts Python, todos passando.

## 5. Como refazer

Os comandos são para macOS e partem da raiz do projeto. O Airflow pede Python 3.11 (`brew install python@3.11`); o restante foi feito com o 3.14.

### 5.1 Instalar
```bash
# scripts e dbt
python3 -m venv .venv
.venv/bin/python3 -m pip install "pandas==3.1.2" "duckdb==2.0.1" "dbt-core==1.12.8" "dbt-duckdb==1.12.0"

# Airflow, em ambiente separado para não conflitar com o dbt
python3.11 -m venv .venv-airflow
.venv-airflow/bin/python -m pip install "apache-airflow==3.4.1" \
  --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-3.4.1/constraints-3.11.txt"
```

### 5.2 Rodar sem o Airflow
```bash
.venv/bin/python3 ingestao/receber_csv.py
.venv/bin/python3 ingestao/validar_csv.py
.venv/bin/python3 ingestao/carregar_raw.py
(cd dbt_nuvembr && ../.venv/bin/dbt build)
```

O dbt deve terminar com `PASS=165 ... ERROR=0` (27 models + 138 testes).

### 5.3 Rodar com o Airflow
```bash
./airflow/iniciar.sh
```

1. Abra http://localhost:8080.
2. Entre com o usuário `admin`. A senha é gerada na primeira execução, em `airflow/simple_auth_manager_passwords.json.generated`.
3. Ative o DAG `nuvembr` e clique em **Trigger**.

`Ctrl+C` no terminal encerra o servidor.

### 5.4 Conferir
```bash
.venv/bin/python3 -m unittest discover -s ingestao
.venv/bin/python3 -c "
import duckdb
con = duckdb.connect('nuvembr.duckdb', read_only=True)
con.sql('SELECT competencia, receita_liquida, clientes_ativos, nrr FROM marts.vw_kpis_mensais ORDER BY 1').show()"
```

### 5.5 Recomeçar do zero
Os itens abaixo são gerados e podem ser recriados pelos passos acima. Apagar `recebidos/` também apaga o histórico de recebimentos.
```bash
rm -rf recebidos nuvembr.duckdb
```

## 6. Arquivos

### Criados
```
estudos-dbt/
├── DOCUMENTACAO.md
├── .vscode/launch.json            F5 com o Python do .venv
├── ingestao/
│   ├── ler_csv.py                 leitura simples com pandas (fora do pipeline)
│   ├── receber_csv.py
│   ├── validar_csv.py
│   ├── carregar_raw.py
│   ├── test_receber_csv.py
│   ├── test_validar_csv.py
│   └── test_carregar_raw.py
├── dbt_nuvembr/
│   ├── dbt_project.yml            schemas e materialização por camada
│   ├── profiles.yml               caminho do banco
│   ├── macros/
│   │   ├── data_key.sql           chave de data aaaammdd
│   │   └── generate_schema_name.sql
│   ├── models/
│   │   ├── staging/               7 models, _sources.yml e _staging.yml
│   │   ├── intermediate/          6 models e _intermediate.yml
│   │   └── marts/                 9 models e _marts.yml
│   │       └── metricas/          5 models e _metricas.yml
│   └── tests/                     7 testes de regra de negócio
└── airflow/
    ├── iniciar.sh                 sobe o Airflow
    └── dags/nuvembr.py            o pipeline
```

### Gerados ao executar
| Item | Conteúdo |
|---|---|
| `recebidos/` | Originais, `metadados.jsonl` e `qualidade.csv` |
| `nuvembr.duckdb` | Banco com as quatro camadas |
| `dbt_nuvembr/target/`, `dbt_nuvembr/logs/` | Saída do dbt |
| `airflow/airflow.db`, `airflow.cfg`, `logs/` e arquivo de senha | Estado do Airflow |
| `.venv/`, `.venv-airflow/` | Ambientes virtuais |

`case_nuvembr/` já existia e não foi alterado.

## 7. Adaptar

- **Dados novos:** substitua os CSVs em `case_nuvembr/00dados` e rode o pipeline. Cada arquivo deve vir completo, porque a raw é recriada com o mais recente de cada tipo.
- **Coluna ou arquivo novo:** ajuste `LAYOUTS` em `receber_csv.py`, as regras em `validar_csv.py` e os models do dbt.
- **Agendar:** troque `schedule=None` em `airflow/dags/nuvembr.py`, por exemplo por `"0 6 * * *"` (6h em UTC, 3h em Brasília).
- **Novo DAG:** crie um `.py` em `airflow/dags/`, confira com `./airflow/iniciar.sh dags list-import-errors` e ative na tela. Se ele gravar no mesmo banco, use um pool de 1 slot nos dois DAGs.

## 8. Problemas comuns

| Sintoma | Solução |
|---|---|
| `Could not set lock on file ... nuvembr.duckdb` | Desconecte o banco no DBeaver ou em outro programa |
| `No module named 'pandas'` ou `'duckdb'` | Use `.venv/bin/python3` |
| `Nenhum arquivo recebido` | Rode antes o `receber_csv.py` |
| `ERRO ...: layout desconhecido` | O cabeçalho do CSV mudou; veja `LAYOUTS` |
| Porta 8080 ocupada | Já há um Airflow ou outro programa nela |
| Marts desatualizados após nova carga | Rode o `dbt build`; dimensões e fatos são tabelas gravadas |

## 9. Limitações

- O calendário (`dim_data`) vai até 31/12/2026. Dados de 2027 fazem os testes falharem até ele ser ampliado.
- As chaves `_sk` podem mudar a cada execução; fora do banco, use `cliente_id`, `conta_id` e `produto`.
- O painel do Power BI continua ligado ao SQL Server; a conexão com o DuckDB não foi testada.
- O F5 no VS Code, a falha no meio do DAG e a nova tentativa automática não foram testados.
- O `airflow standalone` é para estudo e desenvolvimento, não para produção.
