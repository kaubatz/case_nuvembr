-- SCD2: uma linha por cliente x período do segmento
select
    cast(row_number() over (order by historico.cliente_id, historico.valido_de) as integer) as cliente_sk,
    historico.cliente_id,
    clientes.razao_social,
    clientes.cnpj_raiz,
    clientes.canal,
    clientes.uf,
    clientes.data_inicio,
    historico.segmento,
    historico.valido_de,
    historico.valido_ate_fim as valido_ate,
    historico.is_vigente
from {{ ref('stg_crm_segmento_historico') }} as historico
join {{ ref('stg_crm_clientes') }} as clientes using (cliente_id)
