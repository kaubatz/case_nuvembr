select
    origem.credito_id,
    {{ data_key('origem.competencia_data') }} as competencia_key,
    contas.conta_sk,
    clientes.cliente_sk,
    origem.tipo,
    origem.valor,
    origem.ticket_id,
    origem.flag_credito_fora_regra,
    origem.flag_sla_sem_indisponibilidade
from {{ ref('int_creditos_enriquecidos') }} as origem
left join {{ ref('dim_conta') }} as contas using (conta_id)
left join {{ ref('dim_cliente') }} as clientes
    on origem.cliente_id = clientes.cliente_id
    and origem.segmento_valido_de = clientes.valido_de
