import os
from dotenv import load_dotenv
from sqlalchemy import create_engine

load_dotenv()
engine = create_engine(os.environ["DATABASE_URL"])

with open("sql/transform.sql", encoding="utf-8") as f:
    sql = f.read()

with engine.begin() as conn:
    conn.exec_driver_sql(sql)

print("Warehouse built successfully.")