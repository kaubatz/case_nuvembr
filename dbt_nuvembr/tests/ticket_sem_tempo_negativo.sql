-- DQ-09: nenhum ticket resolvido antes de abrir
select ticket_id, horas_resolucao
from {{ ref('stg_tickets') }}
where horas_resolucao < 0
