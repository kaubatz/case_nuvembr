"""Carrega o último arquivo recebido de cada tipo no schema raw. Uso: python3 ingestao/carregar_raw.py"""
import sys

import duckdb

from receber_csv import LAYOUTS, RAIZ
from validar_csv import ultimos_recebidos

BANCO = RAIZ / "nuvembr.duckdb"


def carregar(arquivos, banco=BANCO):
    """Recria raw.<tipo> para cada {tipo: caminho}. Devolve {tipo: linhas}."""
    with duckdb.connect(str(banco)) as con:
        # uma transação só: se um arquivo falhar, a raw anterior continua inteira
        con.begin()
        con.execute("CREATE SCHEMA IF NOT EXISTS raw")
        totais = {}
        for tipo, arquivo in arquivos.items():
            # tudo como texto (P-01); a conversão de tipos é feita na stg
            colunas = {c: "VARCHAR" for c in LAYOUTS[tipo].split(",")}
            dados = con.read_csv(
                str(arquivo), header=True, columns=colunas, auto_detect=False,
                delimiter=",", quotechar='"', escapechar='"',
            )
            con.execute(f"CREATE OR REPLACE TABLE raw.{tipo} AS SELECT * FROM dados")
            totais[tipo] = con.execute(f"SELECT count(*) FROM raw.{tipo}").fetchone()[0]
        con.commit()
    return totais


if __name__ == "__main__":
    try:
        arquivos = ultimos_recebidos()
    except FileNotFoundError:
        sys.exit("Nenhum arquivo recebido. Rode antes: python3 ingestao/receber_csv.py")
    for tipo, linhas in carregar(arquivos).items():
        print(f"raw.{tipo}: {linhas} linhas")
    print(f"\nBanco: {BANCO}")
