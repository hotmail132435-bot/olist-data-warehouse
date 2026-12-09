# Olist E-commerce Data Warehouse

Xây dựng data warehouse theo mô hình **star schema** từ dữ liệu thương mại điện tử Olist (Brazil) bằng PostgreSQL, Python và Docker.

## Mục tiêu
Chuyển dữ liệu thô dạng CSV thành mô hình fact/dimension để phân tích doanh thu theo thời gian, danh mục sản phẩm, khách hàng và người bán.

## Kiến trúc
CSV (Kaggle) → Python (pandas) → `staging` schema → SQL transform → `dwh` schema (star schema) → truy vấn phân tích

## Star schema

```mermaid
erDiagram
    dim_customer ||--o{ fact_order_items : customer_key
    dim_product  ||--o{ fact_order_items : product_key
    dim_seller   ||--o{ fact_order_items : seller_key
    dim_date     ||--o{ fact_order_items : purchase_date_key

    fact_order_items {
        text order_id
        int order_item_id
        bigint customer_key
        bigint product_key
        bigint seller_key
        int purchase_date_key
        text order_status
        numeric price
        numeric freight_value
        interval delivery_time
    }
    dim_customer {
        bigint customer_key
        text customer_city
        text customer_state
    }
    dim_product {
        bigint product_key
        text category
        float product_weight_g
    }
    dim_seller {
        bigint seller_key
        text seller_city
        text seller_state
    }
    dim_date {
        int date_key
        date full_date
        int year
        int month
        int day
    }
```

## Công nghệ
- PostgreSQL 16 (chạy bằng Docker)
- Python 3: pandas, SQLAlchemy
- SQL (star schema, window function, JOIN)

## Cách chạy

**1. Chuẩn bị**
- Cài Docker Desktop, Python 3.11+
- Tải dataset [Olist Brazilian E-Commerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) và đặt các file CSV vào `data/raw/`

**2. Cài đặt**
```bash
cp .env.example .env        # Windows PowerShell: copy .env.example .env
docker compose up -d
pip install -r requirements.txt
```

**3. Nạp dữ liệu và xây warehouse**
```bash
python etl/load_staging.py
python etl/run_transform.py
```

**4. Truy vấn phân tích**
Mở `sql/analytics.sql` và chạy trong DBeaver hoặc psql.

## Kết quả

### Doanh thu theo tháng
![Revenue by month](docs/revenue_by_month.png)

### Top 10 danh mục theo doanh thu
![Top categories](docs/top_categories.png)

## Kiểm tra chất lượng dữ liệu
- Số dòng `fact_order_items` khớp với `staging.order_items`
- Không có khóa ngoại NULL trong bảng fact
- Mọi ngày mua hàng đều tồn tại trong `dim_date`

## Cấu trúc thư mục
```
├── docker-compose.yml
├── requirements.txt
├── .env.example
├── etl/
│   ├── load_staging.py     # nạp CSV vào schema staging
│   └── run_transform.py    # chạy sql/transform.sql
├── sql/
│   ├── transform.sql       # tạo dim và fact
│   └── analytics.sql       # truy vấn phân tích
└── docs/                   # ảnh kết quả
```

DAG `olist_pipeline` chạy hằng ngày: nạp staging → `dbt run` → `dbt test`.

```bash
docker compose up -d --build
# mở http://localhost:8080 và bấm Trigger ở DAG olist_pipeline
```

![Airflow DAG](docs/airflow_dag.png)
## Hướng phát triển
- Điều phối pipeline bằng Apache Airflow
- Chuyển phần transform sang dbt (có test và tài liệu tự sinh)
- Incremental load thay vì xây lại toàn bộ
- Thêm bảng fact thanh toán và đánh giá
- Dashboard bằng Metabase hoặc Power BI

## Nguồn dữ liệu
Olist Brazilian E-Commerce Public Dataset (Kaggle).
## Transform bằng dbt
Phần biến đổi staging → star schema cũng có phiên bản dbt trong `dbt_olist/`, kèm kiểm thử dữ liệu.

```bash
cd dbt_olist
$env:DBT_PASSWORD = "<mật khẩu trong .env>"   # PowerShell
dbt run
dbt test
dbt docs generate && dbt docs serve
```

![dbt lineage](docs/dbt_lineage.png)