PYTHON_VERSION ?= 3.12
PYTHON ?= .venv/Scripts/python.exe

.PHONY: venv install lint format-check test db-up db-down ingest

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
