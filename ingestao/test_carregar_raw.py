import tempfile
import unittest
from pathlib import Path

import duckdb

from carregar_raw import carregar
from receber_csv import LAYOUTS


class TestCarregar(unittest.TestCase):
    def test_carga(self):
        with tempfile.TemporaryDirectory() as tmp:
            banco, csv = Path(tmp) / "t.duckdb", Path(tmp) / "h.csv"
            topo = "\ufeff" + LAYOUTS["crm_segmento_historico"] + "\r\n"

            def ler():
                with duckdb.connect(str(banco)) as con:
                    return con.execute("SELECT * FROM raw.crm_segmento_historico").fetchall()

            csv.write_bytes((topo + '001,"São ""a"", b",2026-01-01,\r\n').encode())
            esperado = [("001", 'São "a", b', "2026-01-01", None)]
            for _ in range(2):  # recarregar não duplica
                self.assertEqual(carregar({"crm_segmento_historico": csv}, banco), {"crm_segmento_historico": 1})
                self.assertEqual(ler(), esperado)

            ruim = Path(tmp) / "ruim.csv"
            ruim.write_bytes((LAYOUTS["tickets"] + "\nT1,B1\n").encode())
            csv.write_bytes((topo + "002,SMB,2026-01-01,\r\n").encode())
            with self.assertRaises(duckdb.Error):
                carregar({"crm_segmento_historico": csv, "tickets": ruim}, banco)
            self.assertEqual(ler(), esperado)  # falha não altera a carga anterior


if __name__ == "__main__":
    unittest.main()
