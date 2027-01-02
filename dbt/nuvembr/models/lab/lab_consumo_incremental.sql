{{
    config(
        materialized='incremental',
        incremental_strategy='delete+insert',
        unique_key=['data', 'conta_id', 'produto', 'regiao'],
        on_schema_change='sync_all_columns'        
)}}

select *
    , cast( coalesce(quantidade,0)* coalesce(preco_unitario,0) as decimal(18,4)) valor_consumo
    , year(data) ano_consumo
    
from {{ref('stg_consumo_diario')}}

{% if is_incremental() %}

    {% if var('backfill_ini', none) is not none and var('backfill_fin', none) is not none %}
        where data >= cast('{{ var("backfill_ini") }}' as date)
            and data < cast('{{ var("backfill_fin") }}' as date)
    {% else %}

        where data >= (
            select max(data) - interval '{{var("dias_reprocessamento")}} days'
            from {{this}}
            )
    {% endif %}
{% endif %}