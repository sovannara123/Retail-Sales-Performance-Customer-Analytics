from __future__ import annotations

import logging
import os
import warnings
from pathlib import Path
from typing import Any

import pandas as pd

logger = logging.getLogger(__name__)

# ── Project Paths ──────────────────────────────────────────────
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "data"
NOTEBOOKS_DIR = PROJECT_ROOT / "notebooks"
REPORTS_DIR = PROJECT_ROOT / "reports"

# ── Data Files ─────────────────────────────────────────────────
RAW_DATA_FILE = DATA_DIR / "superstore.csv"
CLEANED_DATA_FILE = DATA_DIR / "retail_sales_cleaned.csv"
DATA_DICTIONARY_FILE = DATA_DIR / "data_dictionary.csv"

# ── Validation Constants ───────────────────────────────────────
DISCOUNT_MIN = 0.0
DISCOUNT_MAX = 0.8

PROFIT_BINS = [float("-inf"), 0, 10, 50, 200, float("inf")]
PROFIT_LABELS = [
    "Loss",
    "Low Profit",
    "Moderate Profit",
    "High Profit",
    "Exceptional Profit",
]

DISCOUNT_BINS = [-0.01, 0, 0.2, 0.4, 0.6, 1]
DISCOUNT_LABELS = [
    "No Discount",
    "Standard (20%)",
    "High (30-40%)",
    "Very High (50-60%)",
    "Extreme (70-80%)",
]

SALES_BAND_LABELS = ["Low", "Medium", "High", "Very High"]
SALES_BAND_Q = 4

# ── Categorical Columns for Text Standardization ───────────────
TEXT_COLUMNS = [
    "Region",
    "Category",
    "Sub-Category",
    "Segment",
    "Ship Mode",
    "State",
    "City",
]

CATEGORY_COLUMNS = [
    "Ship Mode",
    "Segment",
    "Country",
    "City",
    "State",
    "Region",
    "Category",
    "Sub-Category",
]

DATE_COLUMNS = ["Order Date", "Ship Date"]

# ── Numeric Columns for Outlier Detection ──────────────────────
OUTLIER_COLUMNS = [
    "Sales",
    "Profit",
    "Quantity",
    "Customer Lifetime Sales",
    "Discount",
]

# ── Database Helper ─────────────────────────────────────────────
_DB_QUERY = """
    SELECT
        "Row ID", "Order ID", "Order Date", "Ship Date", "Ship Mode",
        "Customer ID", "Customer Name",
        Segment AS "Segment", Country AS "Country", City AS "City",
        State AS "State", "Postal Code", Region AS "Region",
        "Product ID", Category AS "Category", "Sub-Category", "Product Name",
        Sales AS "Sales", Quantity AS "Quantity",
        Discount AS "Discount", Profit AS "Profit",
        "Order Year", "Order Quarter", "Order Month", "Month Name",
        "Order Week", "Day of Week", "Shipping Days", "Profit Margin",
        "Order Value", "Customer Lifetime Sales",
        "Discount Band", "Sales Band", "Profit Band"
    FROM retail_sales
"""

def get_db_config(db_name: str | None = None) -> dict[str, Any]:
    """Build PostgreSQL connection keyword arguments from environment variables.

    Supports ``DATABASE_URL`` or ``RETAIL_DB_*`` environment variables, defaulting
    to ``dbname="retail_sales_db"`` when unset.
    """
    database_url = os.getenv("DATABASE_URL")
    if database_url and db_name is None:
        return {"dsn": database_url}

    conn_params: dict[str, Any] = {
        "dbname": db_name or os.getenv("RETAIL_DB_NAME", "retail_sales_db"),
    }
    if host := os.getenv("RETAIL_DB_HOST"):
        conn_params["host"] = host
    if port := os.getenv("RETAIL_DB_PORT"):
        conn_params["port"] = int(port)
    if user := os.getenv("RETAIL_DB_USER"):
        conn_params["user"] = user
    if password := os.getenv("RETAIL_DB_PASSWORD"):
        conn_params["password"] = password
    return conn_params


def _connect_postgres(db_name: str | None = None) -> Any:
    """Open a PostgreSQL connection using environment configuration."""
    import psycopg2

    return psycopg2.connect(**get_db_config(db_name))


def _parse_dates_and_validate(df: pd.DataFrame) -> pd.DataFrame:
    """Normalize date columns and ensure the loaded dataset is non-empty."""
    if df.empty:
        raise ValueError("Loaded retail sales dataset is empty.")
    for col in DATE_COLUMNS:
        if col in df.columns:
            df[col] = pd.to_datetime(df[col])
    return df


def load_data(db_name: str | None = None, csv_fallback: bool = True) -> pd.DataFrame:
    """Load retail sales data from PostgreSQL, falling back to cleaned CSV.

    Parameters
    ----------
    db_name:
        Optional database name override (defaults to ``RETAIL_DB_NAME`` or
        ``"retail_sales_db"``).
    csv_fallback:
        When ``True`` (default), load ``CLEANED_DATA_FILE`` if PostgreSQL is
        unreachable or ``psycopg2`` is not installed.
    """
    conn = None
    try:
        conn = _connect_postgres(db_name)
        df = pd.read_sql(_DB_QUERY, conn)
        return _parse_dates_and_validate(df)
    except Exception as exc:
        if not csv_fallback:
            raise
        logger.warning("PostgreSQL unavailable (%s); falling back to CSV.", exc)
        warnings.warn(
            f"PostgreSQL unavailable ({exc}); falling back to CSV at {CLEANED_DATA_FILE}.",
            UserWarning,
            stacklevel=2,
        )
        df = pd.read_csv(CLEANED_DATA_FILE)
        return _parse_dates_and_validate(df)
    finally:
        if conn is not None:
            conn.close()
