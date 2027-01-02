with receita as (
    select clientes.cliente_id, sum(faturas.valor_liquido) as receita_liquida
    from {{ ref('fato_fatura') }} as faturas
    join {{ ref('dim_cliente') }} as clientes using (cliente_sk)
    where faturas.is_valida
    group by clientes.cliente_id
),

ranking as (
    select
        cliente_id,
        receita_liquida,
        row_number() over ordem as posicao,
        receita_liquida / sum(receita_liquida) over () as participacao,
        sum(receita_liquida) over (ordem rows unbounded preceding)
            / sum(receita_liquida) over () as participacao_acumulada
    from receita
    window ordem as (order by receita_liquida desc, cliente_id)
)

select
    ranking.posicao,
    cliente_id,
    clientes.razao_social,
    clientes.segmento as segmento_atual,
    ranking.receita_liquida,
    ranking.participacao,
    ranking.participacao_acumulada
from ranking
join {{ ref('dim_cliente') }} as clientes using (cliente_id)
where clientes.is_vigente
