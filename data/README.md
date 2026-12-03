# Raw Olist data

Download the Olist Brazilian E-Commerce Public Dataset from Kaggle
(`olistbr/brazilian-ecommerce`) and place the nine CSV files below in `data/raw/`.
The raw CSV files are ignored by Git.

| File | Main keys / contents |
| --- | --- |
| `olist_customers_dataset.csv` | `customer_id`, `customer_unique_id`; customer location |
| `olist_geolocation_dataset.csv` | `geolocation_zip_code_prefix`; coordinates and location |
| `olist_order_items_dataset.csv` | `order_id`, `product_id`, `seller_id`; item, price, freight |
| `olist_order_payments_dataset.csv` | `order_id`; payment type, installments, value |
| `olist_order_reviews_dataset.csv` | `review_id`, `order_id`; score and comments |
| `olist_orders_dataset.csv` | `order_id`, `customer_id`; status and order dates |
| `olist_products_dataset.csv` | `product_id`; attributes and category |
| `olist_sellers_dataset.csv` | `seller_id`; seller location |
| `product_category_name_translation.csv` | `product_category_name`; English category translation |

Run the ingestion flow from the repository root with `make ingest`. It replaces
each corresponding table in the PostgreSQL `raw` schema on every run.

Each raw table also records `_loaded_at`, the batch load time used by dbt source
freshness checks.
