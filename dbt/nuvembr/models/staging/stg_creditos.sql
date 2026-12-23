with origem as (
    select *
    from {{ref('raw_creditos')}}
)

, tipado as (
    select
        credito_id,
        conta_id,
        competencia,
        try_cast(competencia||'-01' as date) competencia_mes,
        tipo,
        try_cast(valor as decimal(18,2)) valor,
        descricao,
        case when tipo = 'SLA' then substring(descricao,position('TK' in descricao),position('TK' in descricao)+8) else null end ticket_sla
    from origem
)

select * from tipado