PYTHON_VERSION ?= 3.12
PYTHON ?= .venv/Scripts/python.exe
ifeq ($(OS),Windows_NT)
POWERSHELL ?= powershell
else
POWERSHELL ?= pwsh
endif
DBT_SCRIPT = $(POWERSHELL) -NoProfile -File scripts/dbt.ps1

.PHONY: venv install lint format-check test db-up db-down ingest dbt-debug \
	dbt-build dbt-docs dbt-freshness dbt-verify

venv:
	py -$(PYTHON_VERSION) -m venv .venv

install: venv
	$(PYTHON) -m pip install -e ".[dev]"

lint:
	$(PYTHON) -m ruff check .

format-check:
	$(PYTHON) -m ruff format --check .

test:
	$(PYTHON) -m pytest

db-up:
	docker compose up -d

db-down:
	docker compose down

ingest:
	$(PYTHON) -m pipeline.ingest

dbt-debug:
	$(DBT_SCRIPT) debug

dbt-build:
	$(DBT_SCRIPT) build

dbt-docs:
	$(DBT_SCRIPT) docs generate

dbt-freshness:
	$(PYTHON) -m insightforge.dbt_cli source freshness

dbt-verify:
	$(DBT_SCRIPT) debug
	$(DBT_SCRIPT) build
