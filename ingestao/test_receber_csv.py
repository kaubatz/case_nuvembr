import json
import tempfile
import unittest
from pathlib import Path

from receber_csv import receber


class TestReceber(unittest.TestCase):
    def test_recebimento(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp = Path(tmp)
            origem, destino = tmp / "renomeado.csv", tmp / "recebidos"
            conteudo = b'\xef\xbb\xbfcliente_id,segmento,valido_de,valido_ate\r\nC1,"a\r\nb",2026-01-01,\r\n'
            origem.write_bytes(conteudo)

            m = receber(origem, destino)
            self.assertEqual((m["tipo"], m["linhas"]), ("crm_segmento_historico", 1))
            self.assertEqual((destino / m["salvo_em"]).read_bytes(), conteudo)

            self.assertIsNone(receber(origem, destino))
            registros = (destino / "metadados.jsonl").read_text(encoding="utf-8").splitlines()
            self.assertEqual([json.loads(r) for r in registros], [m])

            for invalido in (b"", b"a,b\n1,2\n"):
                origem.write_bytes(invalido)
                with self.assertRaises(ValueError):
                    receber(origem, destino)


if __name__ == "__main__":
    unittest.main()
