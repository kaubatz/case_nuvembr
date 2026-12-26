SELECT
    fatura_id,
    valor_bruto,
    valor_creditos,
    valor_liquido,
    valor_bruto - valor_creditos as valor_liquido_esperado,
    abs(valor_bruto - valor_creditos - valor_liquido) diferenca
from {{ref('stg_faturas')}}
where abs(valor_bruto - valor_creditos - valor_liquido) > 0.05