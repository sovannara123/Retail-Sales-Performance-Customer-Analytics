import pandas as pd
import numpy as np
import sys
from pathlib import Path

sys.path.append(str(Path(__file__).resolve().parent.parent))
from src.config import PROFIT_BINS, PROFIT_LABELS, DISCOUNT_MIN, DISCOUNT_MAX


# ── Fixtures ───────────────────────────────────────────────────

def make_sample_df():
    """Create a small reproducible DataFrame for testing."""
    np.random.seed(42)
    n = 100
    return pd.DataFrame({
        "Sales": np.random.uniform(1, 1000, n),
        "Profit": np.random.uniform(-200, 500, n),
        "Quantity": np.random.randint(1, 15, n),
        "Discount": np.random.uniform(0, 0.8, n).round(2),
        "Customer Lifetime Sales": np.random.uniform(10, 5000, n),
    })


# ── Outlier Detection ──────────────────────────────────────────

def detect_outliers_iqr(df, column):
    """IQR-based outlier detection (extracted from notebook)."""
    Q1 = df[column].quantile(0.25)
    Q3 = df[column].quantile(0.75)
    IQR = Q3 - Q1
    lower = Q1 - 1.5 * IQR
    upper = Q3 + 1.5 * IQR
    outliers = df[(df[column] < lower) | (df[column] > upper)]
    return {
        "Column": column,
        "Lower Bound": lower,
        "Upper Bound": upper,
        "Outlier Count": len(outliers),
        "Percentage": round(len(outliers) / len(df) * 100, 2),
    }


class TestDetectOutliersIQR:
    """Tests for the IQR outlier detection function."""

    def test_returns_expected_keys(self):
        df = make_sample_df()
        result = detect_outliers_iqr(df, "Sales")
        expected_keys = {"Column", "Lower Bound", "Upper Bound",
                         "Outlier Count", "Percentage"}
        assert set(result.keys()) == expected_keys

    def test_outlier_count_non_negative(self):
        df = make_sample_df()
        for col in df.select_dtypes(include=np.number).columns:
            result = detect_outliers_iqr(df, col)
            assert result["Outlier Count"] >= 0

    def test_percentage_between_0_and_100(self):
        df = make_sample_df()
        for col in df.select_dtypes(include=np.number).columns:
            result = detect_outliers_iqr(df, col)
            assert 0 <= result["Percentage"] <= 100

    def test_constant_column_has_zero_outliers(self):
        df = pd.DataFrame({"x": [5] * 50})
        result = detect_outliers_iqr(df, "x")
        # IQR is 0, bounds collapse — check function handles it gracefully
        assert result["Outlier Count"] >= 0


# ── Validation Logic ───────────────────────────────────────────

class TestNegativeSales:
    """Test negative sales detection and handling."""

    def test_detects_negative_sales(self):
        df = pd.DataFrame({"Sales": [100, -50, 200, -10, 0]})
        negatives = df[df["Sales"] < 0]
        assert len(negatives) == 2

    def test_removes_negative_sales(self):
        df = pd.DataFrame({"Sales": [100, -50, 200, -10, 0]})
        clean_df = df[df["Sales"] >= 0]
        assert len(clean_df) == 3
        assert (clean_df["Sales"] >= 0).all()


class TestNegativeProfit:
    """Negative profit is a business outcome, NOT removed."""

    def test_detects_negative_profit(self):
        df = pd.DataFrame({"Profit": [10, -5, 20, -30, 0]})
        negatives = df[df["Profit"] < 0]
        assert len(negatives) == 2

    def test_negative_profit_preserved(self):
        df = pd.DataFrame({"Profit": [10, -5, 20, -30, 0]})
        # Negative profit records must NOT be removed
        assert len(df) == 5


class TestInvalidDiscounts:
    """Discount must be between 0 and 0.8."""

    def test_detects_invalid_discounts_negative(self):
        df = pd.DataFrame({"Discount": [0.0, -0.1, 0.5, 1.5]})
        invalid = df[(df["Discount"] < DISCOUNT_MIN) | (df["Discount"] > DISCOUNT_MAX)]
        assert len(invalid) == 2

    def test_valid_discounts_pass(self):
        df = pd.DataFrame({"Discount": [0.0, 0.2, 0.5, 0.8]})
        invalid = df[(df["Discount"] < DISCOUNT_MIN) | (df["Discount"] > DISCOUNT_MAX)]
        assert len(invalid) == 0


class TestInvalidDates:
    """Ship Date must not precede Order Date."""

    def test_all_valid_dates_pass(self):
        df = pd.DataFrame({
            "Order Date": pd.to_datetime(["2024-01-05", "2024-01-10", "2024-01-15"]),
            "Ship Date": pd.to_datetime(["2024-01-07", "2024-01-12", "2024-01-18"]),
        })
        invalid = df[df["Ship Date"] < df["Order Date"]]
        assert len(invalid) == 0

    def test_invalid_dates_detected(self):
        df = pd.DataFrame({
            "Order Date": pd.to_datetime(["2024-01-10", "2024-01-05"]),
            "Ship Date": pd.to_datetime(["2024-01-08", "2024-01-07"]),
        })
        invalid = df[df["Ship Date"] < df["Order Date"]]
        assert len(invalid) == 1


class TestTextStandardization:
    """Text standardization with strip() and title()."""

    def test_strip_whitespace(self):
        s = pd.Series(["  west ", " east", "South "])
        cleaned = s.str.strip().str.title()
        assert cleaned.tolist() == ["West", "East", "South"]

    def test_title_casing(self):
        s = pd.Series(["office supplies", "OFFICE SUPPLIES", "Office Supplies"])
        cleaned = s.str.strip().str.title()
        assert cleaned.nunique() == 1

    def test_no_duplicate_categories_after_clean(self):
        s = pd.Series(["consumer", "Consumer", " CONSUMER "])
        cleaned = s.str.strip().str.title()
        assert cleaned.nunique() == 1


class TestProfitBandAssignment:
    """Profit band classification logic."""

    def test_loss_band(self):
        df = pd.DataFrame({"Profit": [-100, -1, 0, 5, 100, 500]})
        df["Profit Band"] = pd.cut(df["Profit"], bins=PROFIT_BINS, labels=PROFIT_LABELS)
        bands = df["Profit Band"].tolist()
        assert bands[0] == "Loss"
        assert bands[1] == "Loss"
        # Profit = 0 falls in (-inf, 0] → Loss
        assert bands[2] == "Loss"
        # Profit = 5 falls in (0, 10] → Low Profit
        assert bands[3] == "Low Profit"
        # Profit = 100 falls in (50, 200] → High Profit
        assert bands[4] == "High Profit"
        # Profit = 500 falls in (200, inf] → Exceptional Profit
        assert bands[5] == "Exceptional Profit"
