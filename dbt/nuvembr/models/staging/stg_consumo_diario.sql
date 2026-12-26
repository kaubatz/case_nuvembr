with origem as (
    {# select * from {{source('raw', 'consumo_diario')}} #}
    select * from {{ref('raw_consumo_diario')}}
),

tipado as (
    select 
        try_cast(data as date) as data,
        conta_id, 
        produto,
        regiao, 
        try_cast(quantidade as decimal(18,4)) as quantidade,
        unidade,
        try_cast(preco_unitario as decimal(18,6)) as preco_unitario,
        lote_id,
        try_cast(carregado_em as timestamp) as carregado_em
    from origem
),

dedup as(
    select *,
    row_number() over (partition by data, conta_id, produto, regiao
        order by carregado_em desc
    ) as rn
    from tipado
)

select 
    data,
    conta_id,
    produto,
    regiao,
    case when unidade = 'TB-dia' then quantidade * 1024 else quantidade end as quantidade,
    case when unidade = 'TB-dia' then 'GB-dia' else unidade end as unidade,
    preco_unitario,
    lote_id,
    carregado_em
from dedup
where rn = 1



