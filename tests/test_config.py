"""Tests for src.config data loading, environment config, and CSV fallback."""

import sys
from pathlib import Path

import pandas as pd
import pytest

sys.path.append(str(Path(__file__).resolve().parent.parent))
from src import config


class TestGetDbConfig:
    """Tests for environment-driven database configuration."""

    def test_defaults_to_retail_sales_db(self, monkeypatch):
        for var in (
            "DATABASE_URL",
            "RETAIL_DB_NAME",
            "RETAIL_DB_HOST",
            "RETAIL_DB_PORT",
            "RETAIL_DB_USER",
            "RETAIL_DB_PASSWORD",
        ):
            monkeypatch.delenv(var, raising=False)

        assert config.get_db_config() == {"dbname": "retail_sales_db"}

    def test_reads_env_overrides(self, monkeypatch):
        monkeypatch.delenv("DATABASE_URL", raising=False)
        monkeypatch.setenv("RETAIL_DB_NAME", "custom_db")
        monkeypatch.setenv("RETAIL_DB_HOST", "localhost")
        monkeypatch.setenv("RETAIL_DB_PORT", "5433")
        monkeypatch.setenv("RETAIL_DB_USER", "analyst")

        result = config.get_db_config()
        assert result == {
            "dbname": "custom_db",
            "host": "localhost",
            "port": 5433,
            "user": "analyst",
        }

    def test_explicit_db_name_overrides_env(self, monkeypatch):
        monkeypatch.setenv("RETAIL_DB_NAME", "env_db")
        assert config.get_db_config(db_name="explicit_db")["dbname"] == "explicit_db"

    def test_database_url_takes_precedence(self, monkeypatch):
        url = "postgresql://user:pass@db.example.com:5432/retail"
        monkeypatch.setenv("DATABASE_URL", url)
        assert config.get_db_config() == {"dsn": url}


class TestLoadData:
    """Tests for load_data() CSV fallback and validation."""

    def test_falls_back_to_csv_when_db_unavailable(self, monkeypatch):
        def fake_connect(*args, **kwargs):
            raise ConnectionError("PostgreSQL server is not running")

        monkeypatch.setattr(config, "_connect_postgres", fake_connect)

        with pytest.warns(UserWarning, match="falling back to CSV"):
            df = config.load_data()

        assert not df.empty
        assert pd.api.types.is_datetime64_any_dtype(df["Order Date"])
        assert pd.api.types.is_datetime64_any_dtype(df["Ship Date"])

    def test_raises_when_fallback_disabled(self, monkeypatch):
        def fake_connect(*args, **kwargs):
            raise ConnectionError("PostgreSQL server is not running")

        monkeypatch.setattr(config, "_connect_postgres", fake_connect)

        with pytest.raises(ConnectionError, match="PostgreSQL server is not running"):
            config.load_data(csv_fallback=False)
