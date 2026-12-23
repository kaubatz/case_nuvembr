with origem as (
    select *
    from {{ref('raw_crm_clientes')}}
)

, tipado as (
    select 
        cliente_id,
        razao_social,
        cnpj_raiz,
        segmento,
        canal,
        uf,
        try_cast(data_inicio as date) data_inicio
    from origem
)

select * from tipado