import duckdb

con = duckdb.connect('dev.duckdb')
r1 = con.sql('select distinct segmento from main.stg_crm_clientes').fetchall()
print('unidades:', r1)
r2 = con.sql('select count(*) from main.stg_crm_clientes').fetchall()
print('total linhas:', r2)