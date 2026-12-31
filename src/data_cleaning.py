from pathlib import Path

import pandas as pd

from src.data_loader import load_raw_csv


ORDER_DATE_COLUMNS = [
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date",
]


def clean_orders(raw_dir: Path | None = None) -> pd.DataFrame:
    orders = load_raw_csv("orders", raw_dir).copy()
    for column in ORDER_DATE_COLUMNS:
        orders[column] = pd.to_datetime(orders[column], errors="coerce")

    orders["delivery_date_missing_flag"] = (
        (orders["order_status"] == "delivered")
        & orders["order_delivered_customer_date"].isna()
    )
    orders["carrier_date_missing_flag"] = (
        (orders["order_status"] == "delivered")
        & orders["order_delivered_carrier_date"].isna()
    )
    return orders
