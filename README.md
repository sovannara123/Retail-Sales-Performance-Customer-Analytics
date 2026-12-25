# Retail Sales Performance & Customer Analytics

[![CI](https://github.com/sovannara123/Retail-Sales-Performance-Customer-Analytics/actions/workflows/ci.yml/badge.svg)](https://github.com/sovannara123/Retail-Sales-Performance-Customer-Analytics/actions/workflows/ci.yml)

An end-to-end data analytics and business intelligence project analyzing **9,994 retail transactions** (2014–2017) across **5,009 orders** and **793 customers** from a US superstore.

**Stakeholder Framing:** Prepared for a **Regional Sales Director & Management Team** to diagnose margin leakage, optimize discounting, prioritize high-margin categories, and design tiered customer retention strategies.

---

## Key Results at a Glance

| Metric | Value |
|---|---|
| **Total Sales** | $2,297,201 |
| **Total Profit** | $286,397 |
| **Avg Profit Margin** | 12.47% |
| **Total Orders** | 5,009 |
| **Unique Customers** | 793 |
| **Loss-Making Transactions** | 1,871 (18.72%, >$156K in losses) |
| **Top Category by Sales** | Technology |
| **Top Region by Sales** | West |

Read the full stakeholder report in [reports/Executive_Summary.md](reports/Executive_Summary.md).

---

## Pipeline & Architecture

### 1. Jupyter Analysis Pipeline (`notebooks/`)

| Notebook | Focus |
|---|---|
| [01_data_cleaning.ipynb](notebooks/01_data_cleaning.ipynb) | Load, validate, clean, remove IQR outliers, engineer features, export |
| [02_exploratory_analysis.ipynb](notebooks/02_exploratory_analysis.ipynb) | Univariate/multivariate EDA and distribution analysis |
| [03_sales_analysis.ipynb](notebooks/03_sales_analysis.ipynb) | Revenue trends, seasonality, category performance, shipping analysis |
| [04_customer_analysis.ipynb](notebooks/04_customer_analysis.ipynb) | Customer segmentation, CLV, repeat purchase behavior |
| [05_profitability_analysis.ipynb](notebooks/05_profitability_analysis.ipynb) | Loss drivers, margin analysis, discount-band impact |
| [06_statistical_analysis.ipynb](notebooks/06_statistical_analysis.ipynb) | Hypothesis testing (Pearson, Welch t-test, ANOVA) & OLS regression |
| [07_database_analysis.ipynb](notebooks/07_database_analysis.ipynb) | PostgreSQL star-schema querying & DB-vs-CSV validation |

### 2. PostgreSQL Star Schema & SQL (`sql/`)

- [06_star_schema.sql](sql/06_star_schema.sql) — Physical dimensional model (`dim_customer`, `dim_product`, `dim_location`, `dim_date`, `dim_order` → `fact_sales`) with surrogate keys, foreign keys, and indexes.
- [01_portfolio_kpis.sql](sql/01_portfolio_kpis.sql) — Executive KPIs (sales, profit, orders, AOV, margin).
- [02_sales_analysis.sql](sql/02_sales_analysis.sql) — YoY/QoQ growth (`LAG()`), seasonality, and regional trends.
- [03_customer_analysis.sql](sql/03_customer_analysis.sql) — Cohort retention, customer Pareto, and segment metrics.
- [04_product_analysis.sql](sql/04_product_analysis.sql) — Product Pareto (`SUM() OVER`) and category rankings.
- [05_profit_analysis.sql](sql/05_profit_analysis.sql) — Margin leakage and discount-tier profitability.

---

## Visual Highlights

### Quarterly Revenue & QoQ Growth (2014–2017)
![Quarterly Revenue and QoQ Growth](visuals/qoq_analysis.png)

### Product & Customer Pareto Concentration
![Product and Customer Pareto Analysis](visuals/pareto_analysis.png)

### Customer Cohort Retention & Revenue Expansion
![Customer Cohort Retention Analysis](visuals/cohort_analysis.png)

---

## Key Strategic Recommendations

| # | Recommendation | Evidence | Target Impact |
|---|---|---|---|
| 1 | **Reform Discount Policy** | Discounts negatively correlate with profit (`r = -0.220, p < 0.001`); 1,871 orders lose money | Reduce loss-making transactions by 20% |
| 2 | **Prioritize High-Margin Categories** | ANOVA confirms significant profit differences across categories (`p < 0.001`); Technology leads | Lift overall margin from 12.47% toward 15%+ |
| 3 | **Regional Growth Plan (South & Central)** | West + East generate $1.40M vs. $0.89M in Central + South (`ANOVA p = 0.049`); Central averages 24.0% discount | Close the $0.51M regional gap |
| 4 | **Tiered Customer Retention** | 73–75% Year-1 retention; 2014 cohort avg spend grew from $814 → $1,031 by Year 3 | Protect top 20% *profit*-contributing VIPs |
| 5 | **Align Inventory to Q4 Peaks** | Consistent Q4 revenue surges and Q1 dips across 2014–2017 | Prevent Q4 stockouts & cut Q1 holding costs |

---

## Project Structure

```
├── data/
│   ├── retail_sales_cleaned.csv   # Tracked cleaned dataset (9,994 rows, 34 columns)
│   ├── data_dictionary.csv        # Schema documentation (CSV)
│   └── data_dictionary.xlsx       # Schema documentation (Excel)
├── notebooks/                     # 7 numbered analysis notebooks (01 → 07)
├── sql/                           # Star schema DDL + 5 analytical SQL scripts
├── src/
│   ├── config.py                  # Centralized paths, constants, env-var DB loader + CSV fallback
│   └── metrics.py                 # Reusable KPI & aggregation functions for dashboard & tests
├── tests/
│   ├── test_cleaning.py           # Unit tests (outliers, validation, feature engineering)
│   ├── test_config.py             # Tests for env-var DB config & CSV fallback
│   ├── test_cross_notebook.py     # Cross-notebook data integrity checks
│   └── test_metrics.py            # Tests for dashboard KPI & aggregation helpers
├── .github/workflows/ci.yml       # Automated pytest CI pipeline
├── app.py                         # Interactive Streamlit + Plotly dashboard
├── dashboard/
│   └── README.md                  # Streamlit & Tableau dashboard guide
├── reports/
│   ├── Executive_Summary.md       # Stakeholder-ready summary report
│   └── ...                        # Supporting feasibility, Q&A, and assessment docs
├── visuals/                       # Exported analysis charts (PNG)
├── pyproject.toml
├── requirements.txt
└── LICENSE
```

---

## Setup & Reproduction

### 1. Python Environment (or via `Makefile`)

```bash
make venv
# or manually:
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 2. PostgreSQL Star Schema Setup (Optional)

> `load_data()` in `src/config.py` connects to PostgreSQL via `DATABASE_URL` or `RETAIL_DB_*` environment variables (default: `retail_sales_db`) and **automatically falls back to `data/retail_sales_cleaned.csv`** if PostgreSQL is unavailable.

```bash
make db
# Load data/retail_sales_cleaned.csv into retail_sales, then re-run dimension/fact inserts in sql/06_star_schema.sql
```

### 3. Run Tests

```bash
make test
# or: python3 -m pytest tests/ -v
```

### 4. Launch the Interactive Dashboard

```bash
make app
# or: streamlit run app.py
```

### 5. Execute the Notebook Pipeline

```bash
make run
```

---

## Data & Config

- **Raw Source (local/optional):** `data/superstore.csv` (21 columns, 9,994 rows, `latin1` encoding, gitignored)
- **Cleaned Dataset (tracked):** [data/retail_sales_cleaned.csv](data/retail_sales_cleaned.csv) (34 columns with engineered date, margin, order value, CLV, and band features)
- **Data Dictionary:** [data/data_dictionary.csv](data/data_dictionary.csv) and [data/data_dictionary.xlsx](data/data_dictionary.xlsx)
- **Configuration:** Paths, validation bounds, and band definitions live in [src/config.py](src/config.py)

---

## Next Enhancements

- **RFM Customer Segmentation:** Add Recency, Frequency, Monetary customer tiers in `04_customer_analysis.ipynb`.
- **Tableau Public Workbook:** Publish a companion Tableau dashboard connected to `data/retail_sales_cleaned.csv`.
