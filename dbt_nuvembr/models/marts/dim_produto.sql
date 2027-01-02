with produtos as (
    select distinct produto, unidade, preco_unitario
    from {{ ref('stg_consumo_diario') }}
)

select
    cast(row_number() over (order by produto) as integer) as produto_sk,
    produto,
    case produto
        when 'VM_COMPUTE' then 'Computação'
        when 'KUBERNETES' then 'Kubernetes'
        when 'BLOCK_STORAGE' then 'Armazenamento'
        when 'OBJECT_STORAGE' then 'Armazenamento'
        when 'DATABASE' then 'Banco de dados'
        when 'EGRESS' then 'Rede'
        else 'Outros'
    end as categoria,
    unidade as unidade_base,
    preco_unitario
from produtos
