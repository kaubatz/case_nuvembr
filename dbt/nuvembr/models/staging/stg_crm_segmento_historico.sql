with origem as (
    select *
    from {{ref('raw_crm_segmento_historico')}}
)

, tipado as (
    select
        cliente_id,
        segmento,
        try_cast(valido_de as date) valido_de,
        try_cast(valido_ate as date) valido_ate,
        coalesce(try_cast(valido_ate as date),cast('9999-01-01' as date)) valido_ate_data,
        case when valido_ate is null then 1 else 0 end ativo
    from origem
)

select * from tipado
