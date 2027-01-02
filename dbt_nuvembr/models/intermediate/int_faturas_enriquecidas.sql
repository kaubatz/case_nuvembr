select
    faturas.*,
    contas.cliente_id,
    -- P-10: segmento vigente no último dia da competência
    historico.segmento,
    historico.valido_de as segmento_valido_de
from {{ ref('stg_faturas') }} as faturas
left join {{ ref('stg_billing_contas') }} as contas using (conta_id)
left join {{ ref('stg_crm_segmento_historico') }} as historico
    on contas.cliente_id = historico.cliente_id
    and last_day(faturas.competencia_data) between historico.valido_de and historico.valido_ate_fim
