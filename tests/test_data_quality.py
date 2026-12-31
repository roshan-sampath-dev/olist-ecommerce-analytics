from pathlib import Path

import pandas as pd

from src.data_loader import RAW_FILES, repository_root


ROOT = repository_root()
RAW = ROOT / "data" / "raw"


def test_expected_raw_csv_files_exist():
    assert all((RAW / filename).is_file() for filename in RAW_FILES.values())


def test_primary_keys_are_unique():
    customers = pd.read_csv(RAW / RAW_FILES["customers"])
    sellers = pd.read_csv(RAW / RAW_FILES["sellers"])
    products = pd.read_csv(RAW / RAW_FILES["products"])
    orders = pd.read_csv(RAW / RAW_FILES["orders"])
    items = pd.read_csv(RAW / RAW_FILES["order_items"])
    payments = pd.read_csv(RAW / RAW_FILES["payments"])
    reviews = pd.read_csv(RAW / RAW_FILES["reviews"])

    assert customers["customer_id"].is_unique
    assert sellers["seller_id"].is_unique
    assert products["product_id"].is_unique
    assert orders["order_id"].is_unique
    assert items[["order_id", "order_item_id"]].duplicated().sum() == 0
    assert payments[["order_id", "payment_sequential"]].duplicated().sum() == 0
    assert reviews[["review_id", "order_id"]].duplicated().sum() == 0


def test_foreign_keys_referenced():
    customers = pd.read_csv(RAW / RAW_FILES["customers"], usecols=["customer_id"])
    sellers = pd.read_csv(RAW / RAW_FILES["sellers"], usecols=["seller_id"])
    products = pd.read_csv(RAW / RAW_FILES["products"], usecols=["product_id"])
    orders = pd.read_csv(
        RAW / RAW_FILES["orders"], usecols=["order_id", "customer_id"]
    )
    items = pd.read_csv(
        RAW / RAW_FILES["order_items"],
        usecols=["order_id", "product_id", "seller_id"],
    )
    payments = pd.read_csv(RAW / RAW_FILES["payments"], usecols=["order_id"])
    reviews = pd.read_csv(RAW / RAW_FILES["reviews"], usecols=["order_id"])

    assert set(orders["customer_id"]).issubset(set(customers["customer_id"]))
    assert set(items["order_id"]).issubset(set(orders["order_id"]))
    assert set(items["product_id"]).issubset(set(products["product_id"]))
    assert set(items["seller_id"]).issubset(set(sellers["seller_id"]))
    assert set(payments["order_id"]).issubset(set(orders["order_id"]))
    assert set(reviews["order_id"]).issubset(set(orders["order_id"]))


def test_negative_item_or_freight_values_are_absent():
    items = pd.read_csv(RAW / RAW_FILES["order_items"])
    assert (items["price"] >= 0).all()
    assert (items["freight_value"] >= 0).all()


def test_valid_order_statuses_and_processed_consistency():
    valid_statuses = {
        "approved",
        "canceled",
        "created",
        "delivered",
        "invoiced",
        "processing",
        "shipped",
        "unavailable",
    }
    orders = pd.read_csv(RAW / RAW_FILES["orders"])
    processed = pd.read_csv(ROOT / "data" / "processed" / "orders_clean.csv")

    assert set(orders["order_status"]).issubset(valid_statuses)
    assert processed["order_id"].is_unique
    assert set(processed["order_id"]) == set(orders["order_id"])
