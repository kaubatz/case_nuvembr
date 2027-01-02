select
    datas.ano_mes as mes_abertura,
    count(*) as chamados,
    count(*) filter (where tickets.severidade_nivel = 1) as chamados_s1,
    count(*) filter (where tickets.categoria = 'Indisponibilidade') as chamados_indisponibilidade,
    count(*) filter (where tickets.tem_credito_sla) as chamados_com_credito_sla,
    avg(tickets.horas_resolucao) as media_horas_resolucao
from {{ ref('fato_ticket') }} as tickets
join {{ ref('dim_data') }} as datas on tickets.abertura_key = datas.data_key
-- DQ-10: vínculo com a conta é suspeito
where not tickets.flag_ticket_antes_da_conta
group by all
