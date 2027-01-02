select
    {{ data_key('origem.data') }} as data_key,
    contas.conta_sk,
    clientes.cliente_sk,
    produtos.produto_sk,
    origem.regiao,
    origem.quantidade,
    origem.receita as receita_medida,
    origem.flag_unidade_convertida,
    origem.lote_id
from {{ ref('int_consumo_enriquecido') }} as origem
left join {{ ref('dim_conta') }} as contas using (conta_id)
left join {{ ref('dim_cliente') }} as clientes
    on origem.cliente_id = clientes.cliente_id
    and origem.segmento_valido_de = clientes.valido_de
left join {{ ref('dim_produto') }} as produtos using (produto)
