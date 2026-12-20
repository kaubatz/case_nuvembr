with origem as (
    select * from {{source('raw', 'faturas')}}
)