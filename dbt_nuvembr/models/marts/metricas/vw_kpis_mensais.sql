with faturas as (
    select
        competencia_key,
        sum(valor_bruto) as receita_bruta,
        sum(valor_creditos) as creditos_aplicados,
        sum(valor_liquido) as receita_liquida,
        coalesce(sum(valor_liquido) filter (where status = 'VENCIDA'), 0) as inadimplencia
    from {{ ref('fato_fatura') }}
    where is_valida
    group by competencia_key
),

creditos as (
    select
        competencia_key,
        sum(valor) filter (where tipo = 'PROMOCIONAL') as creditos_promocional,
        sum(valor) filter (where tipo = 'SLA') as creditos_sla,
        sum(valor) filter (where tipo = 'COMERCIAL') as creditos_comercial,
        sum(valor) filter (where flag_sla_sem_indisponibilidade) as creditos_a_revisar
    from {{ ref('fato_credito') }}
    group by competencia_key
),

clientes as (
    select
        competencia_key,
        count(*) filter (where is_ativo) as clientes_ativos,
        count(*) filter (where receita_bruta_mes_anterior > 0 and not is_ativo) as clientes_churn,
        coalesce(sum(receita_bruta_mes_anterior) filter (where not is_ativo), 0) as receita_perdida_churn,
        -- NRR: inclui quem saiu e exclui quem entrou no mês
        sum(receita_bruta) filter (where receita_bruta_mes_anterior > 0)
            / nullif(sum(receita_bruta_mes_anterior), 0) as nrr
    from {{ ref('vw_cliente_mes') }}
    group by competencia_key
),

novos as (
    select {{ data_key("date_trunc('month', data_inicio)") }} as competencia_key, count(*) as clientes_novos
    from {{ ref('dim_cliente') }}
    where is_vigente
    group by all
),

conciliacao as (
    select
        competencia_key,
        sum(diferenca_medido_faturado) filter (where status_conciliacao = 'FATURADO A MENOR') as receita_nao_faturada,
        sum(credito_nao_aplicado) as credito_nao_aplicado
    from {{ ref('fato_conciliacao_mensal') }}
    group by competencia_key
)

select
    datas.ano_mes as competencia,
    competencia_key,
    faturas.receita_bruta,
    faturas.creditos_aplicados,
    faturas.receita_liquida,
    faturas.receita_liquida
        / nullif(lag(faturas.receita_liquida) over (order by competencia_key), 0) - 1 as crescimento_mom,
    clientes.clientes_ativos,
    coalesce(novos.clientes_novos, 0) as clientes_novos,
    clientes.clientes_churn,
    clientes.receita_perdida_churn,
    round(clientes.nrr, 4) as nrr,
    coalesce(creditos.creditos_promocional, 0) as creditos_promocional,
    coalesce(creditos.creditos_sla, 0) as creditos_sla,
    coalesce(creditos.creditos_comercial, 0) as creditos_comercial,
    coalesce(creditos.creditos_a_revisar, 0) as creditos_a_revisar,
    faturas.creditos_aplicados / nullif(faturas.receita_bruta, 0) as pct_creditos_sobre_bruto,
    coalesce(conciliacao.receita_nao_faturada, 0) as receita_nao_faturada,
    coalesce(conciliacao.credito_nao_aplicado, 0) as credito_nao_aplicado,
    faturas.inadimplencia
from faturas
join {{ ref('dim_data') }} as datas on competencia_key = datas.data_key
left join creditos using (competencia_key)
left join clientes using (competencia_key)
left join novos using (competencia_key)
left join conciliacao using (competencia_key)
