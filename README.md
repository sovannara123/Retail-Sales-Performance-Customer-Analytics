# Retail Sales Analysis

A structured data analytics project analyzing ~10K retail transactions from a US superstore. The pipeline progresses from raw data cleaning → exploratory analysis → domain-specific deep dives in sales, customer segmentation, profitability, and statistical modeling.

## Pipeline

| Notebook | Focus |
|---|---|
| `01_data_cleaning.ipynb` | Load, validate, clean, engineer features, export |
| `02_exploratory_analysis.ipynb` | Univariate/multivariate EDA, correlation analysis |
| `03_sales_analysis.ipynb` | Revenue trends, category performance, shipping analysis |
| `04_customer_analysis.ipynb` | Customer segmentation, CLV, repeat purchase behavior |
| `05_profitability_analysis.ipynb` | Loss drivers, margin analysis, discount impact |
| `06_statistical_analysis.ipynb` | Hypothesis testing, regression, statistical modeling |

## Project Structure

```
├── data/                   # Raw CSV, cleaned output, data dictionary
├── notebooks/              # 6 analysis notebooks (numbered pipeline order)
├── src/
│   └── config.py           # Centralized paths, constants, bin definitions
├── tests/
│   ├── test_cleaning.py    # Unit tests (outliers, validation, feature engineering)
│   └── test_cross_notebook.py  # Cross-notebook data integrity checks
├── dashboard/              # Power BI dashboard (.pbix — placeholder, requires Power BI Desktop)
├── reports/                # Generated reports and summaries
├── sql/                    # SQL queries used alongside analysis
├── requirements.txt        # Python dependencies
└── LICENSE
```

## Key Results at a Glance

| Metric | Value |
|---|---|
| Total Sales | $2,297,201 |
| Total Profit | $286,397 |
| Avg Profit Margin | 12.5% |
| Total Orders | 5,009 |
| Unique Customers | 793 |
| Top Category by Sales | Technology |
| Top Region by Sales | West |

Detailed results in [reports/Executive_Summary.pdf](reports/Executive_Summary.pdf).

## Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Run the full pipeline (all 6 notebooks sequentially, ~5 minutes):

```bash
for nb in notebooks/0{1,2,3,4,5,6}_*.ipynb; do
  jupyter nbconvert --to notebook --execute "$nb" --output "$nb"
done
```

Run individual notebook (e.g., data cleaning):

```bash
jupyter nbconvert --to notebook --execute notebooks/01_data_cleaning.ipynb
```

Run tests:

```bash
python3 -m pytest tests/ -v
```

## Data

- **Source:** `data/superstore.csv` (21 columns, ~10K rows, latin1 encoding)
- **Cleaned output:** `data/retail_sales_cleaned.csv` (34 columns, engineered features)
- **Dictionary:** `data/data_dictionary.csv` (and `.xlsx`) documents all 34 raw and engineered columns

## Config

Key constants (paths, validation thresholds, bin definitions) are centralized in `src/config.py`. The cleaning notebook imports from this module — edit one file to change behavior across the pipeline.
