# Analytical Feasibility Assessment

## Data Profile

| Metric | Value |
|---|---|
| Date Range | 2014-01-03 to 2017-12-30 |
| Years | 4 complete (2014–2017) |
| Months | 48 consecutive, no gaps |
| Transactions | 9,994 |
| Customers | 793 |
| Products | 1,862 |
| Orders | 5,009 |

## ✅ Supported Analyses

| Analysis | Feasibility | Approach |
|---|---|---|
| **Running Total** | High | `SUM(sales) OVER (ORDER BY year, month)` across 48 ordered months |
| **Year-over-Year** | High | 4 years of complete data — `LAG()` window function by year |
| **Month-over-Month** | High | 47 valid period pairs — `LAG()` window function by month |
| **Quarter-over-Quarter** | High | ~16 quarters with consistent coverage |
| **Pareto (80/20)** | High | Top 160 customers (20%) generate 48.3% of revenue. Cl ear concentration pattern across both customers and products. |
| **Cohort Analysis** | Medium | 4 cohorts by first purchase year (2014: 595, 2015: 136, 2016: 51, 2017: 11). Cohorts are imbalanced — 2014 dominates. Can track subsequent-period spend. |
| **Retention / Churn** | Medium | 1–17 orders per customer over ~4 years. Can compute repeat rates and time-between-orders by period. Limited by data cutoff (Dec 2017) — churn beyond that is unmeasurable. |

## ❌ Not Supported

| Analysis | Reason |
|---|---|
| **Funnel Analysis** | Data contains only final transactions (order line items). No intermediate stages (add to cart, checkout, abandoned cart, etc.) are available. This is not web analytics data. |
