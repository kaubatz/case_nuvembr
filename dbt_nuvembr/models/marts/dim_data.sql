with dias as (
    select cast(dia as date) as data
    from generate_series(date '2025-01-01', date '2026-12-31', interval 1 day) as serie(dia)
)

select
    {{ data_key('data') }} as data_key,
    data,
    year(data) as ano,
    quarter(data) as trimestre,
    month(data) as mes,
    ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'][month(data)] as nome_mes,
    strftime(data, '%Y-%m') as ano_mes,
    cast(date_trunc('month', data) as date) as primeiro_dia_mes,
    last_day(data) as ultimo_dia_mes,
    isodow(data) as dia_semana,
    ['segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', 'domingo'][isodow(data)] as nome_dia_semana
from dias
