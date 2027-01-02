with tipado as (
    select
        cast(data as date) as data,
        conta_id,
        produto,
        regiao,
        cast(quantidade as decimal(18, 4)) as quantidade_original,
        unidade as unidade_original,
        cast(preco_unitario as decimal(12, 6)) as preco_unitario,
        lote_id,
        cast(carregado_em as timestamp) as carregado_em
    from {{ source('raw', 'consumo_diario') }}
),

sem_duplicidade as (
    -- DQ-01: dia carregado em 2 lotes; vale a carga mais recente
    select *
    from tipado
    qualify row_number() over (
        partition by data, conta_id, produto, regiao
        order by carregado_em desc, lote_id desc
    ) = 1
),

convertido as (
    -- DQ-02: quantidade em TB-dia com preço por GB-dia
    select
        *,
        unidade_original = 'TB-dia' as flag_unidade_convertida,
        case when unidade_original = 'TB-dia' then quantidade_original * 1024 else quantidade_original end as quantidade,
        case when unidade_original = 'TB-dia' then 'GB-dia' else unidade_original end as unidade
    from sem_duplicidade
)

select
    data,
    conta_id,
    produto,
    regiao,
    quantidade,
    unidade,
    preco_unitario,
    quantidade * preco_unitario as receita,
    quantidade_original,
    unidade_original,
    flag_unidade_convertida,
    lote_id,
    carregado_em
from convertido
