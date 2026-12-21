"""Unit tests for dashboard KPI and aggregation helpers."""

import sys
from pathlib import Path

import pandas as pd
import pytest

sys.path.append(str(Path(__file__).resolve().parent.parent))
from src.metrics import (
    compute_kpis,
    discount_band_summary,
    filter_sales_data,
    quarterly_trend,
    summarize_by_dimension,
)


def make_sample_sales() -> pd.DataFrame:
    return pd.DataFrame(
        {
            "Row ID": [1, 2, 3, 4],
            "Order ID": ["O-1", "O-1", "O-2", "O-3"],
            "Order Year": [2016, 2016, 2017, 2017],
            "Order Quarter": [1, 1, 4, 4],
            "Customer ID": ["C-1", "C-1", "C-2", "C-3"],
            "Region": ["West", "West", "Central", "East"],
            "Category": ["Technology", "Furniture", "Furniture", "Office Supplies"],
            "Segment": ["Consumer", "Consumer", "Corporate", "Home Office"],
            "Sales": [500.0, 300.0, 200.0, 100.0],
            "Profit": [100.0, -50.0, -20.0, 30.0],
            "Discount Band": [
                "No Discount",
                "High (30-40%)",
                "Extreme (70-80%)",
                "Standard (20%)",
            ],
        }
    )


def test_compute_kpis_values():
    kpis = compute_kpis(make_sample_sales())
    assert kpis["total_sales"] == pytest.approx(1100.0)
    assert kpis["total_profit"] == pytest.approx(60.0)
    assert kpis["total_orders"] == 3
    assert kpis["unique_customers"] == 3
    assert kpis["loss_transactions"] == 2
    assert kpis["loss_rate_pct"] == pytest.approx(50.0)


def test_compute_kpis_empty():
    empty = make_sample_sales().iloc[0:0]
    kpis = compute_kpis(empty)
    assert kpis["total_sales"] == 0.0
    assert kpis["total_orders"] == 0


def test_filter_sales_data():
    df = make_sample_sales()
    filtered = filter_sales_data(df, years=[2017], regions=["Central"])
    assert len(filtered) == 1
    assert filtered.iloc[0]["Order ID"] == "O-2"


def test_quarterly_trend_ordering():
    trend = quarterly_trend(make_sample_sales())
    assert trend["YearQuarter"].tolist() == ["2016 Q1", "2017 Q4"]
    assert trend["Sales"].tolist() == [800.0, 300.0]


def test_summarize_by_dimension():
    summary = summarize_by_dimension(make_sample_sales(), "Region")
    assert summary.iloc[0]["Region"] == "West"
    assert summary.iloc[0]["Orders"] == 1


def test_discount_band_summary_order():
    summary = discount_band_summary(make_sample_sales())
    assert summary["Discount Band"].tolist() == [
        "No Discount",
        "Standard (20%)",
        "High (30-40%)",
        "Extreme (70-80%)",
    ]
