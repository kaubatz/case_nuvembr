#!/bin/bash
# Sobe o Airflow local em http://localhost:8080. Com argumentos, roda um comando: airflow/iniciar.sh dags list
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
export AIRFLOW_HOME="$RAIZ/airflow"
export AIRFLOW__CORE__LOAD_EXAMPLES=False
export AIRFLOW__API__HOST=127.0.0.1
# macOS: sem isto, tarefas podem travar ou cair ao criar subprocessos
export OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES
export NO_PROXY="*"
export PATH="$RAIZ/.venv-airflow/bin:$PATH"
exec airflow "${@:-standalone}"
