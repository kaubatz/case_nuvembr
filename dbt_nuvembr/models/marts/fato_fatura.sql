select
    origem.fatura_id,
    {{ data_key('origem.competencia_data') }} as competencia_key,
    {{ data_key('origem.data_emissao') }} as emissao_key,
    contas.conta_sk,
    clientes.cliente_sk,
    origem.status,
    origem.valor_bruto,
    origem.valor_creditos,
    origem.valor_liquido,
    origem.valor_liquido_original,
    origem.is_valida,
    origem.is_reemissao,
    origem.flag_liquido_recalculado,
    origem.fatura_substituta_id
from {{ ref('int_faturas_enriquecidas') }} as origem
left join {{ ref('dim_conta') }} as contas using (conta_id)
left join {{ ref('dim_cliente') }} as clientes
    on origem.cliente_id = clientes.cliente_id
    and origem.segmento_valido_de = clientes.valido_de
