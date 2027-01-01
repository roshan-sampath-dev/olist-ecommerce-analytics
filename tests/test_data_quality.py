import pandas as pd
import pytest

from src.data_cleaning import clean_orders
from src.data_loader import repository_root


ROOT = repository_root()
VALID_ORDER_STATUSES = {
    "approved",
    "canceled",
    "created",
    "delivered",
    "invoiced",
    "processing",
    "shipped",
    "unavailable",
}


@pytest.fixture
def relational_data():
    customers = pd.DataFrame({"customer_id": ["customer-1", "customer-2"]})
    sellers = pd.DataFrame({"seller_id": ["seller-1"]})
    products = pd.DataFrame({"product_id": ["product-1", "product-2"]})
    orders = pd.DataFrame(
        {
            "order_id": ["order-1", "order-2"],
            "customer_id": ["customer-1", "customer-2"],
            "order_status": ["delivered", "canceled"],
        }
    )
    items = pd.DataFrame(
        {
            "order_id": ["order-1", "order-2"],
            "order_item_id": [1, 1],
            "product_id": ["product-1", "product-2"],
            "seller_id": ["seller-1", "seller-1"],
            "price": [25.0, 0.0],
            "freight_value": [5.0, 0.0],
        }
    )
    payments = pd.DataFrame(
        {
            "order_id": ["order-1", "order-2"],
            "payment_sequential": [1, 1],
            "payment_type": ["credit_card", "boleto"],
        }
    )
    reviews = pd.DataFrame(
        {
            "review_id": ["review-1", "review-2"],
            "order_id": ["order-1", "order-2"],
            "review_score": [5, 1],
        }
    )
    return {
        "customers": customers,
        "sellers": sellers,
        "products": products,
        "orders": orders,
        "items": items,
        "payments": payments,
        "reviews": reviews,
    }


def test_repository_root_detection_does_not_require_raw_data(tmp_path):
    source_dir = tmp_path / "src"
    source_dir.mkdir()
    (source_dir / "__init__.py").touch()
    (tmp_path / "README.md").touch()

    assert repository_root(source_dir) == tmp_path


def test_primary_keys_and_composite_keys_are_unique(relational_data):
    data = relational_data

    for table, key in (
        ("customers", "customer_id"),
        ("sellers", "seller_id"),
        ("products", "product_id"),
        ("orders", "order_id"),
    ):
        assert data[table][key].is_unique

    assert not data["items"][["order_id", "order_item_id"]].duplicated().any()
    assert not data["payments"][["order_id", "payment_sequential"]].duplicated().any()
    assert not data["reviews"][["review_id", "order_id"]].duplicated().any()


def test_foreign_keys_reference_existing_records(relational_data):
    data = relational_data

    assert set(data["orders"]["customer_id"]).issubset(
        set(data["customers"]["customer_id"])
    )
    assert set(data["items"]["order_id"]).issubset(set(data["orders"]["order_id"]))
    assert set(data["items"]["product_id"]).issubset(
        set(data["products"]["product_id"])
    )
    assert set(data["items"]["seller_id"]).issubset(set(data["sellers"]["seller_id"]))
    assert set(data["payments"]["order_id"]).issubset(set(data["orders"]["order_id"]))
    assert set(data["reviews"]["order_id"]).issubset(set(data["orders"]["order_id"]))


def test_fixture_values_are_valid(relational_data):
    data = relational_data
    items = data["items"]

    assert set(data["orders"]["order_status"]).issubset(VALID_ORDER_STATUSES)
    assert (items["price"] >= 0).all()
    assert (items["freight_value"] >= 0).all()
    assert data["reviews"]["review_score"].between(1, 5).all()
    assert set(data["payments"]["payment_type"]).issubset(
        {"credit_card", "boleto", "voucher", "debit_card", "not_defined"}
    )


def test_clean_orders_flags_missing_carrier_dates_for_all_statuses(tmp_path):
    orders = pd.DataFrame(
        {
            "order_status": ["delivered", "canceled"],
            "order_purchase_timestamp": [None, None],
            "order_approved_at": [None, None],
            "order_delivered_carrier_date": [None, None],
            "order_delivered_customer_date": [None, None],
            "order_estimated_delivery_date": [None, None],
        }
    )
    orders.to_csv(tmp_path / "olist_orders_dataset.csv", index=False)

    cleaned = clean_orders(tmp_path)

    assert cleaned["carrier_date_missing_flag"].tolist() == [True, True]
    assert cleaned["delivery_date_missing_flag"].tolist() == [True, False]


def test_processed_orders_are_consistent():
    processed = pd.read_csv(ROOT / "data" / "processed" / "orders_clean.csv")
    required_columns = {
        "order_id",
        "customer_id",
        "order_status",
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
        "delivery_date_missing_flag",
        "carrier_date_missing_flag",
    }

    assert required_columns.issubset(processed.columns)
    assert processed["order_id"].notna().all()
    assert processed["order_id"].is_unique
    assert processed["customer_id"].notna().all()
    assert processed["order_status"].notna().all()
    assert set(processed["order_status"]).issubset(VALID_ORDER_STATUSES)

    delivery_missing = (
        processed["order_status"].eq("delivered")
        & processed["order_delivered_customer_date"].isna()
    )
    carrier_missing = processed["order_delivered_carrier_date"].isna()
    assert processed["delivery_date_missing_flag"].eq(delivery_missing).all()
    assert processed["carrier_date_missing_flag"].eq(carrier_missing).all()
