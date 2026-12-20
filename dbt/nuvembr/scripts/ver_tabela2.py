import sys
import duckdb

if len(sys.argv) < 2:
    print("Uso: python3 ver_tabela.py nome_da_tabela")
    sys.exit(1)

tabela = sys.argv[1]
con = duckdb.connect('dev.duckdb')

print(f"--- {tabela}: 5 primeiras linhas ---")
con.sql(f"select * from main.{tabela} limit 5").show()

print(f"\n--- {tabela}: total de linhas ---")
con.sql(f"select count(*) from main.{tabela}").show()

print(f"\n--- {tabela}: colunas e tipos ---")
con.sql(f"describe main.{tabela}").show()