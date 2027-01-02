"""Uso: python3 ingestao/receber_csv.py [arquivo.csv ...]  (sem argumentos: todos de 00dados)"""
import csv
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

RAIZ = Path(__file__).parent.parent
ENTRADA = RAIZ / "case_nuvembr/00dados"
DESTINO = RAIZ / "recebidos"

LAYOUTS = {
    "billing_contas": "conta_id,cliente_id,cnpj_raiz,data_criacao",
    "consumo_diario": "data,conta_id,produto,regiao,quantidade,unidade,preco_unitario,lote_id,carregado_em",
    "creditos": "credito_id,conta_id,competencia,tipo,valor,descricao",
    "crm_clientes": "cliente_id,razao_social,cnpj_raiz,segmento,canal,uf,data_inicio",
    "crm_segmento_historico": "cliente_id,segmento,valido_de,valido_ate",
    "faturas": "fatura_id,conta_id,competencia,valor_bruto,valor_creditos,valor_liquido,status,data_emissao,fatura_substituta_id",
    "tickets": "ticket_id,conta_id,aberto_em,resolvido_em,severidade,categoria",
}


def identificar(colunas):
    for tipo, layout in LAYOUTS.items():
        if colunas == layout.split(","):
            return tipo
    raise ValueError(f"layout desconhecido: {colunas}")


def receber(arquivo, destino=DESTINO):
    """Salva o original e registra os metadados. Devolve None se o conteúdo já foi recebido."""
    arquivo = Path(arquivo)
    conteudo = arquivo.read_bytes()
    linhas = [l for l in csv.reader(conteudo.decode("utf-8-sig").splitlines(keepends=True)) if l]
    colunas = linhas[0] if linhas else []
    tipo = identificar(colunas)
    sha256 = hashlib.sha256(conteudo).hexdigest()

    registro = destino / "metadados.jsonl"
    if registro.exists():
        with registro.open(encoding="utf-8") as f:
            if any(json.loads(l)["sha256"] == sha256 for l in f):
                return None

    salvo = destino / tipo / f"{sha256[:12]}_{arquivo.name}"
    salvo.parent.mkdir(parents=True, exist_ok=True)
    salvo.write_bytes(conteudo)

    metadados = {
        "arquivo": arquivo.name,
        "tipo": tipo,
        "recebido_em": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "tamanho_bytes": len(conteudo),
        "linhas": len(linhas) - 1,
        "colunas": colunas,
        "sha256": sha256,
        "salvo_em": str(salvo.relative_to(destino)),
    }
    # registra só depois de salvar: se falhar no meio, rodar de novo completa o recebimento
    with registro.open("a", encoding="utf-8") as f:
        f.write(json.dumps(metadados, ensure_ascii=False) + "\n")
    return metadados


if __name__ == "__main__":
    arquivos = sys.argv[1:] or sorted(ENTRADA.glob("*.csv"))
    erros = 0
    for arquivo in arquivos:
        nome = Path(arquivo).name
        try:
            m = receber(arquivo)
            print(f"OK    {nome}: {m['tipo']}, {m['linhas']} linhas" if m else f"JÁ RECEBIDO  {nome}")
        except (OSError, ValueError, csv.Error) as e:
            erros += 1
            print(f"ERRO  {nome}: {e}", file=sys.stderr)
    sys.exit(1 if erros or not arquivos else 0)
