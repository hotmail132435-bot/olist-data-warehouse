from datetime import datetime

from airflow.sdk import DAG
from airflow.providers.standard.operators.bash import BashOperator

PROJECT = "/opt/airflow/project"
DBT = "/home/airflow/dbt_venv/bin/dbt"

with DAG(
    max_active_runs=1,
    dag_id="olist_pipeline",
    description="Nạp staging -> dbt run -> dbt test",
    start_date=datetime(2024, 1, 1),
    schedule="@daily",
    catchup=False,
    tags=["olist", "dbt"],
) as dag:

    load_staging = BashOperator(
        task_id="load_staging",
        bash_command=f"cd {PROJECT} && python etl/load_staging.py",
    )

    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command=f"cd {PROJECT}/dbt_olist && {DBT} run",
    )

    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command=f"cd {PROJECT}/dbt_olist && {DBT} test",
    )

    load_staging >> dbt_run >> dbt_test