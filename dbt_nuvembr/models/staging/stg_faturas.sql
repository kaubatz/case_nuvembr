with tipado as (
    select
        fatura_id,
        conta_id,
        competencia,
        cast(competencia || '-01' as date) as competencia_data,
        cast(valor_bruto as decimal(14, 2)) as valor_bruto,
        cast(valor_creditos as decimal(14, 2)) as valor_creditos,
        cast(valor_liquido as decimal(14, 2)) as valor_liquido_original,
        status,
        cast(data_emissao as date) as data_emissao,
        fatura_substituta_id
    from {{ source('raw', 'faturas') }}
)

select
    fatura_id,
    conta_id,
    competencia,
    competencia_data,
    valor_bruto,
    valor_creditos,
    -- DQ-04: há faturas com o crédito somado em vez de subtraído
    valor_bruto - valor_creditos as valor_liquido,
    valor_liquido_original,
    abs(valor_liquido_original - (valor_bruto - valor_creditos)) > 0.01 as flag_liquido_recalculado,
    status,
    status <> 'CANCELADA' as is_valida,
    data_emissao,
    fatura_substituta_id,
    exists (
        select 1 from tipado as cancelada
        where cancelada.fatura_substituta_id = tipado.fatura_id
    ) as is_reemissao
from tipado
