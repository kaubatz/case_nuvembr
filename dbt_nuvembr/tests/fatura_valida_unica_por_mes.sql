-- P-02: uma fatura válida por conta x competência
select conta_id, competencia
from {{ ref('stg_faturas') }}
where is_valida
group by all
having count(*) > 1
