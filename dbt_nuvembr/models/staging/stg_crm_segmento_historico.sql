select
    cliente_id,
    segmento,
    cast(valido_de as date) as valido_de,
    cast(valido_ate as date) as valido_ate,
    coalesce(cast(valido_ate as date), date '9999-12-31') as valido_ate_fim,
    valido_ate is null as is_vigente
from {{ source('raw', 'crm_segmento_historico') }}
