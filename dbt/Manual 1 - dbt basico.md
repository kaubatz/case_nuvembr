# Manual de estudos — dbt + DuckDB

Projeto `case_nuvembr` | Branch `feat/dbt-setup` | Versão consolidada — fundamentos encerrados

Este manual reúne conceitos, comandos e exemplos do laboratório. Os exemplos de regras de negócio devem ser confirmados antes de uso em produção. O módulo de testes genéricos personalizados, a instalação de pacotes, a documentação e as macros introdutórias foram concluídos. Exercícios opcionais e propostas futuras estão identificados ao longo do manual.

## 1. Ambiente Windows e Linux

Verifique as ferramentas:

```bash
python --version
python -m pip --version
git --version
```

No Linux, use `python3` quando `python` não estiver disponível. Crie um ambiente virtual na raiz do repositório:

```bash
python -m venv .venv
```

Ativação no Git Bash (Windows):

```bash
source .venv/Scripts/activate
```

No WSL/Linux:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

No PowerShell: `.\.venv\Scripts\Activate.ps1`. Não contorne restrições corporativas; prefira Git Bash se necessário. Não compartilhe o mesmo ambiente virtual entre Windows e Linux.

```bash
which python
python -m pip install dbt-duckdb
python -m pip install duckdb-cli
dbt --version
duckdb --version
```

O adaptador dbt-duckdb instala o dbt Core e a integração com DuckDB. A CLI permite consultas interativas; a biblioteca Python permite acesso programático. `deactivate` encerra o ambiente virtual.

### Referência de comandos e alternativas

| Comando | Finalidade |
|---|---|
| `python --version` | Verificar a instalação do Python. |
| `python -m pip --version` | Verificar o gerenciador de pacotes. |
| `git --version` | Verificar o Git. |
| `dbt --version` | Verificar o dbt Core e os adaptadores. |
| `duckdb --version` | Verificar a CLI do DuckDB. |
| `which python` | Identificar o executável Python ativo. |
| `deactivate` | Desativar o ambiente virtual. |
| `echo "/.venv/" >> .gitignore` | Ignorar o ambiente virtual, se ainda não houver regra, na raiz do repositório. |
| `git check-ignore -v .venv/` | Conferir a regra de exclusão. |

Alternativa para instalar a CLI fora do ambiente virtual, somente para o usuário atual:

```bash
python -m pip install --user duckdb-cli
```

Pode ser necessário configurar o PATH. Prefira a instalação no ambiente virtual.

## 2. Criando um projeto do zero (referência)

```bash
mkdir lab_dbt
cd lab_dbt
git init
python -m venv .venv
# Ative conforme o sistema operacional.
python -m pip install dbt-duckdb
dbt init nuvembr
cd nuvembr
```

`git init` é opcional. Ignore `.venv/` antes de versionar. Se o assistente solicitar o adaptador, selecione DuckDB. Não execute `dbt init` novamente ao clonar um projeto existente. Após configurar o perfil, execute `dbt debug`, `dbt run`, `dbt test` e `dbt build` conforme a necessidade.

`dbt init` cria a estrutura inicial. Configure o perfil de conexão quando necessário. Ajuste os caminhos do banco e dos arquivos de origem à estrutura escolhida.

| Arquivo/pasta | Finalidade |
|---|---|
| dbt_project.yml | Configuração global do projeto |
| ~/.dbt/profiles.yml | Conexões e ambientes |
| models/ | Transformações SQL e propriedades YAML |
| tests/ | Testes SQL personalizados |
| macros/ | Lógica Jinja reutilizável |
| seeds/ | CSVs gerenciados pelo dbt |
| snapshots/ | Histórico de alterações |
| analyses/ | Consultas de análise compiláveis |
| packages.yml | Dependências externas |
| target/ | Artefatos gerados pelo dbt |

## 3. Projeto Nuvembr

```bash
git clone https://github.com/kaubatz/case_nuvembr.git
cd case_nuvembr
git switch feat/dbt-setup
code .
```

Alternativa: `git clone -b feat/dbt-setup https://github.com/kaubatz/case_nuvembr.git`.

```bash
git ls-remote https://github.com/kaubatz/case_nuvembr.git
git config user.name
git config user.email
```

O primeiro comando consulta referências remotas e verifica acesso de leitura; os demais consultam identidade de commit, não autenticação. `git checkout feat/dbt-setup` é uma alternativa a `git switch feat/dbt-setup`.

Crie o perfil local:

```bash
mkdir -p ~/.dbt
code ~/.dbt/profiles.yml
```

Perfil padrão adotado no laboratório:

```yaml
nuvembr:
  outputs:
    dev:
      type: duckdb
      path: ../dev.duckdb
      threads: 1
    prod:
      type: duckdb
      path: ../prod.duckdb
      threads: 4
  target: dev
```

O nome deve corresponder ao `profile` do dbt_project.yml. `target` seleciona o ambiente padrão; `threads` limita o paralelismo. O perfil fica fora do Git e deve ser configurado em cada máquina. Não versione credenciais. Um perfil local sem segredos pode ser selecionado com `--profiles-dir`.

**Execute os comandos dbt na pasta que contém dbt_project.yml.**

```bash
cd dbt/nuvembr
pwd
dbt debug
dbt run
dbt test
dbt build
```

- `debug`: verifica configuração e conexão.
- `run`: executa modelos.
- `test`: executa validações.
- `build`: executa recursos e testes na ordem de dependência; falhas críticas podem impedir recursos dependentes.

Outros comandos úteis:

| Comando | Finalidade |
|---|---|
| `dbt compile` | Compilar SQL sem materializar os modelos. |
| `dbt ls` | Listar recursos do projeto. |
| `dbt run --select +stg_crm_clientes` | Executar o modelo e suas dependências anteriores. |
| `dbt run --select path:models/raw path:models/staging` | Executar os modelos das duas camadas. |

### PowerShell sem ativar o ambiente virtual

Na raiz do repositório:

```powershell
.\.venv\Scripts\python.exe -m pip install dbt-duckdb
New-Item -ItemType Directory -Force "$HOME\.dbt"
code "$HOME\.dbt\profiles.yml"
cd dbt/nuvembr
..\..\.venv\Scripts\dbt.exe debug
..\..\.venv\Scripts\dbt.exe run
```

Essa alternativa não exige alterar a política de execução. Preserve outros perfis existentes. O perfil adotado usa `../dev.duckdb`; o caminho antigo `dev.duckdb` apontava para outro local. O schema `main` pode ser declarado explicitamente em cada output. Não é necessário recriar o ambiente ou reinstalar pacotes a cada sessão: ative o ambiente existente, entre na pasta do projeto e valide com `dbt debug`.

Para remover os exemplos iniciais, se não forem utilizados:

```bash
rm -r models/example
```

Remova também a configuração `example` do dbt_project.yml. Isso não elimina automaticamente relações antigas do banco.

## 4. DuckDB e inspeção dos dados

A partir de dbt/nuvembr:

```bash
duckdb ../dev.duckdb
```

Para abrir somente para leitura:

```bash
duckdb -readonly ../dev.duckdb
```

```sql
.tables
.databases
SELECT * FROM main.stg_crm_clientes LIMIT 5;
DESCRIBE main.stg_crm_clientes;
SELECT table_catalog, table_schema, table_name, table_type
FROM information_schema.tables;
.quit
```

Os comandos iniciados por ponto pertencem à CLI. Caminhos relativos dependem do diretório de execução. Abrir um caminho inexistente em modo de escrita pode criar um banco vazio.

### Script Python de inspeção

Em `dbt/nuvembr/scripts/ver_tabela2.py`, use um caminho baseado no próprio arquivo:

```python
import sys
from pathlib import Path
import duckdb

if len(sys.argv) < 2:
    print('Uso: python3 ver_tabela2.py nome_da_tabela')
    sys.exit(1)

tabela = sys.argv[1]
db_path = Path(__file__).resolve().parents[2] / 'dev.duckdb'
con = duckdb.connect(str(db_path), read_only=True)
con.sql(f'SELECT * FROM main.{tabela} LIMIT 5').show()
con.sql(f'SELECT COUNT(*) FROM main.{tabela}').show()
con.sql(f'DESCRIBE main.{tabela}').show()
```

`__file__` identifica o script; `resolve()` obtém seu caminho absoluto. `parents[0]` aponta para scripts/, `parents[1]` para nuvembr/ e `parents[2]` para dbt/ nesta estrutura. `read_only=True` evita criar ou modificar o banco. O argumento de tabela deve ser confiável; não exponha essa interpolação a entradas externas sem validação.

A partir de dbt/: `python3 nuvembr/scripts/ver_tabela2.py stg_crm_clientes`.

Alias opcional no WSL:

```bash
alias vertabela='python3 ~/projetos/case_nuvembr/dbt/nuvembr/scripts/ver_tabela2.py'
vertabela stg_crm_clientes
```

Para persistir:

```bash
echo "alias vertabela='python3 ~/projetos/case_nuvembr/dbt/nuvembr/scripts/ver_tabela2.py'" >> ~/.bashrc
source ~/.bashrc
```

Mantenha o ambiente virtual ativo.

## 5. Arquitetura e materializações

CSV → Raw → Staging → DW. Raw preserva dados de origem; staging padroniza tipos e atributos sem alterar indevidamente a granularidade; DW organiza fatos e dimensões. Uma camada intermediária é opcional.

Exemplo de source externo no DuckDB:

```yaml
version: 2
sources:
  - name: raw
    meta:
      external_location: "read_csv('../../00dados/{name}.csv', header = true, all_varchar = true)"
    tables:
      - name: crm_clientes
```

```sql
-- raw_crm_clientes.sql
select * from {{ source('raw', 'crm_clientes') }}
```

```sql
-- stg_crm_clientes.sql
select cliente_id, razao_social, try_cast(data_inicio as date) as data_inicio
from {{ ref('raw_crm_clientes') }}
```

`source()` referencia uma origem declarada; `ref()` referencia um recurso dbt e registra dependências. O SQL de staging acima é um exemplo reduzido, não substitui o modelo completo.

```yaml
models:
  nuvembr:
    raw:
      +materialized: table
    staging:
      +materialized: view
    dw:
      +materialized: table
```

Configuração ilustrativa, incluindo a futura camada DW. O padrão dos modelos SQL é view. A precedência usual é: padrão → projeto/pasta → YAML de propriedades → configuração no SQL.

**Sobrescrever a materialização de um modelo individual:**

```sql
{{ config(materialized='table') }}
select * from {{ ref('raw_crm_clientes') }}
```

| Materialização | Característica |
|---|---|
| view | Consulta definida no banco; normalmente calculada ao consultar |
| table | Resultado persistido, reconstruído na execução normal |
| incremental | Atualiza subconjuntos conforme lógica e estratégia configuradas |
| ephemeral | Incorporado como CTE nos modelos dependentes |

Incrementais e estratégias de desempenho serão aprofundados posteriormente.

## 6. Testes de qualidade nativos

Testes retornam violações; por padrão, zero falhas significa aprovação. YAML de propriedades pode conter descrições, configurações e testes. O prefixo `_` é convenção, não exigência.

| Teste | Finalidade |
|---|---|
| `unique` | Verificar unicidade. |
| `not_null` | Verificar ausência de nulos. |
| `accepted_values` | Validar valores permitidos. |
| `relationships` | Validar integridade referencial. |

### Unique e not_null

`models/staging/_stg_crm_clientes.yml`:

```yaml
version: 2
models:
  - name: stg_crm_clientes
    columns:
      - name: cliente_id
        data_tests:
          - unique
          - not_null
```

```bash
dbt test --select stg_crm_clientes
```

Valida a granularidade de um registro por cliente. `unique` não substitui `not_null`.

### Relationships

`models/staging/_stg_billing_contas.yml`:

```yaml
version: 2
models:
  - name: stg_billing_contas
    columns:
      - name: conta_id
        data_tests:
          - unique
          - not_null
      - name: cliente_id
        data_tests:
          - not_null
          - relationships:
              arguments:
                to: ref('stg_crm_clientes')
                field: cliente_id
```

Valida integridade referencial, sem impedir inserções como uma constraint. Nulos são tratados separadamente.

```bash
dbt test --select stg_billing_contas
```

### Accepted values

`models/staging/_stg_faturas.yml`:

```yaml
version: 2
models:
  - name: stg_faturas
    columns:
      - name: fatura_id
        data_tests:
          - unique
          - not_null
      - name: status
        data_tests:
          - not_null
          - accepted_values:
              name: faturas_status_invalidos
              arguments:
                values:
                  - ABERTA
                  - CANCELADA
                  - PAGA
                  - VENCIDA
              config:
                severity: error
                fail_calc: "coalesce(sum(n_records), 0)"
```

Os valores permitidos devem ser confirmados com o negócio. `accepted_values` não substitui `not_null`.

```bash
dbt test --select stg_faturas
```

## 7. Configurações avançadas de testes

```bash
dbt test --select stg_faturas --store-failures
```

Armazena resultados de validação em relações de auditoria (inclusive vazias quando aprovados). Consulte o SQL compilado em target/compiled e a consulta indicada pelo dbt.

```sql
select * from main_dbt_test__audit.faturas_status_invalidos;
```

`name` personaliza o nome do teste; `config.alias` personaliza o identificador da relação. Renomear não apaga automaticamente relações antigas.

Exemplo didático de tolerância:

```yaml
              config:
                severity: error
                warn_if: "> 0"
                error_if: "> 2"
                fail_calc: "coalesce(sum(n_records), 0)"
```

Com severity error, o dbt avalia error_if antes de warn_if. Com severity warn, avalia apenas warn_if. Os limites acima são didáticos, não regras de produção. Alertas normalmente não geram código de saída de erro, salvo opções como --warn-error.

O cálculo padrão é count(*). Accepted values agrupa valores inválidos e retorna n_records; somar essa coluna conta registros em vez de grupos. Coalesce garante zero para resultado vazio. Unique também pode retornar grupos de duplicidades, não cada linha.

Configuração opcional futura no nível raiz de dbt_project.yml:

```yaml
data_tests:
  +schema: audit
```

Com a geração padrão de nomes, o schema será main_audit quando o schema alvo for main. Usar somente audit exige outra estratégia de geração de schema. Esta alteração ainda não foi aplicada.

## 8. Singular Data Tests

Um arquivo SQL em tests/ representa uma validação específica e retorna as linhas que violam a regra. Não exige declaração em YAML.

`tests/validar_valor_liquido_faturas.sql`:

```sql
select
    fatura_id,
    valor_bruto,
    valor_creditos,
    valor_liquido
from {{ ref('stg_faturas') }}
where abs(valor_bruto - valor_creditos - valor_liquido) > 0.01
```

A tolerância de um centavo é didática; valores nulos precisam de teste separado. A regra é valor líquido = bruto menos créditos.

```bash
dbt test --select validar_valor_liquido_faturas --store-failures
```

Investigação:

```sql
select *,
    valor_bruto - valor_creditos as valor_liquido_esperado,
    valor_liquido - (valor_bruto - valor_creditos) as diferenca
from main_dbt_test__audit.validar_valor_liquido_faturas
order by abs(diferenca) desc;
```

Investigue a causa antes de alterar dados ou flexibilizar testes. O teste permanece com severidade error; a correção dos dados está pendente.

## 9. Generic Data Tests personalizados

Permitem reutilizar uma regra em vários modelos e colunas.

```bash
mkdir -p tests/generic
```

`tests/generic/non_negative.sql`:

```sql
{% test non_negative(model, column_name) %}
    select *
    from {{ model }}
    where {{ column_name }} < 0
{% endtest %}
```

`model` recebe a relação; `column_name` recebe a coluna. `{{ }}` avalia expressões Jinja; `{% %}` delimita instruções.

Acrescente em columns do YAML de faturas:

```yaml
      - name: valor_bruto
        data_tests:
          - non_negative
```

```bash
dbt test --select test_name:non_negative --store-failures
```

O seletor executa todas as aplicações desse teste. Confirme a regra de não negatividade com o negócio.

## 10. Git e versionamento

Ignore artefatos gerados no .gitignore:

```gitignore
.venv/
target/
dbt_packages/
logs/
*.duckdb
*.duckdb.wal
.env
```

```bash
git check-ignore -v .venv/
git status --short
git branch --show-current
```

Para retirar um banco já rastreado, a partir de dbt/:

```bash
git rm --cached dev.duckdb
```

Remove do índice, não do disco local nem do histórico anterior. Revise o status antes de confirmar.

```bash
git add .
git diff --cached
git commit -m "feat: adiciona testes de qualidade"
git push origin feat/dbt-setup
```

Use git add . somente depois de revisar os arquivos. Em outra máquina, na branch correta:

```bash
git pull origin feat/dbt-setup
```

Ative o ambiente, confira o perfil e execute dbt run para reconstruir o banco ignorado. Os comandos de escrita são executados pela própria estudante.

## 11. Erros comuns e soluções

| Problema | Solução |
|---|---|
| dbt_project.yml não encontrado | Entre em dbt/nuvembr antes de executar dbt. |
| profiles.yml não encontrado | Crie ~/.dbt/profiles.yml e confira o nome do perfil. |
| Banco vazio ou ausente | Confira pwd, path no perfil e .databases; execute dbt run na pasta correta. |
| Caminho duplicado dbt/dbt | Ajuste o caminho do script ao diretório atual. |
| YAML com -name | Use - name: com espaço. |
| Teste not null não reconhecido | Use not_null. |
| Dicionário de teste com mais de uma chave | Aninhe arguments e config dentro do nome do teste. |
| Indentação YAML | Use espaços, não tabs; padrão de dois espaços por nível. |
| FAIL em modelo de exemplo | Remova os exemplos iniciais se não forem necessários. |
| Erro de atualização de pacotes no VS Code | Confira se pip terminou e valide a instalação pelo terminal. |

Para localizar um perfil dentro de um repositório sem percorrer o ambiente virtual:

```bash
find . -path '*/.venv' -prune -o -name profiles.yml -print
```

Evite pesquisar todo o diretório pessoal desnecessariamente. Ctrl+C interrompe uma busca longa.

## 12. Pacotes externos (atividade em andamento)

Pacotes permitem reutilizar testes e macros mantidos por terceiros. `dbt-utils` oferece utilitários SQL e testes genéricos; `dbt-codegen` auxilia na geração de estruturas SQL e YAML, sem substituir a definição de regras de negócio.

Crie `packages.yml` ao lado de `dbt_project.yml`:

```yaml
packages:
  - package: dbt-labs/dbt_utils
    version: [">=1.3.0", "<2.0.0"]
  - package: dbt-labs/codegen
    version: [">=0.12.0", "<1.0.0"]
```

Os intervalos são sugestões didáticas de dependências, não versões instaladas; a compatibilidade deve ser validada na instalação. O limite inferior é inclusivo e o superior é exclusivo.

```bash
dbt deps
```

Execute na pasta `dbt/nuvembr`. O comando resolve e instala as dependências declaradas.

| Arquivo ou pasta | Finalidade | Versionar? |
|---|---|---|
| `packages.yml` | Declara dependências e restrições de versão | Sim |
| `package-lock.yml` | Registra versões resolvidas para instalações reproduzíveis | Sim |
| `dbt_packages/` | Código dos pacotes instalados | Não |

### Ambiente virtual e instalação de dependências

Mantenha a `.venv` ativa ao executar `dbt deps` na pasta do projeto. Alternativamente, invoque diretamente o executável dbt do ambiente virtual. `python -m pip install` instala bibliotecas Python no ambiente selecionado; `dbt deps` instala pacotes dbt em `dbt_packages/`, não na `.venv`.

### dbt-utils: recursos reutilizáveis

| Recurso | Finalidade |
|---|---|
| `unique_combination_of_columns` | Validar chaves compostas |
| `accepted_range` | Validar intervalos numéricos |
| `expression_is_true` | Validar expressões SQL |
| `equal_rowcount` | Comparar quantidades de registros |
| `not_empty_string` | Identificar strings vazias |
| `generate_surrogate_key` | Gerar chaves substitutas |
| `deduplicate` | Remover duplicidades |
| `union_relations` | Unificar relações |

Exemplo de teste na coluna `valor_bruto` do YAML de faturas:

```yaml
      - name: valor_bruto
        data_tests:
          - non_negative
          - dbt_utils.accepted_range:
              arguments:
                min_value: 0
                inclusive: true
```

`min_value` define o limite inferior; `max_value` pode definir o superior. `inclusive: true` aceita igualdade aos limites; `false` exige desigualdade estrita. Nulos devem ser validados separadamente. O prefixo `dbt_utils.` identifica o pacote. A duplicação com `non_negative` é didática; em produção, escolha a validação adequada sem redundância desnecessária.

```bash
dbt test --select test_name:accepted_range --store-failures
```

### Partial parsing após instalar dependências

O dbt normalmente reaproveita informações da análise anterior do projeto (partial parsing). Ao adicionar uma dependência, pode precisar analisar o projeto inteiro novamente. A mensagem informando que partial parsing não pôde ser utilizado devido a uma nova dependência não representa uma falha do teste.

O `accepted_range` pode ser aplicado a outras colunas numéricas, como `valor_liquido`, desde que os limites correspondam à regra de negócio. Atividade concluída.

### Chaves compostas (atividade em andamento)

O teste nativo `unique` verifica a unicidade de uma coluna. O `dbt_utils.unique_combination_of_columns` verifica a unicidade da combinação de várias colunas, sem exigir que cada uma seja individualmente única. A descrição original indicava dia × conta × produto × lote de carga. A granularidade de negócio inicialmente revisada era dia × conta × produto; após nova análise, a região também foi identificada como componente da chave. A granularidade candidata atual é data × produto × conta × região; lote é um atributo técnico, cuja função deve ser confirmada. Diferencie reprocessamentos técnicos de registros de negócio distintos antes de deduplicar. Confira os nomes das colunas antes de configurar o teste.

```bash
vertabela stg_consumo_diario
# Alternativa, a partir de dbt/nuvembr:
python3 scripts/ver_tabela2.py stg_consumo_diario
```

Exemplo de teste no nível do modelo (nomes de colunas ilustrativos):

```yaml
version: 2
models:
  - name: stg_consumo_diario
    data_tests:
      - dbt_utils.unique_combination_of_columns:
          arguments:
            combination_of_columns:
              - data
              - produto
              - conta
              - regiao
```

Equivalente conceitual em SQL:

```sql
select data, produto, conta, regiao
from {{ ref('stg_consumo_diario') }}
group by data, produto, conta, regiao
having count(*) > 1
```

Execute na pasta dbt/nuvembr, com a venv ativa:

```bash
dbt test --select test_name:unique_combination_of_columns --store-failures
```

O teste identifica grupos duplicados, não necessariamente todas as linhas envolvidas. Valide também a nulidade dos componentes da chave. Não deduplique sem definir a regra de prevalência. A confirmação dos nomes e a implementação foram concluídas posteriormente (ver seção de severidade por camada).

Nota sobre os exercícios anteriores: tanto `non_negative` quanto `dbt_utils.accepted_range` foram aplicados a `valor_liquido`. Com limite mínimo zero inclusivo, são redundantes para valores numéricos não nulos; em produção, escolha um deles e valide nulos separadamente.

### Validação de duplicidades na Raw e na Staging

A estudante informou que a deduplicação já foi implementada na Staging. Para identificar duplicidades de origem, aplique o teste também na Raw, no arquivo `models/raw/_raw_consumo_diario.yml` (nomes de colunas ilustrativos, confirmar no modelo):

```yaml
version: 2
models:
  - name: raw_consumo_diario
    data_tests:
      - dbt_utils.unique_combination_of_columns:
          arguments:
            combination_of_columns:
              - data
              - produto
              - conta
              - regiao
```

```bash
dbt test --select raw_consumo_diario --store-failures
```

Na Raw, o objetivo é detectar duplicidades de origem; na Staging, garantir a unicidade após a deduplicação. O exemplo anterior de Staging permanece válido para essa segunda finalidade. Se duplicidades na Raw forem esperadas e tratadas, pode-se configurar `config: {severity: warn}` dentro do teste da Raw, mantendo severidade `error` na Staging. Uma falha crítica na Raw pode impedir a execução de modelos dependentes no `dbt build`. A escolha de severidade depende da política de qualidade; por enquanto, investigar com a configuração padrão. A execução na Raw foi concluída posteriormente (ver seção de severidade por camada).

### Seletores de testes: união e interseção

| Comando | O que executa |
|---|---|
| `dbt test --select raw_consumo_diario` | Todos os testes associados ao modelo Raw. |
| `dbt test --select raw_consumo_diario stg_consumo_diario` | Todos os testes associados aos dois modelos. |
| `dbt test --select test_name:unique_combination_of_columns` | Todas as aplicações desse tipo de teste no projeto. |

Execute com a `.venv` ativa, em `dbt/nuvembr`.

```bash
# Todos os testes associados ao modelo Raw
dbt test --select raw_consumo_diario --store-failures

# Todos os testes associados a qualquer um dos dois modelos (união)
dbt test --select raw_consumo_diario stg_consumo_diario --store-failures

# Todas as aplicações do tipo de teste no projeto
dbt test --select test_name:unique_combination_of_columns --store-failures

# Apenas o tipo de teste indicado, associado a um modelo (interseção)
dbt test --select "raw_consumo_diario,test_name:unique_combination_of_columns" --store-failures

# União de duas interseções: apenas o teste de chave composta nos dois modelos
dbt test --select "raw_consumo_diario,test_name:unique_combination_of_columns stg_consumo_diario,test_name:unique_combination_of_columns" --store-failures
```

- Espaço: união (OR).
- Vírgula, sem espaços: interseção (AND).
- `test_name:` seleciona pelo nome do tipo de teste genérico, não pelo nome do modelo.
- `--store-failures` persiste os resultados de validação para investigação.
- Selecionar um modelo pode incluir testes associados por seleção indireta, conforme a configuração do dbt.

### Copiar ou mover arquivos de propriedades

Para manter as validações nas duas camadas, copie o YAML existente:

```bash
cp models/staging/_stg_consumo_diario.yml models/raw/_raw_consumo_diario.yml
code models/raw/_raw_consumo_diario.yml
```

Altere o `name` do modelo na cópia para `raw_consumo_diario` e confira os nomes das colunas. O nome do arquivo não determina o modelo referenciado. `cp` preserva o original; `mv` move ou renomeia; `rm` remove. Confira se o destino já existe antes de copiar ou mover, para evitar sobrescrita.

### Chave composta na Raw e na Staging: severidade por camada

A chave de negócio do consumo diário é composta por `data`, `conta_id`, `produto` e `regiao`. O teste `dbt_utils.unique_combination_of_columns` retorna uma linha por combinação duplicada, não uma linha por registro excedente.

Quando as duplicidades de origem são conhecidas e tratadas pela deduplicação da Staging, pode-se configurar o teste da Raw como aviso, mantendo o teste da Staging como erro. Exemplo em `models/raw/_raw_consumo_diario.yml`:

```yaml
version: 2
models:
  - name: raw_consumo_diario
    data_tests:
      - dbt_utils.unique_combination_of_columns:
          arguments:
            combination_of_columns:
              - data
              - conta_id
              - produto
              - regiao
          config:
            severity: warn
```

Na Staging, mantenha `severity: error` (padrão). Um aviso normalmente não bloqueia modelos dependentes no `dbt build`, salvo configuração que promove avisos a erros, como `--warn-error`. A unicidade na Staging não comprova por si só que a regra de escolha do registro sobrevivente está correta.

```bash
dbt test --select test_name:unique_combination_of_columns --store-failures
```

**Atividade concluída:** configurar a severidade da Raw e executar novamente os testes.

## 13. Próximos tópicos (ainda não concluídos)

- Praticar dbt-utils e dbt-codegen.
- Documentação de modelos e colunas, dbt docs generate/serve e lineage.
- Granularidade, chaves compostas e integridade.
- Jinja e macros.
- SQLFluff.
- Unit tests.
- Materializações incrementais.
- Snapshots e SCD Type 2.
- Ambientes DEV/PROD e CI/CD.
- Camada DW e revisão final.


## 14. dbt-utils — testes adicionais para praticar (pendentes)

Já praticados: `accepted_range` e `unique_combination_of_columns` (Raw e Staging).

Os exemplos abaixo são independentes. Acrescente os testes ao YAML existente, sem repetir a declaração do modelo ou da coluna. Os nomes e limites ilustrativos devem ser conferidos com o schema e as regras de negócio antes da aplicação. Não aplicar todos automaticamente.

### expression_is_true

Valida uma expressão SQL que deve ser verdadeira. Exemplo de teste no nível do modelo `stg_faturas`, equivalente à regra de conciliação do valor líquido com tolerância de um centavo. Valores nulos devem ser tratados separadamente com `not_null`, quando obrigatório.

```yaml
models:
  - name: stg_faturas
    data_tests:
      - dbt_utils.expression_is_true:
          arguments:
            expression: "abs(valor_bruto - valor_creditos - valor_liquido) <= 0.01"
```

### equal_rowcount

Compara a quantidade de linhas entre duas relações. Útil quando a transformação deve preservar a quantidade de registros. Não comprova igualdade de conteúdo. Não utilizar como regra de preservação em uma camada que deduplica intencionalmente.

```yaml
models:
  - name: stg_crm_clientes
    data_tests:
      - dbt_utils.equal_rowcount:
          arguments:
            compare_model: ref('raw_crm_clientes')
```

### not_empty_string

Detecta strings vazias; por padrão, também considera strings compostas apenas por espaços. Combine com `not_null` se o preenchimento for obrigatório.

```yaml
models:
  - name: stg_crm_clientes
    columns:
      - name: razao_social
        data_tests:
          - dbt_utils.not_empty_string:
              arguments:
                trim_whitespace: true
```

### relationships_where

Valida a existência de uma chave em outra relação, permitindo filtros na origem (`from_condition`) e no destino (`to_condition`). Exemplo: verificar contas de faturas não canceladas. A regra de filtro é ilustrativa.

```yaml
models:
  - name: stg_faturas
    columns:
      - name: conta_id
        data_tests:
          - dbt_utils.relationships_where:
              arguments:
                to: ref('stg_billing_contas')
                field: conta_id
                from_condition: "status <> 'CANCELADA'"
                to_condition: "1 = 1"
```

### recency

Verifica se a data mais recente está dentro de um intervalo em relação ao momento atual. Exemplo: exigir consumo atualizado nos últimos dois dias. Adequado a cargas recorrentes; um dataset histórico estático pode falhar legitimamente.

```yaml
models:
  - name: stg_consumo_diario
    data_tests:
      - dbt_utils.recency:
          arguments:
            field: data
            datepart: day
            interval: 2
```

### sequential_values

Verifica se valores ordenados seguem um intervalo constante. Exemplo didático para uma coluna numérica sequencial, em um modelo hipotético. Não pressupor que IDs reais devam ser consecutivos.

```yaml
models:
  - name: modelo_exemplo
    columns:
      - name: numero_sequencial
        data_tests:
          - dbt_utils.sequential_values:
              arguments:
                interval: 1
```

### at_least_one

Exige pelo menos um valor não nulo na coluna. Diferentemente de `not_null`, permite que outras linhas sejam nulas.

```yaml
models:
  - name: stg_crm_clientes
    columns:
      - name: segmento
        data_tests:
          - dbt_utils.at_least_one
```

### not_constant

Verifica se a coluna possui mais de um valor distinto não nulo. Útil para detectar uma carga que preencheu toda a coluna com um único valor, quando se espera diversidade.

```yaml
models:
  - name: stg_crm_clientes
    columns:
      - name: uf
        data_tests:
          - dbt_utils.not_constant
```

### mutually_exclusive_ranges

Verifica se intervalos não se sobrepõem. Útil para históricos de vigência por cliente. Os nomes `data_inicio` e `data_fim` são ilustrativos e devem ser conferidos. O exemplo permite lacunas e limites iguais entre intervalos adjacentes (convenção de fim exclusivo); trate vigências abertas/nulas explicitamente, por exemplo com `coalesce` para uma data futura adequada.

```yaml
models:
  - name: stg_crm_segmento_historico
    data_tests:
      - dbt_utils.mutually_exclusive_ranges:
          arguments:
            lower_bound_column: data_inicio
            upper_bound_column: "coalesce(data_fim, cast('9999-12-31' as date))"
            partition_by: cliente_id
            gaps: allowed
            zero_length_range_allowed: false
```

### Como executar os exercícios

| Comando | Finalidade |
|---|---|
| `dbt test --select test_name:expression_is_true` | Executar aplicações desse tipo de teste. |
| `dbt test --select stg_faturas,test_name:expression_is_true` | Executar esse tipo de teste somente no modelo selecionado. |
| `dbt test --select test_name:equal_rowcount --store-failures` | Executar o teste e armazenar as falhas para investigação. |

Substitua o nome do teste para praticar os demais. Analise as falhas antes de decidir se é necessário corrigir dados, rever a regra ou ajustar a severidade. Todos os nove exercícios desta seção permanecem pendentes.

## dbt-codegen — geração de YAML de modelos

O pacote dbt-codegen automatiza a geração de estruturas iniciais de SQL e YAML. A instalação é feita via `packages.yml` e `dbt deps`, conforme a seção de pacotes.

| Macro | Finalidade |
|---|---|
| `generate_source` | Gerar YAML de declaração de sources. |
| `generate_model_yaml` | Gerar YAML de documentação dos modelos. |
| `generate_base_model` | Gerar SQL inicial baseado em uma source. |
| `get_models` | Obter uma lista de modelos do projeto. |

Com o ambiente virtual ativo, execute na pasta que contém `dbt_project.yml`:

```bash
dbt run-operation generate_model_yaml --args '{"model_names": ["stg_crm_clientes"]}'
```

| Componente | Finalidade |
|---|---|
| `run-operation` | Executar uma macro diretamente. |
| `generate_model_yaml` | Macro que consulta as colunas do modelo materializado e gera YAML. |
| `--args` | Passar argumentos para a macro. |
| `model_names` | Lista de modelos a documentar. |

O comando imprime a estrutura no terminal, sem criar ou sobrescrever arquivos. É necessário que a relação esteja disponível no banco. Não gera automaticamente regras de negócio ou testes existentes.

| Propriedade YAML | Finalidade |
|---|---|
| `version` | Versão da estrutura YAML. |
| `models` | Lista de modelos. |
| `name` | Nome do modelo ou coluna. |
| `description` | Descrição técnica ou de negócio. |
| `columns` | Lista de colunas. |
| `data_type` | Tipo de dado documentado; não converte a coluna. |
| `data_tests` | Testes de qualidade definidos manualmente. |

### Exercício: incorporar a documentação ao YAML existente

```bash
code models/staging/_stg_crm_clientes.yml
```

Mescle a estrutura gerada com os testes existentes, sem duplicar a declaração do modelo. Exemplo de descrições propostas, sujeitas à confirmação das regras de negócio:

```yaml
version: 2
models:
  - name: stg_crm_clientes
    description: "Cadastro de clientes do CRM com o segmento atual."
    columns:
      - name: cliente_id
        data_type: varchar
        description: "Identificador único do cliente."
        data_tests:
          - unique
          - not_null
      - name: razao_social
        data_type: varchar
        description: "Razão social do cliente."
      - name: cnpj_raiz
        data_type: varchar
        description: "Raiz do CNPJ do cliente."
      - name: segmento
        data_type: varchar
        description: "Segmento atual do cliente."
      - name: canal
        data_type: varchar
        description: "Canal associado ao cliente."
      - name: uf
        data_type: varchar
        description: "Unidade federativa do cliente."
      - name: data_inicio
        data_type: date
        description: "Data de início do cadastro ou vínculo do cliente."
```

Confirme especialmente o significado de `data_inicio`. A conversão de tipos continua no SQL do modelo.

```bash
dbt test --select stg_crm_clientes
```

**Progresso:** geração do YAML praticada; incorporação das descrições e validação pendentes.


### Passagem de argumentos para macros: diretamente ou por arquivo

O parâmetro `--args` recebe um dicionário em formato YAML. JSON também é aceito por ser compatível com esse formato. Execute os exemplos no diretório que contém `dbt_project.yml`, com o ambiente virtual ativo.

#### Forma 1 — argumento diretamente na linha de comando

```bash
dbt run-operation generate_model_yaml --args '{"model_names":["stg_crm_clientes"]}'
```

As aspas simples externas preservam o conteúdo JSON como um único argumento no Bash. `model_names` recebe uma lista de nomes de modelos, mesmo quando há apenas um modelo.

#### Forma 2 — argumentos armazenados em arquivo

O `--args` não recebe diretamente o caminho do arquivo. O Bash pode ler o conteúdo e entregá-lo à macro usando substituição de comando.

Exemplo de `argumentos.json`:

```json
{
  "model_names": [
    "stg_crm_clientes",
    "stg_faturas",
    "stg_billing_contas"
  ]
}
```

```bash
dbt run-operation generate_model_yaml --args "$(cat argumentos.json)"
```

Alternativamente, o mesmo dicionário pode ser armazenado em `argumentos.yml`:

```yaml
model_names:
  - stg_crm_clientes
  - stg_faturas
  - stg_billing_contas
```

```bash
dbt run-operation generate_model_yaml --args "$(cat argumentos.yml)"
```

| Componente | Finalidade |
|---|---|
| `--args` | Entrega o dicionário de argumentos à macro. |
| `cat argumentos.json` | Lê o conteúdo do arquivo JSON. |
| `cat argumentos.yml` | Lê o conteúdo do arquivo YAML. |
| `$(...)` | Substitui o comando pela sua saída (command substitution). |
| `"$(...)"` | Preserva a saída como um único argumento, inclusive espaços e quebras de linha internas. |

| Forma | Quando utilizar |
|---|---|
| Argumento direto | Comandos rápidos e poucos parâmetros. |
| Arquivo JSON ou YAML | Parâmetros extensos, reutilização e automações. |

Os caminhos relativos dos arquivos de argumentos são resolvidos a partir do diretório atual do terminal. É possível informar um caminho absoluto ou relativo ao `cat`, usando aspas se houver espaços. O arquivo deve conter um dicionário válido, com as chaves esperadas pela macro. A substituição de comando é um recurso do Bash, não do dbt.

**Progresso:** passagem direta praticada; passagem por arquivo documentada como alternativa opcional, ainda não praticada.


### Redirecionamento da saída do codegen no Bash

A macro imprime o YAML no terminal. Para gerar um arquivo temporário com vários modelos:

```bash
dbt --quiet run-operation generate_model_yaml --args '{"model_names":["stg_crm_clientes","stg_faturas","stg_billing_contas"]}' > /tmp/modelos_gerados.yml
code /tmp/modelos_gerados.yml
```

| Componente | Finalidade |
|---|---|
| `--quiet` | Suprime logs informativos, preservando a saída da macro. |
| `>` | Redireciona a saída, sobrescrevendo o arquivo existente ou criando um novo. |
| `>>` | Acrescenta a saída ao final do arquivo ou cria um novo. |
| `/tmp` | Diretório temporário do Linux, fora do projeto. |

```bash
echo "Primeira linha" > exemplo.txt
echo "Segunda linha" >> exemplo.txt
cat exemplo.txt
```

O redirecionamento não interpreta YAML. Não sobrescreva arquivos de propriedades existentes nem acrescente YAML completo diretamente a eles: preserve os testes e distribua manualmente as descrições e colunas geradas. Valide com `dbt parse`. Alternativa de redirecionamento documentada; execução prática não confirmada.

### Validação estrutural com dbt parse

Execute no diretório que contém `dbt_project.yml`:

```bash
dbt parse
```

Analisa a estrutura do projeto, sintaxe YAML, configurações, referências `ref()` e `source()`, dependências, declarações duplicadas e expressões Jinja avaliadas durante o parsing. Não executa modelos nem testes de dados e não garante a validade do SQL no banco ou a correspondência dos tipos declarados com os tipos reais.

| Comando | Finalidade |
|---|---|
| `dbt debug` | Verificar ambiente, configurações e conexão. |
| `dbt parse` | Validar a estrutura do projeto. |
| `dbt compile` | Compilar Jinja em SQL. |
| `dbt run` | Executar modelos no banco. |
| `dbt test` | Executar testes de qualidade. |
| `dbt build` | Executar modelos, testes, seeds e snapshots em ordem de dependência. |

O partial parsing reutiliza informações anteriores quando possível. Para forçar análise completa:

```bash
dbt --no-partial-parse parse
```

| Arquivo em `target/` | Finalidade |
|---|---|
| `manifest.json` | Metadados, configurações e dependências do projeto. |
| `perf_info.json` | Métricas de desempenho do parsing. |
| `partial_parse.msgpack` | Cache para acelerar análises posteriores. |

```bash
cat target/perf_info.json
code target/perf_info.json
```

Os artefatos são gerados automaticamente e não precisam ser versionados. O caminho de `perf_info.json` na saída, isoladamente, não comprova sucesso. Para confirmar, execute imediatamente após o comando dbt:

```bash
dbt parse
echo $?
```

| Código de saída | Significado |
|---|---|
| `0` | Execução bem-sucedida. |
| `1` | Erro tratado pelo dbt. |
| `2` | Erro não tratado pelo dbt. |

`$?` representa o código de saída do último comando no Bash. Esse conceito será útil na orquestração com Airflow. O parsing foi praticado; a conferência explícita do código de saída ainda não foi confirmada.


## dbt Docs e Lineage

**Praticado:** geração e visualização da documentação, consulta ao modelo documentado e ao grafo. A correção da dependência residual foi orientada; a conferência do grafo corrigido ainda está pendente.

A documentação reúne descrições YAML, colunas, tipos, testes configurados, SQL original e compilado e dependências. Execute no diretório do `dbt_project.yml`, com o ambiente virtual ativo.

| Comando | Finalidade |
|---|---|
| `dbt docs generate` | Gerar ou atualizar a documentação, consultando também metadados do banco. |
| `dbt docs serve` | Iniciar o servidor local de documentação. |
| `dbt docs serve --port 8081` | Usar uma porta alternativa. |
| `dbt docs serve --no-browser` | Não abrir automaticamente o navegador. |
| `Ctrl+C` | Encerrar o servidor no terminal. |

No WSL, abra `http://localhost:8080` no navegador do Windows, mantendo o servidor em execução.

| Artefato em `target/` | Finalidade |
|---|---|
| `manifest.json` | Metadados, configurações e dependências dos recursos. |
| `catalog.json` | Metadados das relações e colunas no banco. |
| `index.html` | Interface da documentação. |

### Interface da documentação

| Campo | Significado |
|---|---|
| Tags | Etiquetas de classificação e seleção. |
| Owner | Responsável, quando configurado. |
| Type | Materialização do modelo. |
| Package | Projeto ou pacote de origem. |
| Language | Linguagem do modelo. |
| Relation | Nome completo da relação no banco. |
| Access | Visibilidade para referências de outros modelos. |
| Version | Versão do modelo, quando configurada. |
| Contract | Indicação de contrato de estrutura obrigatório. |
| Data Tests | Testes associados às colunas; U e N representam unique e not_null. |

| Aba | Finalidade |
|---|---|
| Details | Informações técnicas. |
| Description | Descrição do modelo. |
| Columns | Dicionário de dados. |
| Referenced By | Recursos que dependem do modelo. |
| Depends On | Recursos dos quais o modelo depende. |
| Code | SQL original e compilado. |

### Lineage, upstream e downstream

O botão circular no canto inferior direito abre o Lineage Graph. As setas representam dependências identificadas pelo dbt por meio de `ref()` e `source()`, inclusive dependências de testes. No grafo estudado, fontes aparecem em verde e modelos em azul. O lineage representa dependências declaradas, não necessariamente o fluxo efetivo de todas as linhas de dados.

```mermaid
graph LR
 A[raw.crm_clientes] --> B[raw_crm_clientes] --> C[stg_crm_clientes]
```

Upstream: antecessores de um recurso. Downstream: sucessores ou dependentes. O operador de grafo `+` permite selecionar esses recursos.

| Comando | O que executa |
|---|---|
| `dbt run --select stg_crm_clientes` | Modelo selecionado. |
| `dbt run --select +stg_crm_clientes` | Modelo e modelos antecessores. |
| `dbt run --select stg_crm_clientes+` | Modelo e modelos sucessores. |
| `dbt run --select +stg_crm_clientes+` | Modelo, modelos antecessores e sucessores. |
| `dbt run --select 1+stg_crm_clientes` | Modelo e modelos antecessores até um nível. |
| `dbt run --select stg_crm_clientes+1` | Modelo e modelos sucessores até um nível. |

`dbt run` executa somente modelos, mesmo quando o grafo contém sources e testes. Para inspecionar a seleção sem executar recursos:

```bash
dbt ls --select +stg_crm_clientes
dbt ls --select stg_crm_clientes+
```

Atividade de seleção com `dbt ls`: pendente de conferência.

### Troubleshooting: dependência residual por comentário SQL

Uma dependência direta inesperada da source para a Staging pode ser causada por uma expressão Jinja dentro de um comentário SQL. Para investigar:

```bash
cat models/staging/stg_consumo_diario.sql
```

Exemplo que ainda registra a dependência da source:

```sql
/* select * from {{ source('raw', 'consumo_diario') }} */
```

O processamento Jinja ocorre antes da execução SQL. Comentários SQL não impedem que o dbt interprete expressões Jinja.

| Sintaxe | Comportamento |
|---|---|
| `-- comentário` | Comentário SQL de uma linha; não desativa Jinja. |
| `/* comentário */` | Comentário SQL de bloco; não desativa Jinja. |
| `{# comentário #}` | Comentário Jinja; seu conteúdo não é interpretado como expressão Jinja. |

Para preservar temporariamente o trecho sem registrar a dependência:

```sql
{# select * from {{ source('raw', 'consumo_diario') }} #}
```

Preferencialmente, remova o trecho obsoleto, pois o Git mantém o histórico. A Staging deve referenciar o modelo Raw:

```sql
with origem as (
    select * from {{ ref('raw_consumo_diario') }}
),
```

Encerre o servidor, salve a alteração e regenere a documentação sem reaproveitar o cache de parsing:

```bash
dbt --no-partial-parse docs generate
dbt docs serve
```

Confira se o grafo apresenta somente a cadeia esperada:

```mermaid
graph LR
 A[raw.consumo_diario] --> B[raw_consumo_diario] --> C[stg_consumo_diario]
```

Não é necessário executar `dbt run` apenas para corrigir a documentação quando a remoção do comentário não altera a lógica SQL executada. A regeneração atualiza os artefatos de documentação e as dependências.

## Jinja e macros — conversões reutilizáveis

Uma macro gera código SQL durante a compilação do dbt; não é uma função executada pelo DuckDB. Exemplo em `macros/cast_decimal.sql`:

```sql
{% macro cast_decimal(coluna, precisao=18, escala=2) %}
    try_cast({{ coluna }} as decimal({{ precisao }}, {{ escala }}))
{% endmacro %}
```

### Formas de passar parâmetros

| Chamada da macro | Tipo de passagem |
|---|---|
| `cast_decimal('valor_bruto')` | Apenas parâmetro obrigatório. |
| `cast_decimal('valor_bruto', 18, 4)` | Parâmetros posicionais. |
| `cast_decimal('valor_bruto', escala=4)` | Parâmetro nomeado. |
| `cast_decimal(coluna='valor_bruto', precisao=20, escala=4)` | Todos os parâmetros nomeados. |

Quando omitimos os parâmetros opcionais, são utilizados os valores padrão definidos na macro. A chamada dentro do modelo utiliza `{{ ... }}`:

```sql
{{ cast_decimal('valor_bruto') }} as valor_bruto,
{{ cast_decimal('valor_creditos') }} as valor_creditos,
{{ cast_decimal('valor_liquido') }} as valor_liquido
```

Validação da estrutura e conferência do SQL gerado:

```bash
dbt parse
dbt compile --select stg_faturas
code target/compiled/nuvembr/models/staging/stg_faturas.sql
```

A aplicação da macro ao modelo, a compilação e a execução foram concluídas. Os testes foram executados; a inconsistência de negócio previamente conhecida permanece pendente de tratamento.


### Argumentos com e sem aspas

| Chamada | Interpretação |
|---|---|
| `cast_decimal('valor_bruto')` | String literal contendo o nome da coluna SQL. |
| `cast_decimal(coluna)` | Variável Jinja previamente definida, contendo o nome da coluna. |
| `cast_decimal(valor_bruto)` | Procura uma variável Jinja chamada `valor_bruto`; se indefinida, pode gerar SQL incompleto ou erro. |

### Whitespace control — controle de espaços e quebras de linha

Versão adotada em `macros/cast_decimal.sql`:

```sql
{% macro cast_decimal(coluna, precisao=18, escala=2) -%}
    try_cast({{ coluna }} as decimal({{ precisao }}, {{ escala }}))
{%- endmacro %}
```

| Sintaxe | Finalidade |
|---|---|
| `{%-` | Remove espaços e quebras de linha imediatamente anteriores ao bloco. |
| `-%}` | Remove espaços e quebras de linha imediatamente posteriores ao bloco. |
| `{{-` | Remove espaços anteriores à expressão. |
| `-}}` | Remove espaços posteriores à expressão. |

O ajuste elimina espaços produzidos pela macro, sem alterar a lógica SQL deste exemplo. Use com cuidado para não unir tokens SQL que precisam de separação.

### Validação da refatoração

| Comando | Finalidade |
|---|---|
| `dbt parse` | Validar a estrutura do projeto. |
| `dbt compile --select stg_faturas` | Inspecionar o SQL gerado pelo Jinja. |
| `dbt run --select stg_faturas` | Executar o modelo no banco. |
| `dbt test --select stg_faturas` | Validar as regras de qualidade configuradas. |

Compilar com sucesso não garante SQL válido no banco. Uma refatoração busca preservar o comportamento; os testes existentes ajudam a verificar isso, mas não comprovam igualdade integral dos dados.

### Jinja — variáveis, loops e condicionais

Conteúdo estudado teoricamente; aplicação de loops aos modelos permanece opcional, não realizada.

| Estrutura | Finalidade |
|---|---|
| `set` | Definir variáveis. |
| `for` / `endfor` | Percorrer uma coleção. |
| `if` / `endif` | Executar lógica condicional. |
| `loop.last` | Identificar a última iteração. |

Exemplo de geração dinâmica de SQL, evitando vírgula após a última coluna:

```sql
{% set colunas = ['valor_bruto', 'valor_creditos', 'valor_liquido'] %}

select
    {% for coluna in colunas %}
        {{ cast_decimal(coluna) }} as {{ coluna }}{% if not loop.last %},{% endif %}
    {% endfor %}
from {{ ref('raw_faturas') }}
```

SQL equivalente (formatação simplificada):

```sql
select
    try_cast(valor_bruto as decimal(18, 2)) as valor_bruto,
    try_cast(valor_creditos as decimal(18, 2)) as valor_creditos,
    try_cast(valor_liquido as decimal(18, 2)) as valor_liquido
from "dev"."main"."raw_faturas"
```

A variável `coluna` é passada sem aspas porque recebe o nome da coluna em cada iteração. `if not loop.last` insere vírgulas somente entre as expressões.

| Variável | Finalidade |
|---|---|
| `loop.first` | Identifica a primeira iteração. |
| `loop.last` | Identifica a última iteração. |
| `loop.index` | Índice começando em 1. |
| `loop.index0` | Índice começando em 0. |
| `loop.length` | Quantidade de elementos. |

Loops são úteis para muitas colunas, agregações repetitivas e indicadores. Para poucas colunas, prefira chamadas explícitas quando forem mais legíveis. Não é necessário alterar o `stg_faturas` para usar o loop deste exemplo.

---

## Complemento — Linux, WSL e Git

### Preparação do WSL (referência para um computador novo)

No PowerShell do Windows:

```powershell
wsl -l -v
wsl --install -d Ubuntu
```

No Ubuntu, após criar o usuário:

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y git python3-pip python3-venv unzip
```

`sudo` executa com privilégios administrativos; `apt` gerencia pacotes do Ubuntu. Em computador corporativo, respeite as permissões da empresa. O WSL permite executar ferramentas Linux no Windows; o VS Code pode conectar-se ao ambiente WSL. O disco C: fica em `/mnt/c`; a pasta pessoal Linux em `/home/usuario` (`~`).

| Comando | Finalidade |
|---|---|
| `ls` | Listar arquivos. |
| `touch arquivo` | Criar arquivo vazio ou atualizar sua data de modificação. |
| `nano arquivo` | Editar no terminal (Ctrl+O, Enter para salvar; Ctrl+X para sair). |
| `head -n 10 arquivo` | Mostrar as primeiras dez linhas. |
| `find . -iname 'nome*'` | Buscar nomes sem distinguir maiúsculas de minúsculas. |
| `grep -i 'texto' arquivo` | Buscar texto sem distinguir maiúsculas de minúsculas. |
| `cd "pasta com espaço"` | Acessar caminho com espaços; também é possível escapar espaços com barra invertida. |

### Git: branches e tags

| Comando | Finalidade |
|---|---|
| `git config --global user.name "nome"` | Definir identidade padrão dos commits. |
| `git config --global user.email "email"` | Definir e-mail padrão dos commits. |
| `git config --global init.defaultBranch main` | Definir branch inicial de novos repositórios, sem alterar clones existentes. |
| `git switch -c nome-branch` | Criar e acessar uma branch (`git checkout -b` é alternativa). |
| `git branch` | Listar branches locais. |
| `git tag nome` | Marcar o commit atual. |
| `git push -u origin nome-branch` | Publicar branch e configurar upstream. |
| `git push origin nome-tag` | Publicar uma tag específica. |

Uma branch avança com novos commits; uma tag normalmente permanece apontando para o mesmo commit. O manual original do case registra a tag `case-finalizado` como referência da versão SQL Server. Confira com `git tag -l` antes de utilizá-la. Prefixos `feat/`, `fix/`, `docs/` e `chore/` são convenções, não exigências do Git. Para autenticação HTTPS no GitHub, use um gerenciador de credenciais, login autorizado ou token apropriado, nunca a senha da conta ou um token versionado.

### Recriar o ambiente em outro computador

Após instalar as ferramentas acima, configure a identidade Git, clone o repositório, selecione a branch e recrie a venv na raiz, conforme as seções iniciais. Exemplo WSL:

```bash
mkdir -p ~/projetos
cd ~/projetos
git clone https://github.com/kaubatz/case_nuvembr.git
cd case_nuvembr
git switch feat/dbt-setup
python3 -m venv .venv
source .venv/bin/activate
python -m pip install dbt-duckdb duckdb-cli
mkdir -p ~/.dbt
code ~/.dbt/profiles.yml
```

Preencha o perfil dev/prod da seção 3 (caminhos `../dev.duckdb` e `../prod.duckdb`). Depois:

```bash
cd dbt/nuvembr
dbt deps
dbt debug
dbt run
```

O banco e o perfil local não vêm do Git. Não reutilize a venv de outro sistema operacional. A partir de `dbt/nuvembr`, a ativação da venv na raiz seria `source ../../.venv/bin/activate` no WSL. O manual anterior do Claude utilizava outra localização; aqui prevalece a estrutura deste manual. Em Ubuntu recente, a instalação global de bibliotecas Python pode ser bloqueada; prefira a venv. Se `dbt docs serve` não abrir o navegador no WSL (por exemplo, erro `gio`), abra a URL local no navegador do Windows.

## Complemento — DuckDB e construção de modelos

### CLI e DBeaver

| Comando na CLI | Finalidade |
|---|---|
| `.schema nome_tabela` | Inspecionar definição da relação, quando disponível. |
| `.mode csv` / `.mode markdown` | Alterar formato de saída. |
| `.output arquivo.csv` | Redirecionar a saída para arquivo. |
| `.output stdout` | Voltar a exibir resultados no terminal. |
| `COPY main.nome_tabela TO 'arquivo.csv' (HEADER, DELIMITER ',');` | Exportar tabela para CSV. |
| `SHOW ALL TABLES;` | Listar relações com informações de banco e schema. |

O DuckDB é um banco analítico embutido, sem necessidade de servidor dedicado. O arquivo local pode ser aberto por Python, CLI ou DBeaver. Evite abrir o mesmo arquivo para escrita simultaneamente em processos diferentes; encerre a conexão do DBeaver antes de executar dbt se houver bloqueio.

No DBeaver, escolha Nova conexão → DuckDB → caminho do arquivo → Test Connection; instale o driver JDBC quando solicitado. Exemplo para o DBeaver no Windows acessando o banco do WSL (substitua `usuario`):

```text
\\wsl.localhost\Ubuntu\home\usuario\projetos\case_nuvembr\dbt\dev.duckdb
```

No Linux nativo, use o caminho local. Em caso de incompatibilidade de formato de arquivo no SQLTools, confira a compatibilidade do driver; o DBeaver foi a alternativa registrada no laboratório anterior. Não é necessário instalar outro cliente se a CLI e o script Python já atendem.

### Fluxo para adicionar uma tabela

1. Declarar a tabela em `models/staging/_sources.yml`.
2. Criar `models/raw/raw_nome.sql` com `select * from {{ source('raw', 'nome') }}`.
3. Criar `models/staging/stg_nome.sql` com `ref('raw_nome')` e transformações explícitas.
4. Executar `dbt run --select raw_nome stg_nome` e inspecionar os dados.
5. Documentar granularidade, colunas e regras; adicionar testes no YAML e executar `dbt test --select stg_nome`.

`all_varchar = true` lê os campos do CSV como texto, deixando a tipagem para a Staging. A Raw materializada como tabela facilita a inspeção e preserva os valores de origem; `source()` aponta para a origem declarada e `ref()` conecta os modelos. O codegen gera metadados a partir de relações acessíveis ao adaptador, não de um CSV solto sem relação ou configuração de origem.

### Sintaxe DuckDB aplicada à Staging

```sql
try_cast(valor_bruto as decimal(18,2))
try_cast(competencia || '-01' as date) as competencia_data
try_cast(aberto_em as timestamp) - interval '3 hours'
```

`try_cast` retorna NULL quando uma conversão falha; valide esses casos com testes. Completar o dia permite representar uma competência mensal como data. Subtrair três horas é um ajuste fixo, não uma conversão genérica de fusos; confirme o fuso de cada campo antes de calcular durações.

### Decisões de modelagem do Nuvembr

O manual anterior e a cópia local dos modelos registram as seguintes transformações (não constituem auditoria da branch remota atual):

- `stg_consumo_diario`: deduplicação por `data`, `conta_id`, `produto`, `regiao`, priorizando `carregado_em` mais recente. O lote é atributo técnico. Em empate de horário, avaliar critério adicional determinístico.
- Padronização de `TB-dia` para `GB-dia`, multiplicando a quantidade por 1024 conforme a regra do case. Confirmar a coerência do preço unitário e da unidade de cobrança antes de calcular valores monetários.
- `stg_faturas`: preservar competência textual e criar `competencia_data`; marcar faturas não canceladas como válidas e identificar reemissões pelas referências `fatura_substituta_id` de outras faturas.
- `stg_tickets`: preservar o horário original de abertura, aplicar ajuste de três horas à abertura e calcular a duração. Confirmar a regra de fuso e testar durações negativas.

Exemplo da deduplicação e conversão utilizadas no consumo (trechos):

```sql
row_number() over (
    partition by data, conta_id, produto, regiao
    order by carregado_em desc
) as rn
```

```sql
case when unidade = 'TB-dia' then quantidade * 1024 else quantidade end as quantidade,
case when unidade = 'TB-dia' then 'GB-dia' else unidade end as unidade
```

Filtrar `rn = 1` após calcular a janela. O teste de chave composta garante unicidade, não a correção do registro escolhido.

### Faturas — proposta de correção ainda não aplicada neste laboratório

O manual do Claude sugere recalcular o líquido, preservando o valor de origem e uma flag. O teste singular já desenvolvido identifica inconsistências; não há confirmação de que a correção abaixo tenha sido aplicada à versão atual.

```sql
t.valor_bruto - t.valor_creditos as valor_liquido,
t.valor_liquido as valor_liquido_original,
abs(t.valor_bruto - t.valor_creditos - t.valor_liquido) > 0.01 as flag_liquido_recalculado
```

Validar a regra de negócio, a tolerância e o tratamento de nulos antes de alterar o modelo. Preservar o valor original permite auditar a divergência mesmo após corrigir o valor derivado.

## Apêndice — Plano de Data Quality do Nuvembr

Mapeamento das regras do case original em SQL Server para o dbt, adaptado do manual do Claude. A situação abaixo distingue transformação, teste e proposta; não representa uma nova execução de testes.

| Regra | Verificação | Proposta no dbt | Situação |
|---|---|---|---|
| DQ-01 | Consumo duplicado | Chave composta | Deduplicação existente; teste implementado na Raw (warn) e Staging (error). |
| DQ-02 | TB-dia não convertido | Testar ausência de TB-dia na Staging | Conversão existente; teste pendente. |
| DQ-03 | Kubernetes não faturado | Análise de divergências | Pendente. |
| DQ-04 | Líquido inconsistente | Teste de bruto menos créditos | Teste singular implementado; inconsistências detectadas; correção pendente de confirmação. |
| DQ-05 | Conta sem cliente | Teste de relacionamento | Implementado. |
| DQ-06 | Promocional no segundo mês | Sem teste de violação | Descartada no case original por ser padrão da campanha. |
| DQ-07 | SLA sem indisponibilidade | Flag informativa | A verificar. |
| DQ-08 | Crédito não descontado | Teste de conciliação, avaliar severidade | Pendente. |
| DQ-09 | Fuso dos tickets | Teste de duração negativa | Ajuste de horário registrado; teste pendente. |
| DQ-10 | Ticket anterior à conta | Flag informativa | A verificar. |

Os scripts originais `10_testes_stg.sql` e `20_testes_dw.sql` são referências para futuros testes singulares ou genéricos. Não transformar automaticamente toda análise ou flag em erro bloqueante: a severidade deve refletir a regra de negócio.

Fonte complementar: `MANUAL dbt claude.md`, seções Linux/WSL, Git, dbt, DuckDB, decisões do projeto, preparação do ambiente e regras DQ. Resultados numéricos de execução e configurações antigas não foram incorporados.


## Encerramento do Manual 1 — Fundamentos

A partir de materializações em profundidade e modelos incrementais, o estudo continua no arquivo `manual_dbt_avancado.md`. Os exercícios opcionais e pendentes registrados neste manual permanecem como referência.
