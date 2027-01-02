select
    credito_id,
    conta_id,
    competencia,
    cast(competencia || '-01' as date) as competencia_data,
    tipo,
    cast(valor as decimal(14, 2)) as valor,
    descricao,
    nullif(regexp_extract(descricao, 'TK-\d+'), '') as ticket_id
from {{ source('raw', 'creditos') }}
