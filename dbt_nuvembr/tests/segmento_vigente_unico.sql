-- P-05: exatamente um segmento vigente por cliente
select cliente_id
from {{ ref('stg_crm_segmento_historico') }}
group by cliente_id
having count(*) filter (where is_vigente) <> 1
