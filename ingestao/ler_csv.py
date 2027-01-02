from pathlib import Path

import pandas as pd

PASTA = Path(__file__).parent.parent / "case_nuvembr/00dados"


def ler_csvs(pasta=PASTA):
    """Devolve {nome_do_arquivo: DataFrame} com todos os CSVs da pasta."""
    # dtype=str mantém o dado bruto (ex.: zeros à esquerda e pontos em cnpj_raiz);
    # só campo vazio vira nulo, textos como "NA" são preservados
    return {
        arq.stem: pd.read_csv(arq, dtype=str, keep_default_na=False, na_values=[""])
        for arq in sorted(pasta.glob("*.csv"))
    }


if __name__ == "__main__":
    tabelas = ler_csvs()
    assert tabelas, f"Nenhum CSV encontrado em {PASTA}"
    for nome, df in tabelas.items():
        print(f"\n{nome}: {len(df)} linhas")
        print(df.head())
