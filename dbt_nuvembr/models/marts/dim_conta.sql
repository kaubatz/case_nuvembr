select
    cast(row_number() over (order by conta_id) as integer) as conta_sk,
    conta_id,
    cliente_id,
    cnpj_raiz,
    data_criacao
from {{ ref('stg_billing_contas') }}
