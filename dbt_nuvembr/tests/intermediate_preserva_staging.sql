-- Os cruzamentos não podem perder nem duplicar linhas ou valores
with comparacao as (
    select 'consumo: linhas' as teste, (select count(*) from {{ ref('stg_consumo_diario') }}) as esperado, (select count(*) from {{ ref('int_consumo_enriquecido') }}) as obtido
    union all
    select 'faturas: linhas', (select count(*) from {{ ref('stg_faturas') }}), (select count(*) from {{ ref('int_faturas_enriquecidas') }})
    union all
    select 'creditos: linhas', (select count(*) from {{ ref('stg_creditos') }}), (select count(*) from {{ ref('int_creditos_enriquecidos') }})
    union all
    select 'tickets: linhas', (select count(*) from {{ ref('stg_tickets') }}), (select count(*) from {{ ref('int_tickets_enriquecidos') }})
    union all
    select 'conciliacao: bruto', (select sum(valor_bruto) from {{ ref('stg_faturas') }} where is_valida), (select sum(valor_bruto_faturado) from {{ ref('int_conciliacao_mensal') }})
    union all
    select 'conciliacao: creditos', (select sum(valor) from {{ ref('stg_creditos') }}), (select sum(creditos_concedidos) from {{ ref('int_conciliacao_mensal') }})
    union all
    select 'cliente mensal: liquido', (select sum(valor_liquido) from {{ ref('stg_faturas') }} where is_valida), (select sum(receita_liquida) from {{ ref('int_cliente_mensal') }})
)

select * from comparacao
where esperado is distinct from obtido
