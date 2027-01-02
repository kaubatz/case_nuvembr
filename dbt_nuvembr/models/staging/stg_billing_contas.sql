with contas as (
    select
        conta_id,
        cliente_id,
        replace(cnpj_raiz, '.', '') as cnpj_raiz,
        cast(data_criacao as date) as data_criacao
    from {{ source('raw', 'billing_contas') }}
)

select
    contas.conta_id,
    -- DQ-05: conta sem cliente é recuperada pelo CNPJ
    coalesce(contas.cliente_id, clientes.cliente_id) as cliente_id,
    contas.cnpj_raiz,
    contas.data_criacao
from contas
left join {{ ref('stg_crm_clientes') }} as clientes
    on contas.cnpj_raiz = clientes.cnpj_raiz
    and contas.cliente_id is null
