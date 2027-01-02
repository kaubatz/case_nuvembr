-- Conta x competência: consumo medido x valor faturado x créditos
with medido as (
    select
        conta_id,
        cast(date_trunc('month', data) as date) as competencia_data,
        round(sum(receita), 2) as receita_medida,
        round(coalesce(sum(receita) filter (where produto = 'KUBERNETES'), 0), 2) as receita_medida_kubernetes
    from {{ ref('stg_consumo_diario') }}
    group by all
),

faturado as (
    select conta_id, competencia_data, fatura_id, valor_bruto, valor_creditos
    from {{ ref('stg_faturas') }}
    where is_valida
),

creditos as (
    select conta_id, competencia_data, sum(valor) as creditos_concedidos
    from {{ ref('stg_creditos') }}
    group by all
),

base as (
    select
        conta_id,
        competencia_data,
        faturado.fatura_id,
        medido.receita_medida is null as sem_consumo,
        coalesce(medido.receita_medida, 0) as receita_medida,
        coalesce(medido.receita_medida_kubernetes, 0) as receita_medida_kubernetes,
        coalesce(faturado.valor_bruto, 0) as valor_bruto_faturado,
        coalesce(medido.receita_medida, 0) - coalesce(faturado.valor_bruto, 0) as diferenca_medido_faturado,
        coalesce(creditos.creditos_concedidos, 0) as creditos_concedidos,
        coalesce(faturado.valor_creditos, 0) as creditos_na_fatura
    from medido
    full join faturado using (conta_id, competencia_data)
    -- full join: crédito em mês sem consumo nem fatura também aparece
    full join creditos using (conta_id, competencia_data)
)

select
    base.conta_id,
    contas.cliente_id,
    base.competencia_data,
    base.fatura_id,
    base.receita_medida,
    base.receita_medida_kubernetes,
    base.valor_bruto_faturado,
    base.diferenca_medido_faturado,
    base.creditos_concedidos,
    base.creditos_na_fatura,
    -- DQ-08: crédito concedido e não descontado
    base.creditos_concedidos - base.creditos_na_fatura as credito_nao_aplicado,
    -- DQ-03: faturado a menor é receita não cobrada; tolerância de R$ 0,05
    case
        when base.fatura_id is null then 'SEM FATURA'
        when base.sem_consumo then 'SEM CONSUMO'
        when base.diferenca_medido_faturado > 0.05 then 'FATURADO A MENOR'
        when base.diferenca_medido_faturado < -0.05 then 'FATURADO A MAIOR'
        else 'OK'
    end as status_conciliacao
from base
left join {{ ref('stg_billing_contas') }} as contas using (conta_id)
