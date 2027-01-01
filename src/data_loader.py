from pathlib import Path

import pandas as pd


RAW_FILES = {
    "customers": "olist_customers_dataset.csv",
    "geolocation": "olist_geolocation_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "payments": "olist_order_payments_dataset.csv",
    "reviews": "olist_order_reviews_dataset.csv",
    "orders": "olist_orders_dataset.csv",
    "products": "olist_products_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}


def repository_root(start: Path | None = None) -> Path:
    """Resolve the repository root from a file or directory inside the project."""
    candidate = (start or Path(__file__)).resolve()
    if candidate.is_file():
        candidate = candidate.parent

    for directory in (candidate, *candidate.parents):
        if (
            (directory / "README.md").is_file()
            and (directory / "src" / "__init__.py").is_file()
        ):
            return directory
    raise FileNotFoundError("Could not locate the repository root.")


def load_raw_csv(name: str, raw_dir: Path | None = None) -> pd.DataFrame:
    if name not in RAW_FILES:
        raise KeyError(f"Unknown dataset: {name}")
    directory = raw_dir or repository_root() / "data" / "raw"
    return pd.read_csv(directory / RAW_FILES[name])


def load_all_raw(raw_dir: Path | None = None) -> dict[str, pd.DataFrame]:
    return {name: load_raw_csv(name, raw_dir) for name in RAW_FILES}
