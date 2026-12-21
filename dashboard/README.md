# Interactive Dashboards (Streamlit & Tableau)

## 1. Live Streamlit App (`app.py`)

An interactive Python + Plotly dashboard built directly on top of `src/config.py` and `src/metrics.py` is available at the project root:

```bash
make app
# or: .venv/bin/python -m streamlit run app.py
```

Features:
- Sidebar filters by **Order Year**, **Region**, **Category**, and **Customer Segment**
- Executive KPI cards (Total Sales, Total Profit, Profit Margin %, Total Orders, Loss Transactions)
- Interactive views for **Revenue & Regions**, **Categories & Sub-Categories**, **Discount Impact**, and **Segments & Top Customers**

---

## 2. Tableau Dashboard (Optional Companion)

To build or connect a Tableau workbook to this project:
1. Open **Tableau Desktop / Tableau Public** and connect to `data/retail_sales_cleaned.csv`.
2. Export dashboard screenshots into `visuals/` and paste your Tableau Public link below once published.
