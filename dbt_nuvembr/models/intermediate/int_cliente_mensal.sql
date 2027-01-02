-- Cliente x competência, com todos os meses: sem a linha de receita 0, o cliente que saiu sumiria do churn
with receita as (
    select
        cliente_id,
        competencia_data,
        sum(valor_bruto) as receita_bruta,
        sum(valor_liquido) as receita_liquida
    from {{ ref('int_faturas_enriquecidas') }}
    where is_valida
    group by all
),

grade as (
    select clientes.cliente_id, meses.competencia_data
    from {{ ref('stg_crm_clientes') }} as clientes
    cross join (select distinct competencia_data from receita) as meses
)

select
    cliente_id,
    competencia_data,
    coalesce(receita.receita_bruta, 0) as receita_bruta,
    coalesce(receita.receita_liquida, 0) as receita_liquida,
    -- P-13: base do churn e do NRR
    lag(coalesce(receita.receita_bruta, 0), 1, 0) over (
        partition by cliente_id order by competencia_data
    ) as receita_bruta_mes_anterior,
    coalesce(receita.receita_bruta, 0) > 0 as is_ativo
from grade
left join receita using (cliente_id, competencia_data)
