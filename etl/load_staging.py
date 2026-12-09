import os
import glob
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv()
engine = create_engine(os.environ["DATABASE_URL"])

with engine.begin() as conn:
    conn.execute(text("CREATE SCHEMA IF NOT EXISTS staging"))

for path in sorted(glob.glob("data/raw/*.csv")):
    name = (os.path.basename(path)
            .replace("olist_", "")
            .replace("_dataset.csv", "")
            .replace(".csv", ""))

    # Bảng geolocation rất lớn và không dùng trong mô hình này nên bỏ qua
    if name == "geolocation":
        print("Skip geolocation")
        continue

    df = pd.read_csv(path)
    df.to_sql(name, engine, schema="staging",
              if_exists="replace", index=False, chunksize=10000)
    print(f"Loaded staging.{name}: {len(df)} rows")

print("Done.")