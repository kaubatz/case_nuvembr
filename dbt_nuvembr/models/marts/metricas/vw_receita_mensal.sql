select
    datas.ano_mes as competencia,
    faturas.competencia_key,
    clientes.segmento,
    count(*) as faturas,
    count(distinct clientes.cliente_id) as clientes,
    sum(faturas.valor_bruto) as receita_bruta,
    sum(faturas.valor_creditos) as creditos_aplicados,
    sum(faturas.valor_liquido) as receita_liquida
from {{ ref('fato_fatura') }} as faturas
join {{ ref('dim_data') }} as datas on faturas.competencia_key = datas.data_key
join {{ ref('dim_cliente') }} as clientes using (cliente_sk)
where faturas.is_valida
group by all
