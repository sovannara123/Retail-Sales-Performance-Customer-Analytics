"""
Cross-notebook validation: ensure the cleaned CSV loads correctly
in notebook 02 (Exploratory Analysis) without data loss or type coercion.

Run:  python3 -m pytest tests/test_cross_notebook.py -v
"""

import pandas as pd
import sys
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parent.parent))
from src.config import CLEANED_DATA_FILE


def test_cleaned_csv_exists():
    assert CLEANED_DATA_FILE.exists(), (
        f"Cleaned data not found at {CLEANED_DATA_FILE}. "
        "Run notebook 01_data_cleaning.ipynb first."
    )


def test_cleaned_csv_loads_without_error():
    df = pd.read_csv(CLEANED_DATA_FILE)
    assert len(df) > 0, "Loaded DataFrame is empty"


def test_no_data_loss_vs_raw():
    """Basic sanity: cleaned data should have at least as many
    columns as the raw data (original 21 + engineered features)."""
    df = pd.read_csv(CLEANED_DATA_FILE)
    assert df.shape[1] >= 21, (
        f"Expected >= 21 columns, got {df.shape[1]}"
    )


def test_date_columns_parseable():
    """Notebook 02 converts dates after loading. Verify it works."""
    df = pd.read_csv(CLEANED_DATA_FILE)
    # These columns should be parseable to datetime
    for col in ["Order Date", "Ship Date"]:
        parsed = pd.to_datetime(df[col], errors="coerce")
        null_pct = parsed.isna().mean()
        assert null_pct < 0.01, (
            f"Column '{col}' has {null_pct:.1%} nulls after date parse"
        )


def test_numeric_columns_parseable():
    """Key numeric columns must be coercible to float."""
    df = pd.read_csv(CLEANED_DATA_FILE)
    for col in ["Sales", "Profit", "Discount", "Quantity", "Profit Margin"]:
        parsed = pd.to_numeric(df[col], errors="coerce")
        null_pct = parsed.isna().mean()
        assert null_pct == 0.0, (
            f"Column '{col}' has {null_pct:.1%} nulls after numeric coercion"
        )


def test_categorical_columns_match_expected():
    """Categorical columns should have reasonable unique counts."""
    df = pd.read_csv(CLEANED_DATA_FILE)
    expected_ranges = {
        "Segment": (2, 5),
        "Region": (3, 6),
        "Category": (2, 5),
        "Ship Mode": (3, 6),
    }
    for col, (lo, hi) in expected_ranges.items():
        n = df[col].nunique()
        assert lo <= n <= hi, (
            f"Column '{col}' has {n} unique values, expected {lo}-{hi}"
        )


def test_sales_band_exists():
    df = pd.read_csv(CLEANED_DATA_FILE)
    assert "Sales Band" in df.columns
    expected = {"Low", "Medium", "High", "Very High"}
    actual = set(df["Sales Band"].dropna().unique())
    assert actual == expected, f"Sales Band values mismatch: {actual}"


def test_profit_band_exists():
    df = pd.read_csv(CLEANED_DATA_FILE)
    assert "Profit Band" in df.columns
    expected = {"Loss", "Low Profit", "Moderate Profit",
                "High Profit", "Exceptional Profit"}
    actual = set(df["Profit Band"].dropna().unique())
    assert actual == expected, f"Profit Band values mismatch: {actual}"
