import pandas as pd

from src.business_kpis import delivered_sales_summary, order_status_summary


def test_order_status_summary():
    orders = pd.DataFrame(
        {
            "order_id": ["a", "b", "c", "d"],
            "order_status": ["delivered", "delivered", "canceled", "unavailable"],
        }
    )
    result = order_status_summary(orders)

    assert result["total_orders"] == 4
    assert result["delivered_orders"] == 2
    assert result["canceled_orders"] == 1
    assert result["delivered_order_share_pct"] == 50
    assert result["cancellation_rate_pct"] == 25


def test_delivered_sales_excludes_canceled_revenue():
    orders = pd.DataFrame(
        {
            "order_id": ["a", "b"],
            "order_status": ["delivered", "canceled"],
        }
    )
    items = pd.DataFrame(
        {
            "order_id": ["a", "a", "b"],
            "price": [100.0, 50.0, 999.0],
            "freight_value": [10.0, 5.0, 100.0],
        }
    )
    result = delivered_sales_summary(orders, items)

    assert result["delivered_orders_with_items"] == 1
    assert result["delivered_item_revenue"] == 150
    assert result["delivered_freight_value"] == 15
    assert result["delivered_average_order_value"] == 150
