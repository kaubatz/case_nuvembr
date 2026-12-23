with origem as(
    select *
    from {{ref('raw_billing_contas')}}
)

, tipado as (
    select
        conta_id, 
        cliente_id,
        replace(cnpj_raiz, '.','') cnpj_raiz,
        try_cast(data_criacao as date) data_criacao
    from origem 
)

select 
    a.conta_id,
    coalesce(a.cliente_id, b.cliente_id) cliente_id,
    a.cnpj_raiz,
    a.data_criacao
from tipado a
    left join {{ref('stg_crm_clientes')}} b on a.cnpj_raiz = b.cnpj_raiz