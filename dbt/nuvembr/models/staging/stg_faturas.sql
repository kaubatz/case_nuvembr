with origem as (
    select *
    from {{ref('raw_faturas')}}
)

, tipado as (
    select
        fatura_id,
        conta_id, 
        competencia,
        try_cast(concat(competencia,'-01') as date) competencia_data,
        
        {{ cast_decimal('valor_bruto') }} as valor_bruto,
        {{ cast_decimal('valor_creditos') }} as valor_creditos,
        {{ cast_decimal('valor_liquido') }} as valor_liquido,

        {#
        try_cast(valor_bruto as decimal(18,2)) valor_bruto,
        try_cast(valor_creditos as decimal(18,2)) valor_creditos,
        try_cast(valor_liquido as decimal(18,2)) valor_liquido,
        #}

        status,
        try_cast(data_emissao as date) data_emissao,
        fatura_substituta_id
    from origem
)

, substituidas as (
    select distinct fatura_substituta_id as fatura_id
    from tipado
    where fatura_substituta_id is not null
)

select 
    t.fatura_id,
    t.conta_id,
    t.competencia,
    t.competencia_data,
    t.valor_bruto,
    t.valor_creditos,
    t.valor_liquido,
    t.status,
    t.status <> 'CANCELADA' as is_valida,
    s.fatura_id is not null as is_reemissao,
    t.data_emissao
from tipado t
left join substituidas s on s.fatura_id = t.fatura_id   