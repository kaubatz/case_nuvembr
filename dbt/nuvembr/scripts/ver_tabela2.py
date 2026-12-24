import sys
import duckdb
from pathlib import Path

if len(sys.argv) < 2:
    print("Uso: python3 ver_tabela.py nome_da_tabela")
    sys.exit(1)

tabela = sys.argv[1]
# con = duckdb.connect('dev.duckdb')

db_path = Path(__file__).resolve().parents[2] / "dev.duckdb"

con = duckdb.connect(str(db_path), read_only=True)

print(f"--- {tabela}: 5 primeiras linhas ---")
con.sql(f"select * from main.{tabela} limit 5").show()

print(f"\n--- {tabela}: total de linhas ---")
con.sql(f"select count(*) from main.{tabela}").show()

print(f"\n--- {tabela}: colunas e tipos ---")
con.sql(f"describe main.{tabela}").show()