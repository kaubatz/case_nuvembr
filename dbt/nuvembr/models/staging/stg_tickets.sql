with origem as (
    select *
    from {{ref('raw_tickets')}}
)

, tipado as (
    select
        ticket_id,
        conta_id,
        try_cast(aberto_em as datetime) aberto_em,
        try_cast(resolvido_em as datetime) resolvido_em,
        severidade,
        categoria
    from origem
)


, tz as (
    select 
        ticket_id,
        conta_id,
        aberto_em aberto_em_orig,
        aberto_em - interval '3 hours' aberto_em,
        resolvido_em,
        severidade,
        categoria
    from tipado
)

select 
    ticket_id,
    conta_id,
    aberto_em_orig,
    aberto_em,
    resolvido_em,
    datediff('m', aberto_em, resolvido_em) /60.0 tempo_resolucao_horas,
    severidade,
    categoria
from tz