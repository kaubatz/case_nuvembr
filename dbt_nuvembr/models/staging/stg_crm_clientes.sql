select
    cliente_id,
    razao_social,
    replace(cnpj_raiz, '.', '') as cnpj_raiz,
    segmento as segmento_atual,
    canal,
    uf,
    cast(data_inicio as date) as data_inicio
from {{ source('raw', 'crm_clientes') }}
