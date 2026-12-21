.PHONY: help venv test app run db clean

VENV ?= .venv
SYS_PYTHON := $(shell command -v python3.11 || command -v /opt/homebrew/bin/python3.11 || command -v /opt/homebrew/bin/python3 || command -v python3)
PYTHON := $(if $(wildcard $(VENV)/bin/python),$(VENV)/bin/python,$(SYS_PYTHON))
DB_NAME ?= retail_sales_db

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-10s %s\n", $$1, $$2}'

venv: ## Create virtual environment and install dependencies
	$(SYS_PYTHON) -m venv $(VENV)
	$(VENV)/bin/pip install --upgrade pip
	$(VENV)/bin/pip install -r requirements.txt

test: ## Run pytest suite
	$(PYTHON) -m pytest tests/ -v

app: ## Launch interactive Streamlit dashboard
	$(PYTHON) -m streamlit run app.py

run: ## Execute all 7 notebooks in pipeline order
	@for nb in notebooks/0[1-7]_*.ipynb; do \
		echo "Executing $$nb..."; \
		$(PYTHON) -m jupyter nbconvert --to notebook --execute "$$nb" --inplace; \
	done

db: ## Initialize PostgreSQL database and star schema
	createdb $(DB_NAME) 2>/dev/null || true
	psql -d $(DB_NAME) -f sql/06_star_schema.sql

clean: ## Remove Python and Jupyter cache artifacts
	rm -rf __pycache__ src/__pycache__ tests/__pycache__ .pytest_cache htmlcov .coverage
	find . -name "*.nbconvert.ipynb" -delete
