"""Valida o último arquivo recebido de cada tipo. Uso: python3 ingestao/validar_csv.py"""
import csv
import io
import json
import sys

import pandas as pd

from receber_csv import DESTINO, LAYOUTS

# Impedem a carga. Os demais problemas são tratados na staging e cobertos pelos testes do dbt
BLOQUEANTES = {"arquivo ausente", "arquivo sem dados", "encoding", "colunas"}

OPCIONAIS = {"valido_ate", "fatura_substituta_id"}

FORMATOS_DATA = {
    "data": "%Y-%m-%d",
    "data_criacao": "%Y-%m-%d",
    "data_inicio": "%Y-%m-%d",
    "data_emissao": "%Y-%m-%d",
    "valido_de": "%Y-%m-%d",
    "valido_ate": "%Y-%m-%d",
    "competencia": "%Y-%m",
    "carregado_em": "%Y-%m-%d %H:%M:%S",
    "aberto_em": "%Y-%m-%dT%H:%M:%SZ",
    "resolvido_em": "%Y-%m-%d %H:%M:%S",
}
NUMERO = r"-?\d+(\.\d+)?"
PADROES = {
    "cnpj_raiz": r"\d{8}",
    "quantidade": NUMERO,
    "preco_unitario": NUMERO,
    "valor": NUMERO,
    "valor_bruto": NUMERO,
    "valor_creditos": NUMERO,
    "valor_liquido": NUMERO,
}

CHAVES = {
    "billing_contas": ["conta_id"],
    "consumo_diario": ["data", "conta_id", "produto", "regiao"],
    "creditos": ["credito_id"],
    "crm_clientes": ["cliente_id"],
    "crm_segmento_historico": ["cliente_id", "valido_de"],
    "faturas": ["fatura_id"],
    "tickets": ["ticket_id"],
}

# (tabela, coluna, tabela de referência, coluna de referência)
REFERENCIAS = [
    ("billing_contas", "cliente_id", "crm_clientes", "cliente_id"),
    ("crm_segmento_historico", "cliente_id", "crm_clientes", "cliente_id"),
    ("consumo_diario", "conta_id", "billing_contas", "conta_id"),
    ("creditos", "conta_id", "billing_contas", "conta_id"),
    ("faturas", "conta_id", "billing_contas", "conta_id"),
    ("tickets", "conta_id", "billing_contas", "conta_id"),
    ("faturas", "fatura_substituta_id", "faturas", "fatura_id"),
]


def ultimos_recebidos(destino=DESTINO):
    with (destino / "metadados.jsonl").open(encoding="utf-8") as f:
        registros = [json.loads(l) for l in f]
    return {r["tipo"]: destino / r["salvo_em"] for r in registros}


def validar(arquivos):
    """Recebe {tipo: caminho} e devolve um DataFrame com uma linha por problema."""
    problemas = []
    tabelas = {}

    def anotar(tipo, regra, coluna, linha, valor):
        problemas.append((tipo, regra, coluna, linha, valor))

    def anotar_linhas(tipo, regra, coluna, filtro):
        for linha, valor in tabelas[tipo].loc[filtro, coluna].items():
            anotar(tipo, regra, coluna, linha, valor)

    for tipo, layout in LAYOUTS.items():
        if tipo not in arquivos:
            anotar(tipo, "arquivo ausente", "", None, "")
            continue
        try:
            texto = arquivos[tipo].read_bytes().decode("utf-8-sig")
        except UnicodeDecodeError as e:
            anotar(tipo, "encoding", "", None, str(e))
            continue
        leitor = csv.reader(io.StringIO(texto, newline=""))
        colunas = next(leitor, [])
        if colunas != layout.split(","):
            anotar(tipo, "colunas", "", 1, ",".join(colunas))
            continue

        linhas, numeros = [], []
        for campos in leitor:
            if not campos:
                continue
            if len(campos) != len(colunas):
                anotar(tipo, "colunas", "", leitor.line_num, f"{len(campos)} campos, esperado {len(colunas)}")
                continue
            linhas.append(campos)
            numeros.append(leitor.line_num)
        if not linhas:
            anotar(tipo, "arquivo sem dados", "", None, "")
        df = tabelas[tipo] = pd.DataFrame(linhas, columns=colunas, index=numeros, dtype=str)

        for coluna in colunas:
            valores = df[coluna]
            vazio = valores.str.strip() == ""
            if coluna not in OPCIONAIS:
                anotar_linhas(tipo, "obrigatório vazio", coluna, vazio)
            # U+FFFD: caractere já perdido em uma conversão anterior
            anotar_linhas(tipo, "encoding", coluna, valores.str.contains("\ufffd", regex=False))
            if coluna in FORMATOS_DATA:
                formato = FORMATOS_DATA[coluna]
                # ida e volta: recusa data inexistente e também formato parecido (2026-1-5)
                volta = pd.to_datetime(valores, format=formato, errors="coerce").dt.strftime(formato)
                anotar_linhas(tipo, "tipo inválido", coluna, ~vazio & ~(volta == valores).fillna(False))
            elif coluna in PADROES:
                anotar_linhas(tipo, "tipo inválido", coluna, ~vazio & ~valores.str.fullmatch(PADROES[coluna]))

        chave = CHAVES[tipo]
        for linha, valores in df.loc[df.duplicated(chave), chave].iterrows():
            anotar(tipo, "duplicidade", "+".join(chave), linha, " | ".join(valores))

    for tipo, coluna, tipo_ref, coluna_ref in REFERENCIAS:
        if tipo in tabelas and tipo_ref in tabelas:
            valores = tabelas[tipo][coluna]
            orfao = (valores.str.strip() != "") & ~valores.isin(tabelas[tipo_ref][coluna_ref])
            anotar_linhas(tipo, f"não existe em {tipo_ref}", coluna, orfao)

    if "faturas" in tabelas:
        bruto, creditos, liquido = (
            pd.to_numeric(tabelas["faturas"][c], errors="coerce")
            for c in ("valor_bruto", "valor_creditos", "valor_liquido")
        )
        diferenca = (bruto - creditos - liquido).round(2).abs()
        anotar_linhas("faturas", "líquido ≠ bruto − créditos", "valor_liquido", diferenca > 0.01)
    if "crm_segmento_historico" in tabelas:
        h = tabelas["crm_segmento_historico"]
        invertido = (h["valido_ate"] != "") & (h["valido_ate"] < h["valido_de"])
        anotar_linhas("crm_segmento_historico", "fim antes do início", "valido_ate", invertido)

    return pd.DataFrame(problemas, columns=["tipo", "regra", "coluna", "linha", "valor"]).astype({"linha": "Int64"})


if __name__ == "__main__":
    try:
        arquivos = ultimos_recebidos()
    except FileNotFoundError:
        sys.exit("Nenhum arquivo recebido. Rode antes: python3 ingestao/receber_csv.py")
    problemas = validar(arquivos)
    relatorio = DESTINO / "qualidade.csv"
    problemas.to_csv(relatorio, index=False, encoding="utf-8")

    for tipo in LAYOUTS:
        do_tipo = problemas[problemas["tipo"] == tipo]
        print(f"{'FALHOU' if len(do_tipo) else 'OK':7}{tipo}")
        for (regra, coluna), grupo in do_tipo.groupby(["regra", "coluna"]):
            print(f"         {len(grupo):>5}  {regra}  [{coluna}]")
    bloqueios = int(problemas["regra"].isin(BLOQUEANTES).sum())
    print(f"\n{len(problemas)} problemas, {bloqueios} impedem a carga. Detalhes: {relatorio}")
    sys.exit(1 if bloqueios else 0)
