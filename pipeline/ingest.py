import csv
import logging
import uuid
from pathlib import Path

import psycopg
from prefect import flow, get_run_logger, task
from psycopg import sql

from insightforge.config import PostgresSettings, load_environment

CSV_SCHEMAS: dict[str, tuple[str, ...]] = {
    "olist_customers_dataset.csv": (
        "customer_id",
        "customer_unique_id",
        "customer_zip_code_prefix",
        "customer_city",
        "customer_state",
    ),
    "olist_geolocation_dataset.csv": (
        "geolocation_zip_code_prefix",
        "geolocation_lat",
        "geolocation_lng",
        "geolocation_city",
        "geolocation_state",
    ),
    "olist_order_items_dataset.csv": (
        "order_id",
        "order_item_id",
        "product_id",
        "seller_id",
        "shipping_limit_date",
        "price",
        "freight_value",
    ),
    "olist_order_payments_dataset.csv": (
        "order_id",
        "payment_sequential",
        "payment_type",
        "payment_installments",
        "payment_value",
    ),
    "olist_order_reviews_dataset.csv": (
        "review_id",
        "order_id",
        "review_score",
        "review_comment_title",
        "review_comment_message",
        "review_creation_date",
        "review_answer_timestamp",
    ),
    "olist_orders_dataset.csv": (
        "order_id",
        "customer_id",
        "order_status",
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
    ),
    "olist_products_dataset.csv": (
        "product_id",
        "product_category_name",
        "product_name_lenght",
        "product_description_lenght",
        "product_photos_qty",
        "product_weight_g",
        "product_length_cm",
        "product_height_cm",
        "product_width_cm",
    ),
    "olist_sellers_dataset.csv": (
        "seller_id",
        "seller_zip_code_prefix",
        "seller_city",
        "seller_state",
    ),
    "product_category_name_translation.csv": (
        "product_category_name",
        "product_category_name_english",
    ),
}


def validate_csv_schema(csv_path: Path) -> tuple[str, ...]:
    try:
        expected_headers = CSV_SCHEMAS[csv_path.name]
    except KeyError as error:
        raise ValueError(f"Unexpected source CSV: {csv_path.name}") from error

    with csv_path.open("r", encoding="utf-8-sig", newline="") as source:
        try:
            actual_headers = tuple(next(csv.reader(source)))
        except StopIteration as error:
            raise ValueError(f"CSV file is empty: {csv_path.name}") from error

    if actual_headers != expected_headers:
        raise ValueError(
            f"Unexpected columns in {csv_path.name}: "
            f"expected {expected_headers}, got {actual_headers}"
        )
    return expected_headers


@task(retries=3, retry_delay_seconds=5)
def load_csv(csv_path: Path) -> int:
    headers = validate_csv_schema(csv_path)
    table_name = csv_path.stem
    staging_name = f"__stage_{table_name}_{uuid.uuid4().hex}"
    settings = PostgresSettings.from_environment()
    columns = sql.SQL(", ").join(sql.Identifier(name) for name in headers)
    target_columns = sql.SQL(", ").join(
        [
            *(sql.Identifier(name) for name in headers),
            sql.Identifier("_loaded_at"),
        ]
    )
    definitions = sql.SQL(", ").join(
        [
            *(sql.SQL("{} TEXT").format(sql.Identifier(name)) for name in headers),
            sql.SQL("_loaded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP"),
        ]
    )
    staging_table = sql.Identifier("raw", staging_name)
    target_table = sql.Identifier("raw", table_name)

    with psycopg.connect(
        host=settings.host,
        port=settings.port,
        dbname=settings.database,
        user=settings.user,
        password=settings.password,
    ) as connection:
        with connection.cursor() as cursor:
            cursor.execute(
                sql.SQL("CREATE SCHEMA IF NOT EXISTS {}").format(sql.Identifier("raw"))
            )
            cursor.execute(
                sql.SQL("CREATE TABLE {} ({})").format(staging_table, definitions)
            )
            cursor.execute(
                sql.SQL("CREATE TABLE IF NOT EXISTS {} ({})").format(
                    target_table, definitions
                )
            )
            cursor.execute(
                sql.SQL(
                    "ALTER TABLE {} ADD COLUMN IF NOT EXISTS _loaded_at TIMESTAMPTZ"
                ).format(target_table)
            )
            copy_statement = sql.SQL(
                "COPY {} ({}) FROM STDIN WITH (FORMAT CSV, HEADER TRUE)"
            ).format(staging_table, columns)
            with csv_path.open("rb") as source, cursor.copy(copy_statement) as copy:
                while chunk := source.read(1024 * 1024):
                    copy.write(chunk)

            cursor.execute(sql.SQL("SELECT COUNT(*) FROM {}").format(staging_table))
            count_result = cursor.fetchone()
            if count_result is None:
                raise RuntimeError(f"Could not count rows in {csv_path.name}")
            row_count = int(count_result[0])

            cursor.execute(sql.SQL("DELETE FROM {}").format(target_table))
            cursor.execute(
                sql.SQL(
                    "ALTER TABLE {} ALTER COLUMN _loaded_at "
                    "SET DEFAULT CURRENT_TIMESTAMP"
                ).format(target_table)
            )
            cursor.execute(
                sql.SQL("ALTER TABLE {} ALTER COLUMN _loaded_at SET NOT NULL").format(
                    target_table
                )
            )
            cursor.execute(
                sql.SQL("INSERT INTO {} ({}) SELECT {} FROM {}").format(
                    target_table,
                    target_columns,
                    target_columns,
                    staging_table,
                )
            )
            cursor.execute(sql.SQL("DROP TABLE {}").format(staging_table))

    get_run_logger().info(
        "Loaded %d rows from %s into raw.%s", row_count, csv_path.name, table_name
    )
    return row_count


@flow(name="load-olist-raw-data")
def load_raw_data(
    raw_directory: str | Path = Path("data") / "raw",
    env_file: str | Path = ".env",
) -> dict[str, int]:
    load_environment(env_file)
    PostgresSettings.from_environment()
    raw_path = Path(raw_directory)

    if not raw_path.is_dir():
        raise FileNotFoundError(f"Raw data directory does not exist: {raw_path}")

    missing_files = sorted(
        filename for filename in CSV_SCHEMAS if not (raw_path / filename).is_file()
    )
    if missing_files:
        raise FileNotFoundError(
            f"Missing required CSV files in {raw_path}: {', '.join(missing_files)}"
        )

    source_files = [raw_path / filename for filename in CSV_SCHEMAS]
    for source_file in source_files:
        validate_csv_schema(source_file)

    return {source_file.stem: load_csv(source_file) for source_file in source_files}


if __name__ == "__main__":
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s %(name)s: %(message)s",
    )
    load_raw_data()
