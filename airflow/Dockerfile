FROM apache/airflow:3.3.1

# dbt cài trong venv riêng để không xung đột thư viện với Airflow
RUN python -m venv /home/airflow/dbt_venv \
 && /home/airflow/dbt_venv/bin/pip install --no-cache-dir \
      dbt-core==1.12.8 dbt-postgres==1.11.0

# Thư viện cho script nạp dữ liệu
RUN pip install --no-cache-dir pandas psycopg2-binary python-dotenv