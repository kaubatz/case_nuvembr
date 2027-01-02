-- DQ-01: uma linha por dia x conta x produto x região
select data, conta_id, produto, regiao
from {{ ref('stg_consumo_diario') }}
group by all
having count(*) > 1
