# Executive Summary — Retail Sales Performance & Customer Analytics

**Prepared for:** Management Team / Regional Sales Director  
**Industry:** Retail / E-commerce (US Superstore)  
**Period Analyzed:** 2014 – 2017  
**Tools Used:** Python (`pandas`, `numpy`, `matplotlib`, `seaborn`, `scipy`, `statsmodels`, `plotly`, `streamlit`), PostgreSQL (Star Schema), Tableau

---

## 1. Overview

This report summarizes findings from an end-to-end analytics pipeline covering **9,994 transactions** across **5,009 orders** and **793 unique customers** between 2014 and 2017. While top-line revenue reached **$2.30M**, overall profit margin sits at **12.47%** (below typical 15–20% retail benchmarks), with **18.72% of transactions operating at a loss**—pointing to high-leverage profitability improvements through discount reform, category prioritization, and regional targeting.

---

## 2. Key Performance Indicators

| Metric | Value |
|---|---|
| **Total Sales** | $2,297,200.86 |
| **Total Profit** | $286,397.02 |
| **Profit Margin** | 12.47% |
| **Total Orders** | 5,009 |
| **Unique Customers** | 793 |
| **Average Order Value** | $458.61 |
| **Average Customer Value** | $2,896.85 |
| **Loss-Making Transactions** | 1,871 (18.72%, >$156K in losses) |
| **Top Category by Sales** | Technology |
| **Top Region by Sales** | West |

---

## 3. Key Findings

### 3.1 Revenue Concentration (Pareto)
- Sales are heavily right-skewed: mean transaction value (**$229.86**) far exceeds the median (**$54.49**).
- Pareto analysis confirms high revenue concentration: **22.2% of products (414 / 1,862)** and **49.9% of customers (396 / 793)** generate **80% of total revenue** (see [pareto_analysis.png](../visuals/pareto_analysis.png)).

### 3.2 Profitability Leakage & Discount Impact
- **1,871 transactions (18.72%)** are unprofitable, totaling over **$156,000** in losses.
- **52%** of transactions receive a discount (37% at the 20% tier).
- Higher discounts correlate negatively with profit (**Pearson r = -0.220, p < 0.001**), and Welch's t-test confirms discounted transactions earn significantly lower average profit than non-discounted ones.

### 3.3 Product & Regional Performance
- **Technology** leads both revenue and profit, while several **Furniture** sub-categories generate net losses. One-way ANOVA confirms statistically significant profit differences across categories (**p < 0.001**).
- **West and East** dominate revenue (**$1.40M** combined), while **Central and South** trail (**$0.89M** combined); regional profit differences are statistically significant (**ANOVA, F = 2.62, p = 0.049**). Central carries the highest average discount (**24.0%**) and lowest margin (**7.92%**).

### 3.4 Customer Retention & Seasonality
- Cohort retention analysis shows **73–75% Year-1 retention**, rising to **86.9%–88.2%** in Years 2–3, with average revenue per customer in the 2014 cohort growing from **$814 to $1,031**.
- Quarterly revenue grows consistently year-over-year with pronounced **Q4 peaks** and Q1 post-holiday dips (see [qoq_analysis.png](../visuals/qoq_analysis.png)).

---

## 4. Statistical Validation Summary

| Hypothesis | Test / Method | Result |
|---|---|---|
| **H1:** Higher discounts reduce profitability | Pearson correlation & Welch t-test | **Supported** (r = -0.220, p < 0.001) |
| **H2:** Technology products generate higher profits | One-way ANOVA | **Supported** (p < 0.001) |
| **H3:** Consumer segment drives highest sales | Segment aggregation | **Supported** (~50% of revenue) |
| **H4:** West region generates highest revenue | Regional aggregation & ANOVA | **Supported** (F = 2.62, p = 0.049) |
| **H5:** Sales exhibit seasonal trends | Quarterly / monthly trend analysis | **Supported** (consistent Q4 peaks) |

An OLS multiple linear regression model (`Profit ~ Sales + Quantity + Discount + Shipping Days`) further confirms **Sales** as the strongest positive predictor and **Discount** as the strongest negative predictor of profit.

---

## 5. Strategic Recommendations

| # | Recommendation | Action | Expected Outcome |
|---|---|---|---|
| 1 | **Reform Discount Policy** | Cap deep discounts on elastic/low-margin items; replace ongoing promos with time-bound offers | Target a 20% reduction in loss-making transactions |
| 2 | **Prioritize High-Margin Categories** | Shift inventory and marketing spend toward Technology; audit Furniture cost & discounting structure | Lift overall profit margin toward 15%+ |
| 3 | **Execute Regional Growth Plan** | Diagnose South/Central underperformance and curb Central's 24.0% avg discount | Close the $0.51M West/East vs. Central/South gap |
| 4 | **Tiered Customer Retention** | Launch VIP retention for top 20% customers *by profit* (not just revenue) and win-back flows for 1-time buyers | Protect and expand $1,031+ multi-year cohort value |
| 5 | **Align Ops to Q4 Seasonality** | Pre-build inventory and staffing ahead of Q4 surges; trim holding costs during Q1 troughs | Prevent stockouts in peak quarters and cut carrying costs |
| 6 | **Track Leading Profit KPIs** | Monitor profit margin % and loss-transaction count alongside revenue in BI dashboards | Catch margin erosion early |
