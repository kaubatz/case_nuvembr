select conta_id, competencia_data
from {{ ref('int_conciliacao_mensal') }}
group by all
having count(*) > 1
