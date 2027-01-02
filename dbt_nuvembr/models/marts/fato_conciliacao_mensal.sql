select
    contas.conta_sk,
    {{ data_key('origem.competencia_data') }} as competencia_key,
    clientes.cliente_sk,
    origem.fatura_id,
    origem.receita_medida,
    origem.receita_medida_kubernetes,
    origem.valor_bruto_faturado,
    origem.diferenca_medido_faturado,
    origem.creditos_concedidos,
    origem.creditos_na_fatura,
    origem.credito_nao_aplicado,
    origem.status_conciliacao
from {{ ref('int_conciliacao_mensal') }} as origem
left join {{ ref('dim_conta') }} as contas using (conta_id)
-- P-10: versão do cliente vigente no último dia da competência
left join {{ ref('dim_cliente') }} as clientes
    on origem.cliente_id = clientes.cliente_id
    and last_day(origem.competencia_data) between clientes.valido_de and clientes.valido_ate
