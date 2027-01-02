select
    tickets.*,
    contas.cliente_id,
    historico.segmento,
    historico.valido_de as segmento_valido_de,
    -- DQ-10: provável vínculo errado na ferramenta de suporte
    cast(tickets.aberto_em as date) < contas.data_criacao as flag_ticket_antes_da_conta,
    exists (
        select 1 from {{ ref('stg_creditos') }} as creditos
        where creditos.tipo = 'SLA' and creditos.ticket_id = tickets.ticket_id
    ) as tem_credito_sla
from {{ ref('stg_tickets') }} as tickets
left join {{ ref('stg_billing_contas') }} as contas using (conta_id)
left join {{ ref('stg_crm_segmento_historico') }} as historico
    on contas.cliente_id = historico.cliente_id
-- P-11: ticket anterior ao cliente fica com o primeiro segmento dele
qualify row_number() over (
    partition by tickets.ticket_id
    order by
        cast(tickets.aberto_em as date) between historico.valido_de and historico.valido_ate_fim desc,
        historico.valido_de
) = 1
