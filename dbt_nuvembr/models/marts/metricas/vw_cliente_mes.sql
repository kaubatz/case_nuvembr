select
    cliente_id,
    {{ data_key('competencia_data') }} as competencia_key,
    strftime(competencia_data, '%Y-%m') as competencia,
    receita_bruta,
    receita_liquida,
    receita_bruta_mes_anterior,
    is_ativo
from {{ ref('int_cliente_mensal') }}
