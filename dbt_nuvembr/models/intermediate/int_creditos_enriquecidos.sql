select
    creditos.*,
    contas.cliente_id,
    -- P-10: segmento vigente no último dia da competência
    historico.segmento,
    historico.valido_de as segmento_valido_de,
    -- P-03: o 2º mês é regra da campanha (DQ-06 descartada); marcado só para acompanhamento
    creditos.tipo = 'PROMOCIONAL'
        and creditos.competencia_data > date_trunc('month', clientes.data_inicio) as flag_credito_fora_regra,
    -- DQ-07: crédito SLA para ticket que não é de indisponibilidade
    creditos.tipo = 'SLA'
        and coalesce(tickets.categoria, '') <> 'Indisponibilidade' as flag_sla_sem_indisponibilidade
from {{ ref('stg_creditos') }} as creditos
left join {{ ref('stg_billing_contas') }} as contas using (conta_id)
left join {{ ref('stg_crm_clientes') }} as clientes
    on contas.cliente_id = clientes.cliente_id
left join {{ ref('stg_tickets') }} as tickets
    on creditos.ticket_id = tickets.ticket_id
left join {{ ref('stg_crm_segmento_historico') }} as historico
    on contas.cliente_id = historico.cliente_id
    and last_day(creditos.competencia_data) between historico.valido_de and historico.valido_ate_fim
