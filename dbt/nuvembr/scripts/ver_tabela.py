import duckdb

con = duckdb.connect('dev.duckdb')
r1 = con.sql('select distinct unidade from main.stg_consumo_diario').fetchall()
print('unidades:', r1)
r2 = con.sql('select count(*) from main.stg_consumo_diario').fetchall()
print('total linhas:', r2)