import tempfile
import unittest
from pathlib import Path

from receber_csv import LAYOUTS
from validar_csv import validar

VALIDOS = {
    "crm_clientes": "C1,Alfa,01234567,SMB,Direto,SP,2026-01-01",
    "crm_segmento_historico": "C1,SMB,2026-01-01,",
    "billing_contas": "B1,C1,01234567,2026-01-01",
    "consumo_diario": "2026-01-01,B1,VM,sul,1.5,GB,0.3,L1,2026-01-02 03:00:00",
    "creditos": "CR1,B1,2026-01,SLA,10.0,x",
    "faturas": "F1,B1,2026-01,100.0,10.0,90.0,PAGA,2026-02-05,",
    "tickets": "T1,B1,2026-01-01T10:00:00Z,2026-01-01 11:00:00,S1,Acesso",
}


class TestValidar(unittest.TestCase):
    def regras(self, tipo=None, conteudo=None, cabecalho=None):
        """Troca as linhas de um tipo e devolve {(tipo, regra, linha)}."""
        with tempfile.TemporaryDirectory() as tmp:
            arquivos = {}
            for t, linha in VALIDOS.items():
                corpo = conteudo if t == tipo else linha
                topo = cabecalho if t == tipo and cabecalho else LAYOUTS[t]
                arquivos[t] = Path(tmp) / t
                corpo = corpo if isinstance(corpo, bytes) else corpo.encode()
                arquivos[t].write_bytes(topo.encode() + b"\n" + corpo + b"\n")
            p = validar(arquivos)
            return {(t, r, None if l is None or l != l else int(l)) for t, r, l in
                    zip(p["tipo"], p["regra"], p["linha"].astype(object).where(p["linha"].notna(), None))}

    def test_validos(self):
        self.assertEqual(self.regras(), set())

    def test_problemas(self):
        ok = VALIDOS
        casos = [
            ("billing_contas", ok["billing_contas"] + "\nB2, ,01234567,2026-01-01", "obrigatório vazio", 3),
            ("billing_contas", ok["billing_contas"] + "\nB2,C1,01.234.567,2026-01-01", "tipo inválido", 3),
            ("billing_contas", ok["billing_contas"] + "\nB2,C1,01234567,2026-02-30", "tipo inválido", 3),
            ("billing_contas", ok["billing_contas"] + "\nB2,C1,01234567,2026-1-5", "tipo inválido", 3),
            ("billing_contas", ok["billing_contas"] + "\nB2,C9,01234567,2026-01-01", "não existe em crm_clientes", 3),
            ("billing_contas", ok["billing_contas"] + "\nB2,C1", "colunas", 3),
            ("consumo_diario", ok["consumo_diario"] + "\n" + ok["consumo_diario"].replace("L1", "L2"), "duplicidade", 3),
            ("creditos", ok["creditos"].replace("10.0", '"10,0"'), "tipo inválido", 2),
            ("creditos", ok["creditos"] + "\ufffd", "encoding", 2),
            ("creditos", ok["creditos"].encode() + b"\xe7", "encoding", None),
            ("creditos", "", "arquivo sem dados", None),
            ("faturas", ok["faturas"].replace("90.0", "110.0"), "líquido ≠ bruto − créditos", 2),
            ("crm_segmento_historico", "C1,SMB,2026-01-02,2026-01-01", "fim antes do início", 2),
        ]
        for tipo, conteudo, regra, linha in casos:
            with self.subTest(regra=regra, conteudo=conteudo):
                self.assertEqual(self.regras(tipo, conteudo), {(tipo, regra, linha)})

    def test_cabecalho_e_ausente(self):
        self.assertEqual(self.regras("creditos", "1,2", "a,b"), {("creditos", "colunas", 1)})
        self.assertEqual(len(validar({})), len(LAYOUTS))


if __name__ == "__main__":
    unittest.main()
