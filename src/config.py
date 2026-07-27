from pathlib import Path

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
