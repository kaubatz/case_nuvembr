with tipado as (
    select
        ticket_id,
        conta_id,
        strptime(aberto_em, '%Y-%m-%dT%H:%M:%SZ') as aberto_em_utc,
        cast(resolvido_em as timestamp) as resolvido_em,
        severidade,
        categoria
    from {{ source('raw', 'tickets') }}
),

fuso_local as (
    -- DQ-09: aberto_em vem em UTC e resolvido_em em UTC-3
    select *, aberto_em_utc - interval 3 hour as aberto_em
    from tipado
)

select
    ticket_id,
    conta_id,
    aberto_em,
    aberto_em_utc,
    resolvido_em,
    date_diff('minute', aberto_em, resolvido_em) / 60.0 as horas_resolucao,
    severidade,
    cast(right(severidade, 1) as integer) as severidade_nivel,
    categoria
from fuso_local
