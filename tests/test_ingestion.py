from pathlib import Path

import pytest

from insightforge.config import PostgresSettings
from pipeline.ingest import CSV_SCHEMAS, validate_csv_schema


def test_postgres_settings_read_database_environment(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setenv("POSTGRES_HOST", "db.example")
    monkeypatch.setenv("POSTGRES_PORT", "5433")
    monkeypatch.setenv("POSTGRES_DB", "analytics")
    monkeypatch.setenv("POSTGRES_USER", "loader")
    monkeypatch.setenv("POSTGRES_PASSWORD", "test-password")

    settings = PostgresSettings.from_environment()

    assert settings.host == "db.example"
    assert settings.port == 5433
    assert settings.database == "analytics"
    assert settings.user == "loader"


def test_validate_csv_schema_accepts_expected_headers(tmp_path: Path) -> None:
    filename, expected_headers = next(iter(CSV_SCHEMAS.items()))
    csv_path = tmp_path / filename
    csv_path.write_text(",".join(expected_headers) + "\n", encoding="utf-8")

    assert validate_csv_schema(csv_path) == expected_headers


def test_validate_csv_schema_rejects_unexpected_headers(tmp_path: Path) -> None:
    filename, expected_headers = next(iter(CSV_SCHEMAS.items()))
    csv_path = tmp_path / filename
    csv_path.write_text(",".join((*expected_headers, "unexpected")) + "\n")

    with pytest.raises(ValueError, match="Unexpected columns"):
        validate_csv_schema(csv_path)
