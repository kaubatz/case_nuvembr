"""CSV -> recebidos -> validação -> raw -> staging -> intermediate -> marts"""
from datetime import timedelta
from pathlib import Path

from airflow.providers.standard.operators.bash import BashOperator
from airflow.sdk import DAG, chain

RAIZ: Path = Path(__file__).resolve().parents[2]
BIN = RAIZ / ".venv/bin"  # dbt e DuckDB ficam fora do ambiente do Airflow


def ingestao(script):
    return BashOperator(
        task_id=script,
        bash_command=f'"{BIN}/python3" ingestao/{script}.py',
        cwd=str(RAIZ),
    )


def dbt(camada):
    return BashOperator(
        task_id=f"dbt_{camada}",
        # buildable: cada camada só roda os testes que dependem dela e das anteriores
        bash_command=f'"{BIN}/dbt" build --select {camada} --indirect-selection buildable',
        cwd=str(RAIZ / "dbt_nuvembr"),
    )


with DAG(
    dag_id="nuvembr",
    description=__doc__,
    schedule=None,
    max_active_runs=1,  # o DuckDB aceita um processo gravando por vez
    # a nova tentativa cobre o banco aberto por instantes em outro programa, como o DBeaver
    default_args={"retries": 1, "retry_delay": timedelta(minutes=1)},
):
    chain(
        ingestao("receber_csv"),
        ingestao("validar_csv"),
        ingestao("carregar_raw"),
        dbt("staging"),
        dbt("intermediate"),
        dbt("marts"),
    )
