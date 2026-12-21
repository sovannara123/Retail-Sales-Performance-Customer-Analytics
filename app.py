"""Interactive Streamlit dashboard for Retail Sales Performance & Customer Analytics."""

from __future__ import annotations

import warnings

import plotly.express as px
import streamlit as st

from src.config import load_data
from src.metrics import (
    compute_kpis,
    discount_band_summary,
    filter_sales_data,
    quarterly_trend,
    summarize_by_dimension,
)

st.set_page_config(
    page_title="Retail Sales Analytics",
    page_icon="📊",
    layout="wide",
)


@st.cache_data
def get_dataset():
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        return load_data()


df = get_dataset()

st.title("Retail Sales Performance & Customer Analytics")
st.caption(
    "Interactive view of 2014–2017 US Superstore transactions built from the Python & SQL analytics pipeline."
)

# ── Sidebar Filters ────────────────────────────────────────────
st.sidebar.header("Filters")
years = st.sidebar.multiselect(
    "Order Year",
    sorted(df["Order Year"].dropna().astype(int).unique().tolist()),
    default=sorted(df["Order Year"].dropna().astype(int).unique().tolist()),
)
regions = st.sidebar.multiselect(
    "Region",
    sorted(df["Region"].dropna().unique().tolist()),
    default=sorted(df["Region"].dropna().unique().tolist()),
)
categories = st.sidebar.multiselect(
    "Category",
    sorted(df["Category"].dropna().unique().tolist()),
    default=sorted(df["Category"].dropna().unique().tolist()),
)
segments = st.sidebar.multiselect(
    "Customer Segment",
    sorted(df["Segment"].dropna().unique().tolist()),
    default=sorted(df["Segment"].dropna().unique().tolist()),
)

filtered = filter_sales_data(df, years=years, regions=regions, categories=categories, segments=segments)
kpis = compute_kpis(filtered)

# ── KPI Cards ──────────────────────────────────────────────────
col1, col2, col3, col4, col5 = st.columns(5)
col1.metric("Total Sales", f"${kpis['total_sales']:,.0f}")
col2.metric("Total Profit", f"${kpis['total_profit']:,.0f}")
col3.metric("Profit Margin", f"{kpis['profit_margin_pct']:.2f}%")
col4.metric("Total Orders", f"{kpis['total_orders']:,}")
col5.metric("Loss Transactions", f"{kpis['loss_transactions']:,} ({kpis['loss_rate_pct']:.1f}%)")

if filtered.empty:
    st.warning("No transactions match the selected filters.")
    st.stop()

# ── Tabs ───────────────────────────────────────────────────────
tab_overview, tab_products, tab_discounts, tab_customers = st.tabs(
    ["Revenue & Regions", "Categories & Sub-Categories", "Discount Impact", "Segments & Top Customers"]
)

with tab_overview:
    trend_df = quarterly_trend(filtered)
    fig_trend = px.bar(
        trend_df,
        x="YearQuarter",
        y="Sales",
        color="Profit",
        color_continuous_scale="Tealgrn",
        title="Quarterly Revenue Colored by Profit",
    )
    st.plotly_chart(fig_trend, width="stretch")

    reg_df = summarize_by_dimension(filtered, "Region")
    c_left, c_right = st.columns(2)
    with c_left:
        fig_reg = px.bar(
            reg_df,
            x="Region",
            y=["Sales", "Profit"],
            barmode="group",
            title="Sales vs. Profit by Region",
        )
        st.plotly_chart(fig_reg, width="stretch")
    with c_right:
        st.subheader("Regional Summary")
        st.dataframe(
            reg_df.style.format({"Sales": "${:,.0f}", "Profit": "${:,.0f}", "Profit Margin %": "{:.2f}%"}),
            width="stretch",
        )

with tab_products:
    sub_df = summarize_by_dimension(filtered, "Sub-Category").sort_values("Profit", ascending=True)
    fig_sub = px.bar(
        sub_df,
        x="Profit",
        y="Sub-Category",
        orientation="h",
        color="Profit",
        color_continuous_scale="RdYlGn",
        title="Profit by Sub-Category (Identifying Loss Drivers)",
    )
    st.plotly_chart(fig_sub, width="stretch")

    cat_df = summarize_by_dimension(filtered, "Category")
    st.dataframe(
        cat_df.style.format({"Sales": "${:,.0f}", "Profit": "${:,.0f}", "Profit Margin %": "{:.2f}%"}),
        width="stretch",
    )

with tab_discounts:
    disc_df = discount_band_summary(filtered)
    fig_disc = px.bar(
        disc_df,
        x="Discount Band",
        y="Profit",
        color="Profit Margin %",
        color_continuous_scale="RdYlGn",
        title="Total Profit & Margin % by Discount Tier",
    )
    st.plotly_chart(fig_disc, width="stretch")
    st.dataframe(
        disc_df.style.format({"Sales": "${:,.0f}", "Profit": "${:,.0f}", "Profit Margin %": "{:.2f}%"}),
        width="stretch",
    )

with tab_customers:
    seg_df = summarize_by_dimension(filtered, "Segment")
    fig_seg = px.pie(seg_df, names="Segment", values="Sales", title="Revenue Share by Customer Segment")
    st.plotly_chart(fig_seg, width="stretch")

    top_customers = (
        filtered.groupby(["Customer ID", "Customer Name", "Segment"], as_index=False)
        .agg(Sales=("Sales", "sum"), Profit=("Profit", "sum"), Orders=("Order ID", "nunique"))
        .sort_values("Profit", ascending=False)
        .head(15)
    )
    st.subheader("Top 15 Customers by Profit")
    st.dataframe(
        top_customers.style.format({"Sales": "${:,.0f}", "Profit": "${:,.0f}"}),
        width="stretch",
    )
