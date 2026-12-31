import pandas as pd


def order_status_summary(orders: pd.DataFrame) -> dict[str, float | int]:
    total = len(orders)
    delivered = int((orders["order_status"] == "delivered").sum())
    canceled = int((orders["order_status"] == "canceled").sum())
    return {
        "total_orders": total,
        "delivered_orders": delivered,
        "canceled_orders": canceled,
        "delivered_order_share_pct": 100 * delivered / total if total else 0.0,
        "cancellation_rate_pct": 100 * canceled / total if total else 0.0,
    }


def delivered_sales_summary(
    orders: pd.DataFrame, order_items: pd.DataFrame
) -> dict[str, float | int]:
    delivered_ids = orders.loc[
        orders["order_status"] == "delivered", "order_id"
    ]
    delivered_items = order_items[
        order_items["order_id"].isin(delivered_ids)
    ]
    per_order = delivered_items.groupby("order_id", as_index=False).agg(
        item_revenue=("price", "sum"),
        freight_value=("freight_value", "sum"),
    )
    item_revenue = float(delivered_items["price"].sum())
    freight_value = float(delivered_items["freight_value"].sum())
    return {
        "delivered_orders_with_items": int(per_order.shape[0]),
        "delivered_item_revenue": item_revenue,
        "delivered_freight_value": freight_value,
        "delivered_average_order_value": (
            float(per_order["item_revenue"].mean()) if not per_order.empty else 0.0
        ),
    }
