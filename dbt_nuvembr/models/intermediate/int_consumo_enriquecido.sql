select
    consumo.*,
    contas.cliente_id,
    -- P-05: segmento que o cliente tinha no dia do consumo
    historico.segmento,
    historico.valido_de as segmento_valido_de
from {{ ref('stg_consumo_diario') }} as consumo
left join {{ ref('stg_billing_contas') }} as contas using (conta_id)
left join {{ ref('stg_crm_segmento_historico') }} as historico
    on contas.cliente_id = historico.cliente_id
    and consumo.data between historico.valido_de and historico.valido_ate_fim
