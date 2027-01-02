select
    origem.ticket_id,
    {{ data_key('origem.aberto_em') }} as abertura_key,
    contas.conta_sk,
    clientes.cliente_sk,
    origem.aberto_em,
    origem.resolvido_em,
    origem.horas_resolucao,
    origem.severidade,
    origem.severidade_nivel,
    origem.categoria,
    origem.flag_ticket_antes_da_conta,
    origem.tem_credito_sla
from {{ ref('int_tickets_enriquecidos') }} as origem
left join {{ ref('dim_conta') }} as contas using (conta_id)
left join {{ ref('dim_cliente') }} as clientes
    on origem.cliente_id = clientes.cliente_id
    and origem.segmento_valido_de = clientes.valido_de
