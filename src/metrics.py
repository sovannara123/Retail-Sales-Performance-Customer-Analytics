"""Reusable KPI and aggregation helpers for the retail sales dashboard."""

from __future__ import annotations

import pandas as pd

from src.config import DISCOUNT_LABELS


def filter_sales_data(
    df: pd.DataFrame,
    years: list[int] | None = None,
    regions: list[str] | None = None,
    categories: list[str] | None = None,
    segments: list[str] | None = None,
) -> pd.DataFrame:
    """Filter the retail sales DataFrame by optional dimension selections."""
    filtered = df
    if years:
        filtered = filtered[filtered["Order Year"].isin(years)]
    if regions:
        filtered = filtered[filtered["Region"].isin(regions)]
    if categories:
        filtered = filtered[filtered["Category"].isin(categories)]
    if segments:
        filtered = filtered[filtered["Segment"].isin(segments)]
    return filtered


def compute_kpis(df: pd.DataFrame) -> dict[str, float | int]:
    """Compute top-level executive KPIs for a retail sales DataFrame."""
    if df.empty:
        return {
            "total_sales": 0.0,
            "total_profit": 0.0,
            "profit_margin_pct": 0.0,
            "total_orders": 0,
            "unique_customers": 0,
            "avg_order_value": 0.0,
            "loss_transactions": 0,
            "loss_rate_pct": 0.0,
        }

    total_sales = float(df["Sales"].sum())
    total_profit = float(df["Profit"].sum())
    total_orders = int(df["Order ID"].nunique())
    unique_customers = int(df["Customer ID"].nunique())
    loss_transactions = int((df["Profit"] < 0).sum())

    return {
        "total_sales": total_sales,
        "total_profit": total_profit,
        "profit_margin_pct": (total_profit / total_sales * 100.0) if total_sales else 0.0,
        "total_orders": total_orders,
        "unique_customers": unique_customers,
        "avg_order_value": (total_sales / total_orders) if total_orders else 0.0,
        "loss_transactions": loss_transactions,
        "loss_rate_pct": loss_transactions / len(df) * 100.0,
    }


def quarterly_trend(df: pd.DataFrame) -> pd.DataFrame:
    """Aggregate quarterly sales, profit, and profit margin in chronological order."""
    if df.empty:
        return pd.DataFrame(columns=["YearQuarter", "Sales", "Profit", "Profit Margin %"])

    grouped = (
        df.groupby(["Order Year", "Order Quarter"], as_index=False)
        .agg(Sales=("Sales", "sum"), Profit=("Profit", "sum"))
        .sort_values(["Order Year", "Order Quarter"])
    )
    grouped["YearQuarter"] = (
        grouped["Order Year"].astype(int).astype(str)
        + " Q"
        + grouped["Order Quarter"].astype(int).astype(str)
    )
    grouped["Profit Margin %"] = grouped["Profit"] / grouped["Sales"].replace(0, pd.NA) * 100.0
    return grouped


def summarize_by_dimension(df: pd.DataFrame, column: str) -> pd.DataFrame:
    """Summarize sales, profit, order count, and margin % grouped by ``column``."""
    if df.empty:
        return pd.DataFrame(columns=[column, "Sales", "Profit", "Orders", "Profit Margin %"])

    summary = (
        df.groupby(column, as_index=False)
        .agg(
            Sales=("Sales", "sum"),
            Profit=("Profit", "sum"),
            Orders=("Order ID", "nunique"),
        )
        .sort_values("Sales", ascending=False)
    )
    summary["Profit Margin %"] = summary["Profit"] / summary["Sales"].replace(0, pd.NA) * 100.0
    return summary


def discount_band_summary(df: pd.DataFrame) -> pd.DataFrame:
    """Summarize transactions, sales, profit, and margin % across discount bands."""
    if df.empty:
        return pd.DataFrame(
            columns=["Discount Band", "Transactions", "Sales", "Profit", "Profit Margin %"]
        )

    summary = df.groupby("Discount Band", as_index=False).agg(
        Transactions=("Row ID", "count"),
        Sales=("Sales", "sum"),
        Profit=("Profit", "sum"),
    )
    summary["Profit Margin %"] = summary["Profit"] / summary["Sales"].replace(0, pd.NA) * 100.0
    summary["Discount Band"] = pd.Categorical(
        summary["Discount Band"], categories=DISCOUNT_LABELS, ordered=True
    )
    return summary.sort_values("Discount Band")
