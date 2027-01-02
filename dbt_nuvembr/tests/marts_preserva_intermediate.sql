-- Os fatos e as métricas não podem perder nem duplicar linhas ou valores
with comparacao as (
    select 'consumo: linhas' as teste, (select count(*) from {{ ref('int_consumo_enriquecido') }}) as esperado, (select count(*) from {{ ref('fato_consumo_diario') }}) as obtido
    union all
    select 'consumo: receita', (select sum(receita) from {{ ref('int_consumo_enriquecido') }}), (select sum(receita_medida) from {{ ref('fato_consumo_diario') }})
    union all
    select 'faturas: linhas', (select count(*) from {{ ref('int_faturas_enriquecidas') }}), (select count(*) from {{ ref('fato_fatura') }})
    union all
    select 'creditos: linhas', (select count(*) from {{ ref('int_creditos_enriquecidos') }}), (select count(*) from {{ ref('fato_credito') }})
    union all
    select 'tickets: linhas', (select count(*) from {{ ref('int_tickets_enriquecidos') }}), (select count(*) from {{ ref('fato_ticket') }})
    union all
    select 'conciliacao: linhas', (select count(*) from {{ ref('int_conciliacao_mensal') }}), (select count(*) from {{ ref('fato_conciliacao_mensal') }})
    union all
    select 'kpis: liquido', (select sum(valor_liquido) from {{ ref('fato_fatura') }} where is_valida), (select sum(receita_liquida) from {{ ref('vw_kpis_mensais') }})
    union all
    select 'segmentos: liquido', (select sum(valor_liquido) from {{ ref('fato_fatura') }} where is_valida), (select sum(receita_liquida) from {{ ref('vw_receita_mensal') }})
    union all
    select 'concentracao: liquido', (select sum(valor_liquido) from {{ ref('fato_fatura') }} where is_valida), (select sum(receita_liquida) from {{ ref('vw_concentracao_clientes') }})
)

select * from comparacao
where esperado is distinct from obtido
